from typing import List
from fastapi import Depends, HTTPException, status
from sqlalchemy.orm import Session
from app.core import firebase as firebase_core
from app.core.database import get_db
from app.core.firebase import FirebaseNotConfiguredError, FirebaseTokenError
from app.core.security import oauth2_scheme, decode_token
from app.models import User, StudentProfile, UserRole

def get_current_user(
    token: str = Depends(oauth2_scheme),
    db: Session = Depends(get_db)
) -> User:
    try:
        payload = decode_token(token)
        user_id = payload.get("sub")
        token_type = payload.get("type")

        if not user_id or token_type != "access":
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Invalid access token",
                headers={"WWW-Authenticate": "Bearer"},
            )

        user = db.query(User).filter(User.id == int(user_id)).first()
        if not user:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="User not found",
            )
    except HTTPException as jwt_exc:
        if not firebase_core.is_firebase_configured():
            raise jwt_exc
        try:
            claims = firebase_core.verify_firebase_id_token(token)
            user = firebase_core.find_or_create_user_from_firebase_claims(db, claims)
        except (FirebaseTokenError, FirebaseNotConfiguredError):
            raise jwt_exc

    if not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Inactive user account",
        )
    return user

def get_current_student(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
) -> StudentProfile:
    if current_user.role != UserRole.STUDENT:
        # Check if student profile exists regardless
        profile = db.query(StudentProfile).filter(StudentProfile.user_id == current_user.id).first()
        if profile:
            return profile
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Operation requires a student profile",
        )
    
    profile = db.query(StudentProfile).filter(StudentProfile.user_id == current_user.id).first()
    if not profile:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Student profile not found",
        )
    return profile

def require_role(allowed_roles: List[UserRole]):
    def role_checker(current_user: User = Depends(get_current_user)) -> User:
        if current_user.role not in allowed_roles:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail=f"Access denied: Requires role {[r.value for r in allowed_roles]}",
            )
        return current_user
    return role_checker
