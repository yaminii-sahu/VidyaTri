from datetime import datetime, timezone
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from app.core.database import get_db
from app.core.dependencies import get_current_student, get_current_user
from app.models import StudentProfile, User
from app.schemas import StudentProfileResponse, StudentProfileUpdate, StudentStatsResponse

router = APIRouter(prefix="/students", tags=["Students"])

@router.get("/me", response_model=StudentProfileResponse)
def get_my_profile(student: StudentProfile = Depends(get_current_student)):
    return StudentProfileResponse(
        id=student.id,
        user_id=student.user_id,
        full_name=student.full_name,
        username=student.user.username,
        email=student.user.email,
        phone_number=student.user.phone_number,
        student_class=student.student_class,
        medium=student.medium,
        profile_image_url=student.profile_image_url,
        level=student.level,
        xp=student.xp,
        coins=student.coins,
        streak=student.streak,
        completed_chapters_count=student.completed_chapters_count,
        completed_quizzes_count=student.completed_quizzes_count,
        last_active_date=student.last_active_date,
        created_at=student.created_at,
        updated_at=student.updated_at
    )

@router.patch("/me", response_model=StudentProfileResponse)
def update_my_profile(
    req: StudentProfileUpdate,
    student: StudentProfile = Depends(get_current_student),
    db: Session = Depends(get_db)
):
    if req.full_name is not None:
        student.full_name = req.full_name
    if req.phone_number is not None:
        student.user.phone_number = req.phone_number
    if req.student_class is not None:
        student.student_class = req.student_class
    if req.medium is not None:
        student.medium = req.medium
    if req.profile_image_url is not None:
        student.profile_image_url = req.profile_image_url

    student.updated_at = datetime.now(timezone.utc)
    db.commit()
    db.refresh(student)

    return get_my_profile(student)

@router.patch("/me/class")
def update_student_class(
    student_class: int,
    student: StudentProfile = Depends(get_current_student),
    db: Session = Depends(get_db)
):
    if student_class < 1 or student_class > 12:
        raise HTTPException(status_code=400, detail="Class must be between 1 and 12")
    student.student_class = student_class
    student.updated_at = datetime.now(timezone.utc)
    db.commit()
    return {"message": "Class updated successfully", "student_class": student_class}

@router.patch("/me/medium")
def update_student_medium(
    medium: str,
    student: StudentProfile = Depends(get_current_student),
    db: Session = Depends(get_db)
):
    if medium not in ["English", "Hindi"]:
        raise HTTPException(status_code=400, detail="Medium must be English or Hindi")
    student.medium = medium
    student.updated_at = datetime.now(timezone.utc)
    db.commit()
    return {"message": "Medium updated successfully", "medium": medium}

@router.get("/me/stats", response_model=StudentStatsResponse)
def get_student_stats(student: StudentProfile = Depends(get_current_student)):
    total_attempts = len(student.quiz_attempts)
    avg_accuracy = (
        sum(a.accuracy for a in student.quiz_attempts) / total_attempts * 100
        if total_attempts > 0 else 0.0
    )

    return StudentStatsResponse(
        student_id=student.id,
        full_name=student.full_name,
        student_class=student.student_class,
        medium=student.medium,
        level=student.level,
        xp=student.xp,
        coins=student.coins,
        streak=student.streak,
        completed_chapters=student.completed_chapters_count,
        completed_quizzes=student.completed_quizzes_count,
        average_accuracy=round(avg_accuracy, 1),
        total_quiz_attempts=total_attempts
    )
