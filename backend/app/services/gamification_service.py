from datetime import datetime, timezone
from typing import Optional, List
from sqlalchemy.orm import Session
from app.models import (
    StudentProfile, XPTransaction, CoinTransaction, Badge, StudentBadge,
    DailyMission, StudentMissionClaim, RewardItem, StudentRewardPurchase
)

class GamificationService:
    @staticmethod
    def calculate_level(xp: int) -> int:
        return (xp // 250) + 1

    @staticmethod
    def add_xp(db: Session, student: StudentProfile, amount: int, reason: str, idempotency_key: Optional[str] = None) -> bool:
        if amount <= 0:
            return False
            
        if idempotency_key:
            existing = db.query(XPTransaction).filter(XPTransaction.idempotency_key == idempotency_key).first()
            if existing:
                return False  # Already processed

        tx = XPTransaction(
            student_id=student.id,
            amount=amount,
            reason=reason,
            idempotency_key=idempotency_key,
            created_at=datetime.now(timezone.utc)
        )
        db.add(tx)
        
        student.xp += amount
        student.level = GamificationService.calculate_level(student.xp)
        db.add(student)
        db.commit()
        
        GamificationService.evaluate_badges(db, student)
        return True

    @staticmethod
    def add_coins(db: Session, student: StudentProfile, amount: int, reason: str, idempotency_key: Optional[str] = None) -> bool:
        if amount == 0:
            return False
            
        if amount < 0 and student.coins + amount < 0:
            return False  # Prevent negative balance
            
        if idempotency_key:
            existing = db.query(CoinTransaction).filter(CoinTransaction.idempotency_key == idempotency_key).first()
            if existing:
                return False

        tx = CoinTransaction(
            student_id=student.id,
            amount=amount,
            reason=reason,
            idempotency_key=idempotency_key,
            created_at=datetime.now(timezone.utc)
        )
        db.add(tx)
        
        student.coins += amount
        db.add(student)
        db.commit()
        return True

    @staticmethod
    def update_streak(db: Session, student: StudentProfile) -> int:
        now = datetime.now(timezone.utc)
        today_str = now.strftime("%Y-%m-%d")
        
        if student.last_active_date == today_str:
            return student.streak
            
        if not student.last_active_date:
            student.streak = 1
        else:
            try:
                last_date = datetime.strptime(student.last_active_date, "%Y-%m-%d").replace(tzinfo=timezone.utc)
                diff_days = (now.date() - last_date.date()).days
                if diff_days == 1:
                    student.streak += 1
                elif diff_days > 1:
                    student.streak = 1
            except Exception:
                student.streak = 1
                
        student.last_active_date = today_str
        db.add(student)
        db.commit()
        
        GamificationService.evaluate_badges(db, student)
        return student.streak

    @staticmethod
    def evaluate_badges(db: Session, student: StudentProfile) -> List[Badge]:
        unlocked_new = []
        all_badges = db.query(Badge).all()
        current_badges = {b.badge_id for b in db.query(StudentBadge).filter(StudentBadge.student_id == student.id).all()}
        
        for badge in all_badges:
            if badge.id in current_badges:
                continue
                
            qualifies = False
            if badge.requirement_type == "chapters" and student.completed_chapters_count >= badge.requirement_value:
                qualifies = True
            elif badge.requirement_type == "quizzes" and student.completed_quizzes_count >= badge.requirement_value:
                qualifies = True
            elif badge.requirement_type == "streak" and student.streak >= badge.requirement_value:
                qualifies = True
            elif badge.requirement_type == "xp" and student.xp >= badge.requirement_value:
                qualifies = True
                
            if qualifies:
                sb = StudentBadge(student_id=student.id, badge_id=badge.id, unlocked_at=datetime.now(timezone.utc))
                db.add(sb)
                unlocked_new.append(badge)
                
        if unlocked_new:
            db.commit()
        return unlocked_new

    @staticmethod
    def claim_mission(db: Session, student: StudentProfile, mission: DailyMission) -> bool:
        today_str = datetime.now(timezone.utc).strftime("%Y-%m-%d")
        existing = db.query(StudentMissionClaim).filter(
            StudentMissionClaim.student_id == student.id,
            StudentMissionClaim.mission_id == mission.id,
            StudentMissionClaim.claim_date == today_str
        ).first()
        
        if existing:
            return False  # Already claimed today
            
        claim = StudentMissionClaim(
            student_id=student.id,
            mission_id=mission.id,
            claim_date=today_str,
            claimed_at=datetime.now(timezone.utc)
        )
        db.add(claim)
        
        # Award XP and coins
        GamificationService.add_xp(db, student, mission.xpReward if hasattr(mission, 'xpReward') else mission.xp_reward, f"Daily Mission: {mission.title_en}")
        GamificationService.add_coins(db, student, mission.coinsReward if hasattr(mission, 'coinsReward') else mission.coins_reward, f"Daily Mission: {mission.title_en}")
        db.commit()
        return True

    @staticmethod
    def purchase_reward(db: Session, student: StudentProfile, reward: RewardItem) -> bool:
        existing = db.query(StudentRewardPurchase).filter(
            StudentRewardPurchase.student_id == student.id,
            StudentRewardPurchase.reward_id == reward.id
        ).first()
        if existing:
            return False  # Already owned
            
        if student.coins < reward.cost_coins:
            return False  # Insufficient coins
            
        success = GamificationService.add_coins(db, student, -reward.cost_coins, f"Purchased: {reward.title_en}")
        if not success:
            return False
            
        purchase = StudentRewardPurchase(
            student_id=student.id,
            reward_id=reward.id,
            purchased_at=datetime.now(timezone.utc)
        )
        db.add(purchase)
        db.commit()
        return True
