from datetime import datetime, timezone
from typing import List
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from sqlalchemy import desc
from app.core.database import get_db
from app.core.dependencies import get_current_student
from app.models import (
    StudentProfile, Badge, StudentBadge, DailyMission, StudentMissionClaim,
    RewardItem, StudentRewardPurchase, XPTransaction, CoinTransaction
)
from app.schemas import (
    GamificationSummaryResponse, BadgeResponse, DailyMissionResponse,
    RewardItemResponse, LeaderboardUserResponse, TransactionResponse
)
from app.services.gamification_service import GamificationService

router = APIRouter(prefix="/gamification", tags=["Gamification Engine"])

@router.get("/summary", response_model=GamificationSummaryResponse)
def get_gamification_summary(
    student: StudentProfile = Depends(get_current_student),
    db: Session = Depends(get_db)
):
    next_level_xp = student.level * 250
    all_badges = db.query(Badge).all()
    unlocked_badge_ids = {sb.badge_id for sb in student.badges}

    badge_responses = []
    for b in all_badges:
        is_unlocked = b.id in unlocked_badge_ids
        unlocked_record = next((sb for sb in student.badges if sb.badge_id == b.id), None)
        badge_responses.append(BadgeResponse(
            id=b.id,
            slug=b.slug,
            title_en=b.title_en,
            title_hi=b.title_hi,
            description_en=b.description_en,
            description_hi=b.description_hi,
            icon=b.icon,
            color_hex=b.color_hex,
            is_unlocked=is_unlocked,
            unlocked_at=unlocked_record.unlocked_at if unlocked_record else None
        ))

    today_str = datetime.now(timezone.utc).strftime("%Y-%m-%d")
    all_missions = db.query(DailyMission).all()
    claimed_ids = {
        c.mission_id for c in db.query(StudentMissionClaim).filter(
            StudentMissionClaim.student_id == student.id,
            StudentMissionClaim.claim_date == today_str
        ).all()
    }

    mission_responses = []
    for m in all_missions:
        is_completed = False
        if m.slug == "mission_lesson":
            is_completed = (student.completed_chapters_count >= m.target_count)
        elif m.slug == "mission_quiz":
            is_completed = (student.completed_quizzes_count >= m.target_count)

        is_claimed = (m.id in claimed_ids)
        mission_responses.append(DailyMissionResponse(
            id=m.id,
            slug=m.slug,
            title_en=m.title_en,
            title_hi=m.title_hi,
            description_en=m.description_en,
            description_hi=m.description_hi,
            target_count=m.target_count,
            xp_reward=m.xp_reward,
            coins_reward=m.coins_reward,
            icon=m.icon,
            is_completed=is_completed,
            is_claimed=is_claimed
        ))

    top_students = db.query(StudentProfile).order_by(desc(StudentProfile.xp)).limit(10).all()
    leaderboard = [
        LeaderboardUserResponse(
            rank=i + 1,
            student_id=s.id,
            full_name=s.full_name,
            student_class=s.student_class,
            level=s.level,
            xp=s.xp,
            is_current_user=(s.id == student.id)
        )
        for i, s in enumerate(top_students)
    ]

    return GamificationSummaryResponse(
        level=student.level,
        xp=student.xp,
        next_level_xp=next_level_xp,
        coins=student.coins,
        streak=student.streak,
        badges_count=len(unlocked_badge_ids),
        total_badges=len(all_badges),
        unlocked_badges=badge_responses,
        daily_missions=mission_responses,
        leaderboard_top=leaderboard
    )

@router.get("/badges", response_model=List[BadgeResponse])
def get_badges(
    student: StudentProfile = Depends(get_current_student),
    db: Session = Depends(get_db)
):
    all_badges = db.query(Badge).all()
    unlocked_map = {sb.badge_id: sb.unlocked_at for sb in student.badges}
    return [
        BadgeResponse(
            id=b.id,
            slug=b.slug,
            title_en=b.title_en,
            title_hi=b.title_hi,
            description_en=b.description_en,
            description_hi=b.description_hi,
            icon=b.icon,
            color_hex=b.color_hex,
            is_unlocked=(b.id in unlocked_map),
            unlocked_at=unlocked_map.get(b.id)
        )
        for b in all_badges
    ]

@router.get("/daily-missions", response_model=List[DailyMissionResponse])
def get_daily_missions(
    student: StudentProfile = Depends(get_current_student),
    db: Session = Depends(get_db)
):
    today_str = datetime.now(timezone.utc).strftime("%Y-%m-%d")
    all_missions = db.query(DailyMission).all()
    claimed_ids = {
        c.mission_id for c in db.query(StudentMissionClaim).filter(
            StudentMissionClaim.student_id == student.id,
            StudentMissionClaim.claim_date == today_str
        ).all()
    }

    res = []
    for m in all_missions:
        is_completed = False
        if m.slug == "mission_lesson":
            is_completed = (student.completed_chapters_count >= m.target_count)
        elif m.slug == "mission_quiz":
            is_completed = (student.completed_quizzes_count >= m.target_count)

        res.append(DailyMissionResponse(
            id=m.id,
            slug=m.slug,
            title_en=m.title_en,
            title_hi=m.title_hi,
            description_en=m.description_en,
            description_hi=m.description_hi,
            target_count=m.target_count,
            xp_reward=m.xp_reward,
            coins_reward=m.coins_reward,
            icon=m.icon,
            is_completed=is_completed,
            is_claimed=(m.id in claimed_ids)
        ))
    return res

@router.post("/daily-missions/{mission_id}/claim")
def claim_mission(
    mission_id: int,
    student: StudentProfile = Depends(get_current_student),
    db: Session = Depends(get_db)
):
    mission = db.query(DailyMission).filter(DailyMission.id == mission_id).first()
    if not mission:
        raise HTTPException(status_code=404, detail="Mission not found")

    is_completed = False
    if mission.slug == "mission_lesson":
        is_completed = (student.completed_chapters_count >= mission.target_count)
    elif mission.slug == "mission_quiz":
        is_completed = (student.completed_quizzes_count >= mission.target_count)

    if not is_completed:
        raise HTTPException(status_code=400, detail="Mission requirements not yet met today")

    success = GamificationService.claim_mission(db, student, mission)
    if not success:
        raise HTTPException(status_code=400, detail="Mission already claimed today")

    return {
        "message": "Mission rewards claimed successfully!",
        "xp_reward": mission.xp_reward,
        "coins_reward": mission.coins_reward,
        "new_xp": student.xp,
        "new_coins": student.coins
    }

@router.get("/leaderboard", response_model=List[LeaderboardUserResponse])
def get_leaderboard(
    student: StudentProfile = Depends(get_current_student),
    db: Session = Depends(get_db)
):
    top_students = db.query(StudentProfile).order_by(desc(StudentProfile.xp)).limit(20).all()
    return [
        LeaderboardUserResponse(
            rank=i + 1,
            student_id=s.id,
            full_name=s.full_name,
            student_class=s.student_class,
            level=s.level,
            xp=s.xp,
            is_current_user=(s.id == student.id)
        )
        for i, s in enumerate(top_students)
    ]

@router.get("/rewards", response_model=List[RewardItemResponse])
def get_rewards(
    student: StudentProfile = Depends(get_current_student),
    db: Session = Depends(get_db)
):
    items = db.query(RewardItem).all()
    purchased_ids = {p.reward_id for p in student.reward_purchases}
    return [
        RewardItemResponse(
            id=r.id,
            slug=r.slug,
            title_en=r.title_en,
            title_hi=r.title_hi,
            description_en=r.description_en,
            description_hi=r.description_hi,
            cost_coins=r.cost_coins,
            icon=r.icon,
            color_hex=r.color_hex,
            is_purchased=(r.id in purchased_ids)
        )
        for r in items
    ]

@router.post("/rewards/{reward_id}/purchase")
def purchase_reward(
    reward_id: int,
    student: StudentProfile = Depends(get_current_student),
    db: Session = Depends(get_db)
):
    reward = db.query(RewardItem).filter(RewardItem.id == reward_id).first()
    if not reward:
        raise HTTPException(status_code=404, detail="Reward item not found")

    if student.coins < reward.cost_coins:
        raise HTTPException(status_code=400, detail="Insufficient coins")

    success = GamificationService.purchase_reward(db, student, reward)
    if not success:
        raise HTTPException(status_code=400, detail="Reward already purchased")

    return {
        "message": f"Successfully purchased {reward.title_en}!",
        "coins_spent": reward.cost_coins,
        "remaining_coins": student.coins
    }

@router.get("/transactions", response_model=List[TransactionResponse])
def get_transactions(
    student: StudentProfile = Depends(get_current_student),
    db: Session = Depends(get_db)
):
    xp_txs = [
        TransactionResponse(id=t.id, type="xp", amount=t.amount, reason=t.reason, created_at=t.created_at)
        for t in student.xp_transactions[-15:]
    ]
    coin_txs = [
        TransactionResponse(id=t.id, type="coin", amount=t.amount, reason=t.reason, created_at=t.created_at)
        for t in student.coin_transactions[-15:]
    ]
    all_txs = sorted(xp_txs + coin_txs, key=lambda x: x.created_at, reverse=True)
    return all_txs[:20]
