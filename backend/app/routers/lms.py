from datetime import datetime, timezone
from typing import List, Optional
from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session
from sqlalchemy import or_
from app.core.database import get_db
from app.core.dependencies import get_current_student
from app.models import (
    StudentProfile, SchoolClass, Subject, Chapter, Lesson, KeyTakeaway, LessonProgress
)
from app.schemas import (
    SchoolClassResponse, SubjectResponse, ChapterSummaryResponse,
    ChapterDetailResponse, LessonCompleteRequest, BookmarkRequest
)
from app.services.gamification_service import GamificationService

router = APIRouter(prefix="/lms", tags=["Learning Management System"])

@router.get("/classes", response_model=List[SchoolClassResponse])
def get_classes(db: Session = Depends(get_db)):
    return db.query(SchoolClass).order_by(SchoolClass.class_number).all()

@router.get("/subjects", response_model=List[SubjectResponse])
def get_subjects(
    class_number: Optional[int] = None,
    student: StudentProfile = Depends(get_current_student),
    db: Session = Depends(get_db)
):
    target_class = class_number or student.student_class
    subjects = db.query(Subject).all()
    results = []
    
    for s in subjects:
        total = len(s.chapters)
        completed = db.query(LessonProgress).filter(
            LessonProgress.student_id == student.id,
            LessonProgress.chapter_id.in_([c.id for c in s.chapters]),
            LessonProgress.completed == True
        ).count()
        progress = completed / total if total > 0 else 0.0

        results.append(SubjectResponse(
            id=s.id,
            slug=s.slug,
            name_en=s.name_en,
            name_hi=s.name_hi,
            description_en=s.description_en,
            description_hi=s.description_hi,
            icon=s.icon,
            color_hex=s.color_hex,
            progress=round(progress, 2),
            total_chapters=total,
            completed_chapters=completed
        ))
    return results

@router.get("/subjects/{subject_id}/chapters", response_model=List[ChapterSummaryResponse])
def get_chapters(
    subject_id: int,
    student: StudentProfile = Depends(get_current_student),
    db: Session = Depends(get_db)
):
    subject = db.query(Subject).filter(Subject.id == subject_id).first()
    if not subject:
        raise HTTPException(status_code=404, detail="Subject not found")

    chapters = db.query(Chapter).filter(Chapter.subject_id == subject_id).order_by(Chapter.order_index).all()
    results = []

    for c in chapters:
        prog = db.query(LessonProgress).filter(
            LessonProgress.student_id == student.id,
            LessonProgress.chapter_id == c.id
        ).first()

        results.append(ChapterSummaryResponse(
            id=c.id,
            slug=c.slug,
            chapter_number=c.chapter_number,
            title_en=c.title_en,
            title_hi=c.title_hi,
            summary_en=c.summary_en,
            summary_hi=c.summary_hi,
            estimated_minutes=c.estimated_minutes,
            xp_reward=c.xp_reward,
            coins_reward=c.coins_reward,
            is_completed=prog.completed if prog else False,
            is_bookmarked=prog.is_bookmarked if prog else False
        ))
    return results

@router.get("/chapters/{chapter_id}", response_model=ChapterDetailResponse)
def get_chapter_detail(
    chapter_id: int,
    student: StudentProfile = Depends(get_current_student),
    db: Session = Depends(get_db)
):
    chapter = db.query(Chapter).filter(Chapter.id == chapter_id).first()
    if not chapter:
        raise HTTPException(status_code=404, detail="Chapter not found")

    prog = db.query(LessonProgress).filter(
        LessonProgress.student_id == student.id,
        LessonProgress.chapter_id == chapter.id
    ).first()

    if not prog:
        prog = LessonProgress(
            student_id=student.id,
            chapter_id=chapter.id,
            chapter_slug=chapter.slug,
            completed=False,
            last_accessed_at=datetime.now(timezone.utc)
        )
        db.add(prog)
        db.commit()
    else:
        prog.last_accessed_at = datetime.now(timezone.utc)
        db.commit()

    return ChapterDetailResponse(
        id=chapter.id,
        slug=chapter.slug,
        chapter_number=chapter.chapter_number,
        subject_id=chapter.subject.id,
        subject_slug=chapter.subject.slug,
        subject_name_en=chapter.subject.name_en,
        subject_name_hi=chapter.subject.name_hi,
        title_en=chapter.title_en,
        title_hi=chapter.title_hi,
        summary_en=chapter.summary_en,
        summary_hi=chapter.summary_hi,
        estimated_minutes=chapter.estimated_minutes,
        xp_reward=chapter.xp_reward,
        coins_reward=chapter.coins_reward,
        is_completed=prog.completed if prog else False,
        is_bookmarked=prog.is_bookmarked if prog else False,
        sections=chapter.lessons,
        key_takeaways=chapter.key_takeaways
    )

@router.post("/chapters/{chapter_id}/complete")
def complete_chapter(
    chapter_id: int,
    req: Optional[LessonCompleteRequest] = None,
    student: StudentProfile = Depends(get_current_student),
    db: Session = Depends(get_db)
):
    chapter = db.query(Chapter).filter(Chapter.id == chapter_id).first()
    if not chapter:
        raise HTTPException(status_code=404, detail="Chapter not found")

    prog = db.query(LessonProgress).filter(
        LessonProgress.student_id == student.id,
        LessonProgress.chapter_id == chapter.id
    ).first()

    if prog and prog.completed:
        return {
            "already_completed": True,
            "message": "Lesson already completed. Duplicate rewards prevented.",
            "xp_awarded": 0,
            "coins_awarded": 0
        }

    if not prog:
        prog = LessonProgress(
            student_id=student.id,
            chapter_id=chapter.id,
            chapter_slug=chapter.slug,
            completed=True,
            completed_at=datetime.now(timezone.utc)
        )
        db.add(prog)
    else:
        prog.completed = True
        prog.completed_at = datetime.now(timezone.utc)
        db.add(prog)

    student.completed_chapters_count += 1
    db.commit()

    # Award rewards
    idempotency_key = req.client_event_id if req and req.client_event_id else f"ch_comp_{student.id}_{chapter.id}"
    GamificationService.add_xp(db, student, chapter.xp_reward, f"Completed Lesson: {chapter.title_en}", idempotency_key=f"xp_{idempotency_key}")
    GamificationService.add_coins(db, student, chapter.coins_reward, f"Completed Lesson: {chapter.title_en}", idempotency_key=f"coin_{idempotency_key}")
    GamificationService.update_streak(db, student)

    return {
        "already_completed": False,
        "message": "Chapter marked as completed!",
        "xp_awarded": chapter.xp_reward,
        "coins_awarded": chapter.coins_reward,
        "new_xp": student.xp,
        "new_coins": student.coins,
        "new_level": student.level
    }

@router.post("/chapters/{chapter_id}/bookmark")
def bookmark_chapter(
    chapter_id: int,
    req: BookmarkRequest,
    student: StudentProfile = Depends(get_current_student),
    db: Session = Depends(get_db)
):
    prog = db.query(LessonProgress).filter(
        LessonProgress.student_id == student.id,
        LessonProgress.chapter_id == chapter_id
    ).first()

    if not prog:
        chapter = db.query(Chapter).filter(Chapter.id == chapter_id).first()
        if not chapter:
            raise HTTPException(status_code=404, detail="Chapter not found")
        prog = LessonProgress(
            student_id=student.id,
            chapter_id=chapter.id,
            chapter_slug=chapter.slug,
            is_bookmarked=req.is_bookmarked
        )
        db.add(prog)
    else:
        prog.is_bookmarked = req.is_bookmarked

    db.commit()
    return {"message": "Bookmark updated", "is_bookmarked": req.is_bookmarked}

@router.get("/search")
def search_content(
    q: str = Query(..., min_length=2),
    student: StudentProfile = Depends(get_current_student),
    db: Session = Depends(get_db)
):
    term = f"%{q}%"
    chapters = db.query(Chapter).filter(
        or_(
            Chapter.title_en.ilike(term),
            Chapter.title_hi.ilike(term),
            Chapter.summary_en.ilike(term),
            Chapter.summary_hi.ilike(term)
        )
    ).limit(10).all()

    return [
        {
            "id": c.id,
            "slug": c.slug,
            "title_en": c.title_en,
            "title_hi": c.title_hi,
            "subject_name": c.subject.name_en,
            "chapter_number": c.chapter_number
        }
        for c in chapters
    ]

@router.get("/recent", response_model=List[ChapterSummaryResponse])
def get_recently_accessed(
    student: StudentProfile = Depends(get_current_student),
    db: Session = Depends(get_db)
):
    progresses = db.query(LessonProgress).filter(
        LessonProgress.student_id == student.id
    ).order_by(LessonProgress.last_accessed_at.desc()).limit(5).all()

    results = []
    for p in progresses:
        c = p.chapter
        if c:
            results.append(ChapterSummaryResponse(
                id=c.id,
                slug=c.slug,
                chapter_number=c.chapter_number,
                title_en=c.title_en,
                title_hi=c.title_hi,
                summary_en=c.summary_en,
                summary_hi=c.summary_hi,
                estimated_minutes=c.estimated_minutes,
                xp_reward=c.xp_reward,
                coins_reward=c.coins_reward,
                is_completed=p.completed,
                is_bookmarked=p.is_bookmarked
            ))
    return results
