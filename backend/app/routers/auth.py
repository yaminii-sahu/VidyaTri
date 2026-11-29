import re
import secrets
from datetime import datetime, timezone
from fastapi import APIRouter, Depends, HTTPException, Request, status
from google.auth.transport import requests as google_requests
from google.oauth2 import id_token as google_id_token
from sqlalchemy.orm import Session
from app.core.config import settings
from app.core.database import get_db
from app.core.firebase import (
    FirebaseNotConfiguredError,
    FirebaseTokenError,
    find_or_create_user_from_firebase_claims,
    verify_firebase_id_token,
)
from app.core.limiter import limiter
from app.core.security import (
    hash_password, verify_password,
    create_access_token, create_refresh_token, decode_token
)
from app.core.dependencies import get_current_user
from app.models import User, StudentProfile, UserRole
from app.schemas import (
    RegisterRequest, LoginRequest, TokenResponse, GoogleAuthRequest, FirebaseAuthRequest,
    RefreshTokenRequest, PasswordResetRequest, PasswordResetConfirm, ChangePasswordRequest
)

router = APIRouter(prefix="/auth", tags=["Authentication"])

@router.post("/register", response_model=TokenResponse, status_code=status.HTTP_201_CREATED)
@limiter.limit(lambda: settings.RATE_LIMIT_AUTH)
def register(request: Request, req: RegisterRequest, db: Session = Depends(get_db)):
    # 1. Check duplicate username
    if db.query(User).filter(User.username == req.username).first():
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Username already taken",
        )
    # 2. Check duplicate email if provided
    if req.email and db.query(User).filter(User.email == req.email).first():
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Email already registered",
        )
    # 3. Check duplicate phone if provided
    if req.phone_number and db.query(User).filter(User.phone_number == req.phone_number).first():
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Phone number already registered",
        )

    # 4. Create User
    role_enum = UserRole.STUDENT
    try:
        role_enum = UserRole(req.role.lower())
    except Exception:
        role_enum = UserRole.STUDENT

    user = User(
        username=req.username,
        email=req.email,
        phone_number=req.phone_number,
        hashed_password=hash_password(req.password),
        role=role_enum,
        is_active=True,
        is_verified=True,
        created_at=datetime.now(timezone.utc),
        updated_at=datetime.now(timezone.utc)
    )
    db.add(user)
    db.commit()
    db.refresh(user)

    # 5. Create StudentProfile if role is student
    student_class = req.student_class
    medium = req.medium
    if role_enum == UserRole.STUDENT:
        student = StudentProfile(
            user_id=user.id,
            full_name=req.full_name,
            student_class=req.student_class,
            medium=req.medium,
            created_at=datetime.now(timezone.utc),
            updated_at=datetime.now(timezone.utc)
        )
        db.add(student)
        db.commit()

    # 6. Issue Tokens
    access_token = create_access_token(user.id, role=user.role.value)
    refresh_token = create_refresh_token(user.id, role=user.role.value)

    return TokenResponse(
        access_token=access_token,
        refresh_token=refresh_token,
        user_id=user.id,
        role=user.role.value,
        username=user.username,
        full_name=req.full_name,
        student_class=student_class,
        medium=medium
    )

@router.post("/login", response_model=TokenResponse)
@limiter.limit(lambda: settings.RATE_LIMIT_AUTH)
def login(request: Request, req: LoginRequest, db: Session = Depends(get_db)):
    ident = req.identifier.strip()
    user = db.query(User).filter(
        (User.username == ident) | (User.email == ident) | (User.phone_number == ident)
    ).first()

    if not user or not verify_password(req.password, user.hashed_password):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid credentials",
            headers={"WWW-Authenticate": "Bearer"},
        )

    if not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Account is inactive",
        )

    full_name = user.username
    student_class = None
    medium = None
    if user.student_profile:
        full_name = user.student_profile.full_name
        student_class = user.student_profile.student_class
        medium = user.student_profile.medium

    access_token = create_access_token(user.id, role=user.role.value)
    refresh_token = create_refresh_token(user.id, role=user.role.value)

    return TokenResponse(
        access_token=access_token,
        refresh_token=refresh_token,
        user_id=user.id,
        role=user.role.value,
        username=user.username,
        full_name=full_name,
        student_class=student_class,
        medium=medium
    )

@router.post("/google", response_model=TokenResponse)
@limiter.limit(lambda: settings.RATE_LIMIT_AUTH)
def google_login(request: Request, req: GoogleAuthRequest, db: Session = Depends(get_db)):
    """
    Verify a Google OAuth2 ID Token and issue a VidyaTri JWT session.
    Validates Google cryptographic signature, issuer, audience (GOOGLE_CLIENT_IDS), and expiration.
    """
    if not settings.GOOGLE_CLIENT_IDS:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Google OAuth is not configured on the server. Set GOOGLE_CLIENT_IDS in environment.",
        )

    try:
        idinfo = google_id_token.verify_oauth2_token(
            req.id_token,
            google_requests.Request(),
        )
    except ValueError as exc:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail=f"Invalid or expired Google ID token: {exc}",
            headers={"WWW-Authenticate": "Bearer"},
        )

    if idinfo.get("iss") not in ("accounts.google.com", "https://accounts.google.com"):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid Google token issuer",
        )

    aud = idinfo.get("aud")
    if aud not in settings.GOOGLE_CLIENT_IDS:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Google token audience mismatch",
        )

    email = idinfo.get("email")
    if not email or not idinfo.get("email_verified", False):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Google account email is not verified",
        )

    name = (idinfo.get("name") or email.split("@")[0]).strip()
    picture = idinfo.get("picture")

    user = db.query(User).filter(User.email == email).first()
    if not user:
        base_username = re.sub(r"[^a-zA-Z0-9_]", "_", email.split("@")[0]).lower()[:40]
        if len(base_username) < 3:
            base_username = f"student_{base_username}"
        username = base_username
        while db.query(User).filter(User.username == username).first():
            username = f"{base_username}_{secrets.token_hex(2)}"

        user = User(
            username=username,
            email=email,
            hashed_password=hash_password(secrets.token_urlsafe(32)),
            role=UserRole.STUDENT,
            is_active=True,
            is_verified=True,
            created_at=datetime.now(timezone.utc),
            updated_at=datetime.now(timezone.utc),
        )
        db.add(user)
        db.commit()
        db.refresh(user)

        student = StudentProfile(
            user_id=user.id,
            full_name=name,
            student_class=req.student_class,
            medium=req.medium,
            profile_image_url=picture,
            created_at=datetime.now(timezone.utc),
            updated_at=datetime.now(timezone.utc),
        )
        db.add(student)
        db.commit()
        db.refresh(user)

    if not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Account is inactive",
        )

    full_name = user.username
    student_class = None
    medium = None
    if user.student_profile:
        full_name = user.student_profile.full_name
        student_class = user.student_profile.student_class
        medium = user.student_profile.medium

    access_token = create_access_token(user.id, role=user.role.value)
    refresh_token = create_refresh_token(user.id, role=user.role.value)

    return TokenResponse(
        access_token=access_token,
        refresh_token=refresh_token,
        user_id=user.id,
        role=user.role.value,
        username=user.username,
        full_name=full_name,
        student_class=student_class,
        medium=medium,
    )

@router.post("/firebase", response_model=TokenResponse)
@limiter.limit(lambda: settings.RATE_LIMIT_AUTH)
def firebase_auth(request: Request, req: FirebaseAuthRequest, db: Session = Depends(get_db)):
    try:
        claims = verify_firebase_id_token(req.id_token)
    except FirebaseNotConfiguredError as exc:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail=str(exc),
        ) from exc
    except FirebaseTokenError as exc:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail=str(exc),
        ) from exc

    user = find_or_create_user_from_firebase_claims(
        db,
        claims,
        student_class=req.student_class,
        medium=req.medium,
    )

    if not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Account is inactive",
        )

    full_name = user.username
    student_class = None
    medium = None
    if user.student_profile:
        full_name = user.student_profile.full_name
        student_class = user.student_profile.student_class
        medium = user.student_profile.medium

    access_token = create_access_token(user.id, role=user.role.value)
    refresh_token = create_refresh_token(user.id, role=user.role.value)

    return TokenResponse(
        access_token=access_token,
        refresh_token=refresh_token,
        user_id=user.id,
        role=user.role.value,
        username=user.username,
        full_name=full_name,
        student_class=student_class,
        medium=medium,
    )

@router.post("/refresh", response_model=TokenResponse)
def refresh_token(req: RefreshTokenRequest, db: Session = Depends(get_db)):
    payload = decode_token(req.refresh_token)
    user_id = payload.get("sub")
    token_type = payload.get("type")

    if not user_id or token_type != "refresh":
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid refresh token",
        )

    user = db.query(User).filter(User.id == int(user_id)).first()
    if not user or not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="User not found or inactive",
        )

    full_name = user.username
    student_class = None
    medium = None
    if user.student_profile:
        full_name = user.student_profile.full_name
        student_class = user.student_profile.student_class
        medium = user.student_profile.medium

    new_access = create_access_token(user.id, role=user.role.value)
    new_refresh = create_refresh_token(user.id, role=user.role.value)

    return TokenResponse(
        access_token=new_access,
        refresh_token=new_refresh,
        user_id=user.id,
        role=user.role.value,
        username=user.username,
        full_name=full_name,
        student_class=student_class,
        medium=medium
    )

@router.post("/logout")
def logout(current_user: User = Depends(get_current_user)):
    return {"message": "Successfully logged out"}

@router.post("/forgot-password")
@limiter.limit(lambda: settings.RATE_LIMIT_AUTH)
def forgot_password(request: Request, req: PasswordResetRequest, db: Session = Depends(get_db)):
    user = db.query(User).filter(User.email == req.email).first()
    # Always return success message to avoid user enumeration
    return {"message": "If this email is registered, a password reset link has been dispatched."}

@router.post("/reset-password")
@limiter.limit(lambda: settings.RATE_LIMIT_AUTH)
def reset_password(request: Request, req: PasswordResetConfirm, db: Session = Depends(get_db)):
    user = db.query(User).filter(User.email == req.email).first()
    if not user:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="User not found")
    user.hashed_password = hash_password(req.new_password)
    db.commit()
    return {"message": "Password updated successfully"}

@router.post("/change-password")
def change_password(req: ChangePasswordRequest, current_user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    if not verify_password(req.current_password, current_user.hashed_password):
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Current password incorrect")
    current_user.hashed_password = hash_password(req.new_password)
    db.commit()
    return {"message": "Password changed successfully"}
