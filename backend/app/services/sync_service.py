import json
from datetime import datetime, timezone
from typing import List, Dict, Any, Tuple, Optional
from sqlalchemy.orm import Session
from app.models import (
    StudentProfile, SyncEvent, Chapter, LessonProgress,
    Quiz, QuizAttempt, DailyMission, RewardItem
)
from app.schemas import SyncItem, SyncEventResult
from app.services.gamification_service import GamificationService

class SyncService:
    @staticmethod
    def process_sync_batch(db: Session, student: StudentProfile, items: List[SyncItem]) -> Tuple[int, List[SyncEventResult]]:
        results: List[SyncEventResult] = []
        processed_count = 0

        for item in items:
            # 1. Idempotency Check: Check if event_id has already been processed
            existing_event = db.query(SyncEvent).filter(
                SyncEvent.client_event_id == item.client_event_id
            ).first()

            if existing_event:
                results.append(SyncEventResult(
                    client_event_id=item.client_event_id,
                    status="duplicate",
                    message="Event already processed"
                ))
                continue

            # 2. Process according to event_type
            status = "applied"
            msg = None

            try:
                if item.event_type == "lesson_complete":
                    status, msg = SyncService._apply_lesson_complete(db, student, item.payload, item.client_event_id)
                elif item.event_type == "quiz_attempt":
                    status, msg = SyncService._apply_quiz_attempt(db, student, item.payload, item.client_event_id)
                elif item.event_type == "mission_claim":
                    status, msg = SyncService._apply_mission_claim(db, student, item.payload, item.client_event_id)
                elif item.event_type == "reward_purchase":
                    status, msg = SyncService._apply_reward_purchase(db, student, item.payload, item.client_event_id)
                elif item.event_type == "profile_update":
                    status, msg = SyncService._apply_profile_update(db, student, item.payload, item.client_timestamp)
                else:
                    status = "ignored"
                    msg = f"Unknown event type: {item.event_type}"

                # 3. Log SyncEvent
                ev = SyncEvent(
                    student_id=student.id,
                    client_event_id=item.client_event_id,
                    event_type=item.event_type,
                    payload_json=json.dumps(item.payload),
                    status=status,
                    client_timestamp=item.client_timestamp,
                    server_timestamp=datetime.now(timezone.utc)
                )
                db.add(ev)
                db.commit()
                processed_count += 1

            except Exception as e:
                db.rollback()
                status = "error"
                msg = str(e)

            results.append(SyncEventResult(
                client_event_id=item.client_event_id,
                status=status,
                message=msg
            ))

        return processed_count, results

    @staticmethod
    def _apply_lesson_complete(db: Session, student: StudentProfile, payload: Dict[str, Any], event_id: str) -> Tuple[str, Optional[str]]:
        chapter_id_or_slug = payload.get("chapterId") or payload.get("chapter_id") or payload.get("slug")
        if not chapter_id_or_slug:
            return "error", "Missing chapter identifier"

        chapter = db.query(Chapter).filter(
            (Chapter.slug == str(chapter_id_or_slug)) | (Chapter.id == int(chapter_id_or_slug) if str(chapter_id_or_slug).isdigit() else False)
        ).first()

        if not chapter:
            return "ignored", f"Chapter not found: {chapter_id_or_slug}"

        progress = db.query(LessonProgress).filter(
            LessonProgress.student_id == student.id,
            LessonProgress.chapter_id == chapter.id
        ).first()

        if progress and progress.completed:
            return "duplicate", "Lesson already completed"

        if not progress:
            progress = LessonProgress(
                student_id=student.id,
                chapter_id=chapter.id,
                chapter_slug=chapter.slug,
                completed=True,
                completed_at=datetime.now(timezone.utc)
            )
            db.add(progress)
        else:
            progress.completed = True
            progress.completed_at = datetime.now(timezone.utc)
            db.add(progress)

        student.completed_chapters_count += 1
        db.add(student)
        db.commit()

        # Award XP and coins
        GamificationService.add_xp(db, student, chapter.xp_reward, f"Offline Completed Chapter: {chapter.title_en}", idempotency_key=f"xp_{event_id}")
        GamificationService.add_coins(db, student, chapter.coins_reward, f"Offline Completed Chapter: {chapter.title_en}", idempotency_key=f"coin_{event_id}")
        GamificationService.update_streak(db, student)

        return "applied", f"Completed {chapter.title_en}"

    @staticmethod
    def _apply_quiz_attempt(db: Session, student: StudentProfile, payload: Dict[str, Any], event_id: str) -> Tuple[str, Optional[str]]:
        quiz_title = payload.get("quizTitle") or payload.get("quiz_title", "Offline Quiz")
        subject = payload.get("subject", "General")
        score = int(payload.get("score", 0))
        total_questions = int(payload.get("totalQuestions") or payload.get("total_questions", 1))

        safe_score = max(0, min(score, total_questions))
        accuracy = safe_score / total_questions if total_questions > 0 else 0.0

        # Server-side calculation of rewards (never trust client XP)
        xp_earned = (safe_score * 10) + (15 if safe_score == total_questions else 5)
        coins_earned = (safe_score * 3) + (5 if safe_score == total_questions else 2)

        attempt = QuizAttempt(
            student_id=student.id,
            quiz_title=quiz_title,
            subject=subject,
            score=safe_score,
            total_questions=total_questions,
            accuracy=accuracy,
            xp_earned=xp_earned,
            coins_earned=coins_earned,
            completed_at=datetime.now(timezone.utc),
            client_event_id=event_id
        )
        db.add(attempt)
        student.completed_quizzes_count += 1
        db.add(student)
        db.commit()

        GamificationService.add_xp(db, student, xp_earned, f"Offline Quiz: {quiz_title}", idempotency_key=f"xp_{event_id}")
        GamificationService.add_coins(db, student, coins_earned, f"Offline Quiz: {quiz_title}", idempotency_key=f"coin_{event_id}")
        GamificationService.update_streak(db, student)

        return "applied", f"Quiz attempt recorded: {safe_score}/{total_questions}"

    @staticmethod
    def _apply_mission_claim(db: Session, student: StudentProfile, payload: Dict[str, Any], event_id: str) -> Tuple[str, Optional[str]]:
        mission_key = payload.get("missionKey") or payload.get("slug")
        if not mission_key:
            return "error", "Missing mission identifier"
            
        slug = mission_key.split("_")[0] if "_" in mission_key else mission_key
        mission = db.query(DailyMission).filter(DailyMission.slug.like(f"%{slug}%")).first()
        if not mission:
            return "ignored", f"Mission not found: {mission_key}"

        success = GamificationService.claim_mission(db, student, mission)
        return ("applied" if success else "duplicate"), "Mission claim processed"

    @staticmethod
    def _apply_reward_purchase(db: Session, student: StudentProfile, payload: Dict[str, Any], event_id: str) -> Tuple[str, Optional[str]]:
        reward_id_or_slug = payload.get("rewardId") or payload.get("slug")
        reward = db.query(RewardItem).filter(
            (RewardItem.slug == str(reward_id_or_slug)) | (RewardItem.id == int(reward_id_or_slug) if str(reward_id_or_slug).isdigit() else False)
        ).first()

        if not reward:
            return "ignored", f"Reward not found: {reward_id_or_slug}"

        success = GamificationService.purchase_reward(db, student, reward)
        return ("applied" if success else "error"), ("Purchased" if success else "Insufficient coins or already owned")

    @staticmethod
    def _apply_profile_update(db: Session, student: StudentProfile, payload: Dict[str, Any], client_timestamp: Optional[datetime]) -> Tuple[str, Optional[str]]:
        # Conflict Resolution: Only ignore if server profile was updated significantly later (> 1s)
        if client_timestamp and student.updated_at:
            client_dt = client_timestamp if client_timestamp.tzinfo else client_timestamp.replace(tzinfo=timezone.utc)
            server_dt = student.updated_at if student.updated_at.tzinfo else student.updated_at.replace(tzinfo=timezone.utc)
            if (server_dt - client_dt).total_seconds() > 1.0:
                return "ignored", "Server profile has more recent updates"

        if "name" in payload and payload["name"]:
            student.full_name = payload["name"]
        if "studentClass" in payload and payload["studentClass"]:
            student.student_class = int(payload["studentClass"])
        elif "class" in payload and payload["class"]:
            student.student_class = int(payload["class"])
        if "medium" in payload and payload["medium"]:
            student.medium = payload["medium"]

        student.updated_at = datetime.now(timezone.utc)
        db.add(student)
        db.commit()
        return "applied", "Profile updated"
