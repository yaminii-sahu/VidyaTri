from datetime import datetime, timezone
from typing import List
from fastapi import APIRouter, Depends, HTTPException, Request, status
from sqlalchemy.orm import Session
from app.core.config import settings
from app.core.database import get_db
from app.core.dependencies import get_current_student
from app.core.limiter import limiter
from app.models import StudentProfile, AiConversation
from app.schemas import AiQueryRequest, AiQueryResponse, AiMessageResponse
from app.services.ai_service import AiService

router = APIRouter(prefix="/ai-tutor", tags=["AI Tutor"])

@router.post("/ask", response_model=AiQueryResponse)
@limiter.limit(lambda: settings.RATE_LIMIT_AI)
async def ask_doubt(
    request: Request,
    req: AiQueryRequest,
    student: StudentProfile = Depends(get_current_student),
    db: Session = Depends(get_db)
):
    lang = req.language or student.medium
    conv_id, response_text = await AiService.solve_doubt(
        db=db,
        student=student,
        query=req.query,
        subject=req.subject or "General",
        language=lang,
        conversation_id=req.conversation_id
    )

    suggested_quiz = None
    q_low = req.query.lower()
    if "math" in q_low or "fraction" in q_low or "place value" in q_low or "संख्या" in q_low:
        suggested_quiz = "Mathematics Practice Quiz"
    elif "science" in q_low or "matter" in q_low or "photo" in q_low or "पदार्थ" in q_low:
        suggested_quiz = "Science Challenge"

    return AiQueryResponse(
        conversation_id=conv_id,
        response_text=response_text,
        subject=req.subject or "General",
        language=lang,
        suggested_quiz_category=suggested_quiz,
        created_at=datetime.now(timezone.utc)
    )

@router.get("/conversations")
def get_conversations(
    student: StudentProfile = Depends(get_current_student),
    db: Session = Depends(get_db)
):
    convs = db.query(AiConversation).filter(
        AiConversation.student_id == student.id
    ).order_by(AiConversation.created_at.desc()).limit(15).all()

    return [
        {
            "id": c.id,
            "subject": c.subject,
            "created_at": c.created_at,
            "message_count": len(c.messages),
            "last_message": c.messages[-1].text if c.messages else ""
        }
        for c in convs
    ]

@router.get("/conversations/{conversation_id}", response_model=List[AiMessageResponse])
def get_conversation_messages(
    conversation_id: int,
    student: StudentProfile = Depends(get_current_student),
    db: Session = Depends(get_db)
):
    conv = db.query(AiConversation).filter(
        AiConversation.id == conversation_id,
        AiConversation.student_id == student.id
    ).first()
    if not conv:
        raise HTTPException(status_code=404, detail="Conversation not found")
    return conv.messages
