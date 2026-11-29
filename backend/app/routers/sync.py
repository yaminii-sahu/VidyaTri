from datetime import datetime, timezone
from fastapi import APIRouter, Depends, status
from sqlalchemy.orm import Session
from app.core.database import get_db
from app.core.dependencies import get_current_student
from app.models import StudentProfile
from app.schemas import SyncBatchRequest, SyncBatchResponse, StudentProfileResponse
from app.services.sync_service import SyncService
from app.routers.students import get_my_profile

router = APIRouter(prefix="/sync", tags=["Offline-First Synchronization"])

@router.post("/batch", response_model=SyncBatchResponse)
def sync_batch(
    req: SyncBatchRequest,
    student: StudentProfile = Depends(get_current_student),
    db: Session = Depends(get_db)
):
    processed_count, results = SyncService.process_sync_batch(db, student, req.events)
    db.refresh(student)

    profile_res = get_my_profile(student)

    return SyncBatchResponse(
        success=True,
        processed_count=processed_count,
        results=results,
        server_timestamp=datetime.now(timezone.utc),
        updated_profile=profile_res
    )

@router.get("/status")
def get_sync_status(
    student: StudentProfile = Depends(get_current_student),
    db: Session = Depends(get_db)
):
    recent_syncs = student.sync_events[-5:] if student.sync_events else []
    return {
        "status": "online",
        "server_timestamp": datetime.now(timezone.utc),
        "student_id": student.id,
        "last_sync": recent_syncs[-1].server_timestamp if recent_syncs else None,
        "total_synced_events": len(student.sync_events)
    }
