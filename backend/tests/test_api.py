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
