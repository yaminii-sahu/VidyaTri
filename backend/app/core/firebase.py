"""Firebase Admin SDK initialization and ID token verification."""

from __future__ import annotations

import json
import os
import re
import secrets
import threading
from datetime import datetime, timezone
from typing import Any, Dict, Optional

import firebase_admin
from firebase_admin import auth as firebase_auth
from firebase_admin import credentials
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.security import hash_password
from app.models import StudentProfile, User, UserRole

_init_lock = threading.Lock()


class FirebaseNotConfiguredError(RuntimeError):
    """Raised when Firebase Admin SDK credentials are not configured."""


class FirebaseTokenError(ValueError):
    """Raised when a Firebase ID token is invalid, expired, revoked, or mismatched."""


def _get_configured_project_id() -> Optional[str]:
    project_id = (settings.FIREBASE_PROJECT_ID or "").strip()
    return project_id or None


def is_firebase_configured() -> bool:
    """Return True if Firebase Admin credentials or project config are available."""
    if firebase_admin._apps:
        return True
    if (settings.FIREBASE_CREDENTIALS_JSON or "").strip():
        return True
    cred_path = (settings.FIREBASE_CREDENTIALS_PATH or "").strip()
    if cred_path and os.path.isfile(cred_path):
        return True
    if os.environ.get("GOOGLE_APPLICATION_CREDENTIALS"):
        return True
    return False


def get_firebase_app() -> firebase_admin.App:
    """Lazily initialize and return the default Firebase Admin app."""
    if firebase_admin._apps:
        return firebase_admin.get_app()

    with _init_lock:
        if firebase_admin._apps:
            return firebase_admin.get_app()

        options: Dict[str, Any] = {}
        project_id = _get_configured_project_id()
        if project_id:
            options["projectId"] = project_id

        raw_json = (settings.FIREBASE_CREDENTIALS_JSON or "").strip()
        cred_path = (settings.FIREBASE_CREDENTIALS_PATH or "").strip()

        if raw_json:
            try:
                cred_dict = json.loads(raw_json)
            except json.JSONDecodeError as exc:
                raise FirebaseNotConfiguredError(
                    "FIREBASE_CREDENTIALS_JSON is not valid JSON."
                ) from exc
            if not project_id and cred_dict.get("project_id"):
                options["projectId"] = cred_dict["project_id"]
            cred = credentials.Certificate(cred_dict)
            return firebase_admin.initialize_app(cred, options or None)

        if cred_path:
            if not os.path.isfile(cred_path):
                raise FirebaseNotConfiguredError(
                    f"FIREBASE_CREDENTIALS_PATH does not exist: {cred_path}"
                )
            cred = credentials.Certificate(cred_path)
            return firebase_admin.initialize_app(cred, options or None)

        if os.environ.get("GOOGLE_APPLICATION_CREDENTIALS"):
            return firebase_admin.initialize_app(options=options or None)

        raise FirebaseNotConfiguredError(
            "Firebase Admin SDK is not configured. Set FIREBASE_CREDENTIALS_PATH or FIREBASE_CREDENTIALS_JSON."
        )


def verify_firebase_id_token(id_token: str) -> Dict[str, Any]:
    """Verify a Firebase ID token, including signature, expiration, revocation, and project identity."""
    token = (id_token or "").strip()
    if not token:
        raise FirebaseTokenError("Empty Firebase ID token.")

    app = get_firebase_app()
    try:
        decoded: Dict[str, Any] = firebase_auth.verify_id_token(
            token,
            app=app,
            check_revoked=True,
        )
    except firebase_auth.ExpiredIdTokenError as exc:
        raise FirebaseTokenError("Firebase ID token has expired.") from exc
    except firebase_auth.RevokedIdTokenError as exc:
        raise FirebaseTokenError("Firebase ID token has been revoked.") from exc
    except (
        firebase_auth.InvalidIdTokenError,
        firebase_auth.CertificateFetchError,
        firebase_auth.UserDisabledError,
        ValueError,
    ) as exc:
        raise FirebaseTokenError(f"Invalid Firebase ID token: {exc}") from exc

    expected_project = _get_configured_project_id() or getattr(app, "project_id", None)
    if expected_project:
        aud = decoded.get("aud")
        iss = decoded.get("iss", "")
        expected_iss = f"https://securetoken.google.com/{expected_project}"
        if aud != expected_project or iss != expected_iss:
            raise FirebaseTokenError("Firebase ID token project mismatch.")

    if not decoded.get("uid"):
        raise FirebaseTokenError("Firebase ID token is missing uid.")

    return decoded


def find_or_create_user_from_firebase_claims(
    db: Session,
    claims: Dict[str, Any],
    student_class: int = 6,
    medium: str = "English",
) -> User:
    """Find an existing PostgreSQL/SQLite User by email or provision a new Student user."""
    email = (claims.get("email") or "").strip().lower()
    if not email:
        raise FirebaseTokenError("Firebase account is missing an email address.")

    uid = str(claims.get("uid") or "")
    name = (claims.get("name") or email.split("@")[0] or f"student_{uid[:8]}").strip()
    picture = claims.get("picture")
    email_verified = bool(claims.get("email_verified", False))

    user = db.query(User).filter(User.email == email).first()
    if not user:
        base_username = re.sub(r"[^a-zA-Z0-9_]", "_", email.split("@")[0]).lower()[:40]
        if len(base_username) < 3:
            base_username = f"student_{base_username}"
        username = base_username
        while db.query(User).filter(User.username == username).first():
            username = f"{base_username}_{secrets.token_hex(2)}"

        now = datetime.now(timezone.utc)
        user = User(
            username=username,
            email=email,
            hashed_password=hash_password(secrets.token_urlsafe(32)),
            role=UserRole.STUDENT,
            is_active=True,
            is_verified=email_verified,
            created_at=now,
            updated_at=now,
        )
        db.add(user)
        db.commit()
        db.refresh(user)

        student = StudentProfile(
            user_id=user.id,
            full_name=name,
            student_class=student_class,
            medium=medium,
            profile_image_url=picture,
            created_at=now,
            updated_at=now,
        )
        db.add(student)
        db.commit()
        db.refresh(user)
    elif user.student_profile and picture and not user.student_profile.profile_image_url:
        user.student_profile.profile_image_url = picture
        db.commit()
        db.refresh(user)

    return user
