import json
from datetime import datetime, timezone
from typing import List, Optional
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from app.core.database import get_db
from app.core.dependencies import get_current_student
from app.models import StudentProfile, Quiz, Question, QuizAttempt, QuizAnswerRecord
from app.schemas import (
    QuizSummaryResponse, QuizDetailResponse, QuestionResponse,
    QuizSubmissionRequest, QuizResultResponse, AnswerEvaluationResult,
    QuizAttemptHistoryResponse
)
from app.services.gamification_service import GamificationService

router = APIRouter(prefix="/quizzes", tags=["Quizzes and Assessments"])

@router.get("/", response_model=List[QuizSummaryResponse])
def get_available_quizzes(
    category: Optional[str] = None,
    subject: Optional[str] = None,
    student: StudentProfile = Depends(get_current_student),
    db: Session = Depends(get_db)
):
    query = db.query(Quiz).filter(
        Quiz.min_class <= student.student_class,
        Quiz.max_class >= student.student_class
    )
    if category:
        query = query.filter(Quiz.category == category)
    if subject:
        query = query.filter(Quiz.subject_name.ilike(f"%{subject}%"))

    quizzes = query.all()
    results = []
    for q in quizzes:
        count = len(q.questions)
        pot_xp = (count * q.base_xp_per_question) + q.bonus_xp
        pot_coins = (count * q.base_coins_per_question) + q.bonus_coins
        results.append(QuizSummaryResponse(
            id=q.id,
            slug=q.slug,
            title_en=q.title_en,
            title_hi=q.title_hi,
            subject_name=q.subject_name,
            category=q.category,
            total_questions=count,
            time_limit_seconds=q.time_limit_seconds,
            potential_xp=pot_xp,
            potential_coins=pot_coins
        ))
    return results

@router.get("/history", response_model=List[QuizAttemptHistoryResponse])
def get_quiz_history(
    student: StudentProfile = Depends(get_current_student),
    db: Session = Depends(get_db)
):
    attempts = db.query(QuizAttempt).filter(
        QuizAttempt.student_id == student.id
    ).order_by(QuizAttempt.completed_at.desc()).limit(20).all()
    return attempts

@router.get("/{quiz_id}", response_model=QuizDetailResponse)
def get_quiz_detail(
    quiz_id: int,
    student: StudentProfile = Depends(get_current_student),
    db: Session = Depends(get_db)
):
    quiz = db.query(Quiz).filter(Quiz.id == quiz_id).first()
    if not quiz:
        raise HTTPException(status_code=404, detail="Quiz not found")

    questions_res = []
    for q in quiz.questions:
        try:
            opts_en = json.loads(q.options_en)
            opts_hi = json.loads(q.options_hi)
        except Exception:
            opts_en = [q.options_en]
            opts_hi = [q.options_hi]

        questions_res.append(QuestionResponse(
            id=q.id,
            question_en=q.question_en,
            question_hi=q.question_hi,
            options_en=opts_en,
            options_hi=opts_hi,
            explanation_en=q.explanation_en,
            explanation_hi=q.explanation_hi
        ))

    count = len(quiz.questions)
    pot_xp = (count * quiz.base_xp_per_question) + quiz.bonus_xp
    pot_coins = (count * quiz.base_coins_per_question) + quiz.bonus_coins

    return QuizDetailResponse(
        id=quiz.id,
        slug=quiz.slug,
        title_en=quiz.title_en,
        title_hi=quiz.title_hi,
        subject_name=quiz.subject_name,
        category=quiz.category,
        total_questions=count,
        time_limit_seconds=quiz.time_limit_seconds,
        potential_xp=pot_xp,
        potential_coins=pot_coins,
        questions=questions_res
    )

@router.post("/{quiz_id}/submit", response_model=QuizResultResponse)
def submit_quiz_answers(
    quiz_id: int,
    submission: QuizSubmissionRequest,
    student: StudentProfile = Depends(get_current_student),
    db: Session = Depends(get_db)
):
    quiz = db.query(Quiz).filter(Quiz.id == quiz_id).first()
    if not quiz:
        raise HTTPException(status_code=404, detail="Quiz not found")

    # 1. Server-Side Answer Evaluation (Never trust frontend score)
    score = 0
    total_q = len(quiz.questions)
    evaluations: List[AnswerEvaluationResult] = []
    question_map = {q.id: q for q in quiz.questions}

    # Create attempt record
    attempt = QuizAttempt(
        student_id=student.id,
        quiz_id=quiz.id,
        quiz_title=quiz.title_en,
        subject=quiz.subject_name,
        score=0,
        total_questions=total_q,
        accuracy=0.0,
        xp_earned=0,
        coins_earned=0,
        completed_at=datetime.now(timezone.utc),
        client_event_id=submission.client_event_id
    )
    db.add(attempt)
    db.commit()
    db.refresh(attempt)

    for ans in submission.answers:
        q = question_map.get(ans.question_id)
        if not q:
            continue
        is_corr = (ans.selected_index == q.correct_index)
        if is_corr:
            score += 1

        record = QuizAnswerRecord(
            attempt_id=attempt.id,
            question_id=q.id,
            selected_index=ans.selected_index,
            is_correct=is_corr
        )
        db.add(record)

        evaluations.append(AnswerEvaluationResult(
            question_id=q.id,
            selected_index=ans.selected_index,
            correct_index=q.correct_index,
            is_correct=is_corr,
            explanation_en=q.explanation_en,
            explanation_hi=q.explanation_hi
        ))

    accuracy = score / total_q if total_q > 0 else 0.0
    perfect_score = (score == total_q and total_q > 0)

    xp_earned = (score * quiz.base_xp_per_question) + (quiz.bonus_xp if perfect_score else 5)
    coins_earned = (score * quiz.base_coins_per_question) + (quiz.bonus_coins if perfect_score else 2)

    attempt.score = score
    attempt.accuracy = accuracy
    attempt.xp_earned = xp_earned
    attempt.coins_earned = coins_earned
    student.completed_quizzes_count += 1
    db.commit()

    # Gamification rewards
    idempotency_key = submission.client_event_id if submission.client_event_id else f"quiz_att_{attempt.id}"
    GamificationService.add_xp(db, student, xp_earned, f"Quiz: {quiz.title_en}", idempotency_key=f"xp_{idempotency_key}")
    GamificationService.add_coins(db, student, coins_earned, f"Quiz: {quiz.title_en}", idempotency_key=f"coin_{idempotency_key}")
    GamificationService.update_streak(db, student)

    return QuizResultResponse(
        attempt_id=attempt.id,
        quiz_id=quiz.id,
        quiz_title=quiz.title_en,
        subject=quiz.subject_name,
        score=score,
        total_questions=total_q,
        accuracy=round(accuracy, 2),
        xp_earned=xp_earned,
        coins_earned=coins_earned,
        new_total_xp=student.xp,
        new_total_coins=student.coins,
        new_level=student.level,
        evaluations=evaluations
    )

