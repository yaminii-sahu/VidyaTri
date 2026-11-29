from datetime import datetime, timezone
from typing import List
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from app.core.database import get_db
from app.core.dependencies import get_current_user, require_role
from app.models import (
    User, UserRole, StudentProfile, ParentStudentLink, TeacherClassLink,
    SchoolClass, Subject, Chapter, QuizAttempt
)
from app.schemas import (
    ParentDashboardResponse, TeacherDashboardResponse, AdminPlatformStatsResponse,
    StudentStatsResponse
)
from app.services.seed_service import seed_database

router = APIRouter(prefix="/dashboards", tags=["Role-Based Dashboards"])

@router.get("/parent", response_model=ParentDashboardResponse)
def get_parent_dashboard(
    current_user: User = Depends(require_role([UserRole.PARENT, UserRole.ADMIN])),
    db: Session = Depends(get_db)
):
    links = db.query(ParentStudentLink).filter(
        ParentStudentLink.parent_user_id == current_user.id
    ).all()

    student_stats: List[StudentStatsResponse] = []
    for link in links:
        s = link.student
        total_attempts = len(s.quiz_attempts)
        avg_acc = (
            sum(a.accuracy for a in s.quiz_attempts) / total_attempts * 100
            if total_attempts > 0 else 0.0
        )
        student_stats.append(StudentStatsResponse(
            student_id=s.id,
            full_name=s.full_name,
            student_class=s.student_class,
            medium=s.medium,
            level=s.level,
            xp=s.xp,
            coins=s.coins,
            streak=s.streak,
            completed_chapters=s.completed_chapters_count,
            completed_quizzes=s.completed_quizzes_count,
            average_accuracy=round(avg_acc, 1),
            total_quiz_attempts=total_attempts
        ))

    return ParentDashboardResponse(
        parent_id=current_user.id,
        students=student_stats
    )

@router.post("/parent/link-student")
def link_student_to_parent(
    student_username: str,
    current_user: User = Depends(require_role([UserRole.PARENT, UserRole.ADMIN])),
    db: Session = Depends(get_db)
):
    student_user = db.query(User).filter(User.username == student_username).first()
    if not student_user or not student_user.student_profile:
        raise HTTPException(status_code=404, detail="Student profile not found")

    student_profile = student_user.student_profile
    existing = db.query(ParentStudentLink).filter(
        ParentStudentLink.parent_user_id == current_user.id,
        ParentStudentLink.student_id == student_profile.id
    ).first()

    if existing:
        return {"message": "Student already linked"}

    link = ParentStudentLink(
        parent_user_id=current_user.id,
        student_id=student_profile.id,
        verified=True,
        created_at=datetime.now(timezone.utc)
    )
    db.add(link)
    db.commit()
    return {"message": f"Successfully linked student {student_profile.full_name}"}

@router.get("/teacher", response_model=TeacherDashboardResponse)
def get_teacher_dashboard(
    current_user: User = Depends(require_role([UserRole.TEACHER, UserRole.ADMIN])),
    db: Session = Depends(get_db)
):
    teacher_links = db.query(TeacherClassLink).filter(
        TeacherClassLink.teacher_user_id == current_user.id
    ).all()

    assigned_classes = [link.class_number for link in teacher_links]
    if not assigned_classes:
        # Default to classes 6 to 8 for broad teacher view if none explicitly assigned
        assigned_classes = [6, 7, 8]

    students = db.query(StudentProfile).filter(
        StudentProfile.student_class.in_(assigned_classes)
    ).all()

    student_stats = []
    for s in students:
        total_attempts = len(s.quiz_attempts)
        avg_acc = (
            sum(a.accuracy for a in s.quiz_attempts) / total_attempts * 100
            if total_attempts > 0 else 0.0
        )
        student_stats.append(StudentStatsResponse(
            student_id=s.id,
            full_name=s.full_name,
            student_class=s.student_class,
            medium=s.medium,
            level=s.level,
            xp=s.xp,
            coins=s.coins,
            streak=s.streak,
            completed_chapters=s.completed_chapters_count,
            completed_quizzes=s.completed_quizzes_count,
            average_accuracy=round(avg_acc, 1),
            total_quiz_attempts=total_attempts
        ))

    return TeacherDashboardResponse(
        teacher_id=current_user.id,
        classes=assigned_classes,
        total_students=len(students),
        students=student_stats
    )

@router.get("/admin/stats", response_model=AdminPlatformStatsResponse)
def get_admin_stats(
    current_user: User = Depends(require_role([UserRole.ADMIN])),
    db: Session = Depends(get_db)
):
    total_users = db.query(User).count()
    total_students = db.query(User).filter(User.role == UserRole.STUDENT).count()
    total_parents = db.query(User).filter(User.role == UserRole.PARENT).count()
    total_teachers = db.query(User).filter(User.role == UserRole.TEACHER).count()
    total_attempts = db.query(QuizAttempt).count()
    total_classes = db.query(SchoolClass).count()
    total_subjects = db.query(Subject).count()
    total_chapters = db.query(Chapter).count()

    total_lessons_completed = sum(
        s.completed_chapters_count for s in db.query(StudentProfile).all()
    )

    return AdminPlatformStatsResponse(
        total_users=total_users,
        total_students=total_students,
        total_parents=total_parents,
        total_teachers=total_teachers,
        total_quiz_attempts=total_attempts,
        total_lessons_completed=total_lessons_completed,
        classes_count=total_classes,
        subjects_count=total_subjects,
        chapters_count=total_chapters
    )

@router.post("/admin/seed")
def seed_content(
    current_user: User = Depends(require_role([UserRole.ADMIN])),
    db: Session = Depends(get_db)
):
    seed_database(db)
    return {"message": "Database successfully seeded with classes, subjects, chapters, and quizzes"}
