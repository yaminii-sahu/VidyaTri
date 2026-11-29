import pytest
from datetime import datetime, timezone

def test_health_check(client):
    res = client.get("/")
    assert res.status_code == 200
    data = res.json()
    assert data["status"] == "healthy"
    assert data["docs_url"] == "/docs"

def test_auth_registration_and_login(client):
    # 1. Register student
    reg_data = {
        "full_name": "Aarav Sharma",
        "username": "aarav_s",
        "email": "aarav@example.com",
        "phone_number": "9998887770",
        "password": "SecurePassword123!",
        "student_class": 7,
        "medium": "Hindi",
        "role": "student"
    }
    reg_res = client.post("/api/v1/auth/register", json=reg_data)
    assert reg_res.status_code == 201
    tok_data = reg_res.json()
    assert "access_token" in tok_data
    assert tok_data["username"] == "aarav_s"
    assert tok_data["student_class"] == 7
    assert tok_data["medium"] == "Hindi"

    # 2. Duplicate username check
    dup_res = client.post("/api/v1/auth/register", json=reg_data)
    assert dup_res.status_code == 400

    # 3. Login with username
    login_res = client.post("/api/v1/auth/login", json={"identifier": "aarav_s", "password": "SecurePassword123!"})
    assert login_res.status_code == 200
    assert "access_token" in login_res.json()

    # 4. Login with email
    login_email = client.post("/api/v1/auth/login", json={"identifier": "aarav@example.com", "password": "SecurePassword123!"})
    assert login_email.status_code == 200

    # 5. Login with invalid password
    bad_login = client.post("/api/v1/auth/login", json={"identifier": "aarav_s", "password": "wrong"})
    assert bad_login.status_code == 401

    # 6. Refresh token
    refresh_res = client.post("/api/v1/auth/refresh", json={"refresh_token": tok_data["refresh_token"]})
    assert refresh_res.status_code == 200
    assert "access_token" in refresh_res.json()

def test_student_profile_management(client, student_auth_headers):
    # 1. Get profile
    res = client.get("/api/v1/students/me", headers=student_auth_headers)
    assert res.status_code == 200
    data = res.json()
    assert data["student_class"] == 6

    # 2. Update profile
    patch_res = client.patch(
        "/api/v1/students/me",
        headers=student_auth_headers,
        json={"full_name": "Updated Name", "medium": "Hindi", "student_class": 8}
    )
    assert patch_res.status_code == 200
    updated = patch_res.json()
    assert updated["full_name"] == "Updated Name"
    assert updated["medium"] == "Hindi"
    assert updated["student_class"] == 8

    # 3. Stats
    stats_res = client.get("/api/v1/students/me/stats", headers=student_auth_headers)
    assert stats_res.status_code == 200
    assert "xp" in stats_res.json()

def test_lms_flow(client, student_auth_headers):
    # 1. Classes
    classes_res = client.get("/api/v1/lms/classes", headers=student_auth_headers)
    assert classes_res.status_code == 200
    assert len(classes_res.json()) >= 12

    # 2. Subjects
    subj_res = client.get("/api/v1/lms/subjects", headers=student_auth_headers)
    assert subj_res.status_code == 200
    subjects = subj_res.json()
    assert len(subjects) >= 4
    math_subj = next(s for s in subjects if s["slug"] == "math")

    # 3. Chapters
    chap_res = client.get(f"/api/v1/lms/subjects/{math_subj['id']}/chapters", headers=student_auth_headers)
    assert chap_res.status_code == 200
    chapters = chap_res.json()
    assert len(chapters) >= 1
    ch1 = chapters[0]

    # 4. Chapter Detail
    detail_res = client.get(f"/api/v1/lms/chapters/{ch1['id']}", headers=student_auth_headers)
    assert detail_res.status_code == 200
    detail = detail_res.json()
    assert len(detail["sections"]) >= 1

    # 5. Complete Chapter (idempotent XP reward)
    comp_res = client.post(f"/api/v1/lms/chapters/{ch1['id']}/complete", headers=student_auth_headers)
    assert comp_res.status_code == 200
    comp_data = comp_res.json()
    assert comp_data["xp_awarded"] == ch1["xp_reward"]
    assert comp_data["already_completed"] is False

    # 6. Complete Again (must prevent duplicate farming)
    dup_comp = client.post(f"/api/v1/lms/chapters/{ch1['id']}/complete", headers=student_auth_headers)
    assert dup_comp.status_code == 200
    assert dup_comp.json()["already_completed"] is True
    assert dup_comp.json()["xp_awarded"] == 0

    # 7. Search
    search_res = client.get("/api/v1/lms/search?q=place", headers=student_auth_headers)
    assert search_res.status_code == 200
    assert len(search_res.json()) >= 1

def test_quiz_engine_and_server_evaluation(client, student_auth_headers):
    # 1. Get quizzes
    quizzes_res = client.get("/api/v1/quizzes/", headers=student_auth_headers)
    assert quizzes_res.status_code == 200
    quizzes = quizzes_res.json()
    assert len(quizzes) >= 1
    quiz_id = quizzes[0]["id"]

    # 2. Get quiz detail (correct_index is NOT exposed to frontend)
    detail_res = client.get(f"/api/v1/quizzes/{quiz_id}", headers=student_auth_headers)
    assert detail_res.status_code == 200
    quiz_detail = detail_res.json()
    assert "correct_index" not in quiz_detail["questions"][0]

    # 3. Submit Answers
    answers_payload = [
        {"question_id": q["id"], "selected_index": 2}
        for q in quiz_detail["questions"]
    ]
    sub_res = client.post(
        f"/api/v1/quizzes/{quiz_id}/submit",
        headers=student_auth_headers,
        json={"answers": answers_payload, "client_event_id": "test_quiz_event_1"}
    )
    assert sub_res.status_code == 200
    result = sub_res.json()
    assert "score" in result
    assert "accuracy" in result
    assert "xp_earned" in result
    assert "coins_earned" in result

    # 4. History
    hist_res = client.get("/api/v1/quizzes/history", headers=student_auth_headers)
    assert hist_res.status_code == 200
    assert len(hist_res.json()) >= 1

def test_gamification_and_rewards(client, student_auth_headers):
    # 1. Gamification Summary
    sum_res = client.get("/api/v1/gamification/summary", headers=student_auth_headers)
    assert sum_res.status_code == 200
    summary = sum_res.json()
    assert summary["level"] >= 1
    assert "coins" in summary
    assert "streak" in summary
    assert len(summary["unlocked_badges"]) >= 1

    # 2. Leaderboard
    lb_res = client.get("/api/v1/gamification/leaderboard", headers=student_auth_headers)
    assert lb_res.status_code == 200
    assert len(lb_res.json()) >= 1

    # 3. Rewards Shop
    rewards_res = client.get("/api/v1/gamification/rewards", headers=student_auth_headers)
    assert rewards_res.status_code == 200
    rewards = rewards_res.json()
    assert len(rewards) >= 1

def test_offline_batch_synchronization(client, student_auth_headers):
    # Batch sync with multiple event types & idempotency keys
    batch_payload = {
        "events": [
            {
                "client_event_id": "offline_evt_lesson_101",
                "event_type": "lesson_complete",
                "payload": {"chapterId": "math_ch2"},
                "client_timestamp": datetime.now(timezone.utc).isoformat()
            },
            {
                "client_event_id": "offline_evt_quiz_102",
                "event_type": "quiz_attempt",
                "payload": {
                    "quizTitle": "States of Matter Quiz",
                    "subject": "Science",
                    "score": 1,
                    "totalQuestions": 1
                },
                "client_timestamp": datetime.now(timezone.utc).isoformat()
            },
            {
                "client_event_id": "offline_evt_profile_103",
                "event_type": "profile_update",
                "payload": {"name": "Synced Student Name", "studentClass": 8, "medium": "Hindi"},
                "client_timestamp": datetime.now(timezone.utc).isoformat()
            }
        ]
    }
    sync_res = client.post("/api/v1/sync/batch", headers=student_auth_headers, json=batch_payload)
    assert sync_res.status_code == 200
    sync_data = sync_res.json()
    assert sync_data["success"] is True
    assert sync_data["processed_count"] == 3
    assert sync_data["updated_profile"]["full_name"] == "Synced Student Name"

    # Re-sending the same batch must be recognized as duplicate (idempotent)
    dup_res = client.post("/api/v1/sync/batch", headers=student_auth_headers, json=batch_payload)
    assert dup_res.status_code == 200
    assert all(r["status"] == "duplicate" for r in dup_res.json()["results"])

def test_ai_tutor_service(client, student_auth_headers):
    # Test bilingual doubt inquiries
    res_en = client.post(
        "/api/v1/ai-tutor/ask",
        headers=student_auth_headers,
        json={"query": "Explain what is place value with an example", "subject": "Mathematics", "language": "English"}
    )
    assert res_en.status_code == 200
    data_en = res_en.json()
    assert "Place value" in data_en["response_text"] or "place value" in data_en["response_text"]

    res_hi = client.post(
        "/api/v1/ai-tutor/ask",
        headers=student_auth_headers,
        json={"query": "प्रकाश संश्लेषण क्या है?", "subject": "Science", "language": "Hindi"}
    )
    assert res_hi.status_code == 200
    data_hi = res_hi.json()
    assert "प्रकाश संश्लेषण" in data_hi["response_text"]

    # Conversation history
    conv_res = client.get("/api/v1/ai-tutor/conversations", headers=student_auth_headers)
    assert conv_res.status_code == 200
    assert len(conv_res.json()) >= 1

def test_role_based_access(client, student_auth_headers, admin_auth_headers):
    # Student cannot access admin stats
    unauthorized_res = client.get("/api/v1/dashboards/admin/stats", headers=student_auth_headers)
    assert unauthorized_res.status_code == 403

    # Admin can access admin stats
    admin_res = client.get("/api/v1/dashboards/admin/stats", headers=admin_auth_headers)
    assert admin_res.status_code == 200
    data = admin_res.json()
    assert data["total_users"] >= 2
    assert data["classes_count"] >= 12


def test_google_oauth_authentication(client, monkeypatch):
    from app.core.config import settings
    from google.oauth2 import id_token as google_id_token

    # 1. Server unconfigured returns 503
    monkeypatch.setattr(settings, "GOOGLE_CLIENT_IDS", [])
    unconf_res = client.post(
        "/api/v1/auth/google",
        json={"id_token": "dummy_google_id_token_value"},
    )
    assert unconf_res.status_code == 503

    # Configure valid client ID
    test_client_id = "test-web-client-id.apps.googleusercontent.com"
    monkeypatch.setattr(settings, "GOOGLE_CLIENT_IDS", [test_client_id])

    # 2. Invalid / expired token raises ValueError -> 401
    def mock_invalid_verify(token, req):
        raise ValueError("Token expired")

    monkeypatch.setattr(google_id_token, "verify_oauth2_token", mock_invalid_verify)
    invalid_res = client.post(
        "/api/v1/auth/google",
        json={"id_token": "expired_or_invalid_token_12345"},
    )
    assert invalid_res.status_code == 401

    # 3. Wrong audience -> 401
    def mock_wrong_aud(token, req):
        return {
            "iss": "https://accounts.google.com",
            "aud": "wrong-client-id.apps.googleusercontent.com",
            "email": "yamini@example.com",
            "email_verified": True,
            "name": "Yamini Sahu",
        }

    monkeypatch.setattr(google_id_token, "verify_oauth2_token", mock_wrong_aud)
    aud_res = client.post(
        "/api/v1/auth/google",
        json={"id_token": "valid_sig_wrong_aud_12345"},
    )
    assert aud_res.status_code == 401

    # 4. Valid Google ID token -> creates new student & returns VidyaTri JWT
    def mock_valid_verify(token, req):
        return {
            "iss": "https://accounts.google.com",
            "aud": test_client_id,
            "email": "yamini.google@example.com",
            "email_verified": True,
            "name": "Yamini Sahu",
            "picture": "https://example.com/avatar.png",
        }

    monkeypatch.setattr(google_id_token, "verify_oauth2_token", mock_valid_verify)
    ok_res = client.post(
        "/api/v1/auth/google",
        json={"id_token": "valid_google_token_12345", "student_class": 12, "medium": "English"},
    )
    assert ok_res.status_code == 200
    tok = ok_res.json()
    assert "access_token" in tok
    assert tok["full_name"] == "Yamini Sahu"
    assert tok["student_class"] == 12
    user_id_1 = tok["user_id"]

    # 5. Re-authenticating with same Google account retrieves existing user
    ok_res_2 = client.post(
        "/api/v1/auth/google",
        json={"id_token": "valid_google_token_67890"},
    )
    assert ok_res_2.status_code == 200
    assert ok_res_2.json()["user_id"] == user_id_1


def test_rate_limiting_enforcement(client, student_auth_headers, monkeypatch):
    from app.core.config import settings
    from app.core.limiter import limiter

    # Reset limiter storage and set a tight limit for deterministic testing
    limiter.reset()
    monkeypatch.setattr(settings, "RATE_LIMIT_AUTH", "2/minute")
    monkeypatch.setattr(settings, "RATE_LIMIT_AI", "2/minute")

    # Auth endpoint: 2 allowed, 3rd triggers HTTP 429
    for _ in range(2):
        res = client.post("/api/v1/auth/forgot-password", json={"email": "test@example.com"})
        assert res.status_code == 200

    blocked_auth = client.post("/api/v1/auth/forgot-password", json={"email": "test@example.com"})
    assert blocked_auth.status_code == 429
    assert blocked_auth.json()["error"] == "rate_limit_exceeded"

    # AI Tutor endpoint: 2 allowed, 3rd triggers HTTP 429
    limiter.reset()
    for _ in range(2):
        ai_res = client.post(
            "/api/v1/ai-tutor/ask",
            headers=student_auth_headers,
            json={"query": "What is binary?", "subject": "Computer Science", "language": "English"},
        )
        assert ai_res.status_code == 200

    blocked_ai = client.post(
        "/api/v1/ai-tutor/ask",
        headers=student_auth_headers,
        json={"query": "What is binary?", "subject": "Computer Science", "language": "English"},
    )
    assert blocked_ai.status_code == 429
    assert blocked_ai.json()["error"] == "rate_limit_exceeded"


def test_firebase_authentication(client, monkeypatch):
    from firebase_admin import auth as fb_auth
    from app.core import firebase as fb_core
    from app.core.config import settings
    from app.core.limiter import limiter

    limiter.reset()

    # 1. Unconfigured Firebase Admin -> 503
    monkeypatch.setattr(fb_core, "is_firebase_configured", lambda: False)
    monkeypatch.setattr(
        fb_core,
        "get_firebase_app",
        lambda: (_ for _ in ()).throw(fb_core.FirebaseNotConfiguredError("Not configured")),
    )
    unconf_res = client.post(
        "/api/v1/auth/firebase",
        json={"id_token": "dummy_firebase_token_12345"},
    )
    assert unconf_res.status_code == 503

    # Configure mock Firebase app + project ID
    class MockApp:
        project_id = "vidyatri-test-project"

    monkeypatch.setattr(fb_core, "is_firebase_configured", lambda: True)
    monkeypatch.setattr(fb_core, "get_firebase_app", lambda: MockApp())
    monkeypatch.setattr(settings, "FIREBASE_PROJECT_ID", "vidyatri-test-project")

    # 2. Expired Firebase ID token -> 401
    def mock_expired(token, app=None, check_revoked=True):
        raise fb_auth.ExpiredIdTokenError("Token expired", cause=None)

    monkeypatch.setattr(fb_auth, "verify_id_token", mock_expired)
    exp_res = client.post(
        "/api/v1/auth/firebase",
        json={"id_token": "expired_firebase_token_12345"},
    )
    assert exp_res.status_code == 401

    # 3. Revoked Firebase ID token -> 401
    def mock_revoked(token, app=None, check_revoked=True):
        raise fb_auth.RevokedIdTokenError("Token revoked")

    monkeypatch.setattr(fb_auth, "verify_id_token", mock_revoked)
    rev_res = client.post(
        "/api/v1/auth/firebase",
        json={"id_token": "revoked_firebase_token_12345"},
    )
    assert rev_res.status_code == 401

    # 4. Project mismatch -> 401
    def mock_wrong_project(token, app=None, check_revoked=True):
        return {
            "uid": "fb-uid-123",
            "aud": "other-project",
            "iss": "https://securetoken.google.com/other-project",
            "email": "fb.student@example.com",
            "email_verified": True,
            "name": "Firebase Student",
        }

    monkeypatch.setattr(fb_auth, "verify_id_token", mock_wrong_project)
    mismatch_res = client.post(
        "/api/v1/auth/firebase",
        json={"id_token": "wrong_project_token_12345"},
    )
    assert mismatch_res.status_code == 401

    # 5. Valid Firebase ID token -> creates PostgreSQL/SQLite student & returns VidyaTri JWT
    def mock_valid_firebase(token, app=None, check_revoked=True):
        return {
            "uid": "fb-uid-valid-001",
            "aud": "vidyatri-test-project",
            "iss": "https://securetoken.google.com/vidyatri-test-project",
            "email": "yamini.firebase@example.com",
            "email_verified": True,
            "name": "Yamini Firebase",
            "picture": "https://example.com/fb-avatar.png",
        }

    monkeypatch.setattr(fb_auth, "verify_id_token", mock_valid_firebase)
    ok_res = client.post(
        "/api/v1/auth/firebase",
        json={"id_token": "valid_firebase_token_12345", "student_class": 11, "medium": "English"},
    )
    assert ok_res.status_code == 200
    tok = ok_res.json()
    assert "access_token" in tok
    assert tok["full_name"] == "Yamini Firebase"
    assert tok["student_class"] == 11
    user_id_1 = tok["user_id"]

    # 6. Re-authenticating retrieves the same existing user
    ok_res_2 = client.post(
        "/api/v1/auth/firebase",
        json={"id_token": "valid_firebase_token_67890"},
    )
    assert ok_res_2.status_code == 200
    assert ok_res_2.json()["user_id"] == user_id_1

    # 7. Direct Firebase ID token works as Bearer token on protected endpoints
    me_res = client.get(
        "/api/v1/students/me",
        headers={"Authorization": "Bearer valid_firebase_token_direct"},
    )
    assert me_res.status_code == 200
    assert me_res.json()["email"] == "yamini.firebase@example.com"


