from typing import List, Optional, Any, Dict
from datetime import datetime
from pydantic import BaseModel, EmailStr, Field

# --- AUTH SCHEMAS ---

class RegisterRequest(BaseModel):
    full_name: str = Field(..., min_length=2, max_length=150)
    username: str = Field(..., min_length=3, max_length=100)
    email: Optional[EmailStr] = None
    phone_number: Optional[str] = None
    password: str = Field(..., min_length=6, max_length=128)
    student_class: int = Field(default=6, ge=1, le=12)
    medium: str = Field(default="English")  # "English" or "Hindi"
    role: str = Field(default="student")  # "student", "parent", "teacher", "admin"

class LoginRequest(BaseModel):
    identifier: str = Field(..., description="Email, phone number, or username")
    password: str = Field(..., min_length=1)

class TokenResponse(BaseModel):
    access_token: str
    refresh_token: str
    token_type: str = "bearer"
    user_id: int
    role: str
    username: str
    full_name: str
    student_class: Optional[int] = None
    medium: Optional[str] = None

class RefreshTokenRequest(BaseModel):
    refresh_token: str

class GoogleAuthRequest(BaseModel):
    id_token: str = Field(..., min_length=10, description="Google OAuth2 ID Token")
    student_class: int = Field(default=6, ge=1, le=12)
    medium: str = Field(default="English")

class FirebaseAuthRequest(BaseModel):
    id_token: str = Field(..., min_length=10, description="Firebase Auth ID Token")
    student_class: int = Field(default=6, ge=1, le=12)
    medium: str = Field(default="English")

class PasswordResetRequest(BaseModel):
    email: EmailStr

class PasswordResetConfirm(BaseModel):
    email: EmailStr
    new_password: str = Field(..., min_length=6)

class ChangePasswordRequest(BaseModel):
    current_password: str
    new_password: str = Field(..., min_length=6)

# --- STUDENT SCHEMAS ---

class StudentProfileResponse(BaseModel):
    id: int
    user_id: int
    full_name: str
    username: str
    email: Optional[str] = None
    phone_number: Optional[str] = None
    student_class: int
    medium: str
    profile_image_url: Optional[str] = None
    level: int
    xp: int
    coins: int
    streak: int
    completed_chapters_count: int
    completed_quizzes_count: int
    last_active_date: Optional[str] = None
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True

class StudentProfileUpdate(BaseModel):
    full_name: Optional[str] = None
    phone_number: Optional[str] = None
    student_class: Optional[int] = Field(default=None, ge=1, le=12)
    medium: Optional[str] = None
    profile_image_url: Optional[str] = None

class StudentStatsResponse(BaseModel):
    student_id: int
    full_name: str
    student_class: int
    medium: str
    level: int
    xp: int
    coins: int
    streak: int
    completed_chapters: int
    completed_quizzes: int
    average_accuracy: float
    total_quiz_attempts: int

# --- LMS SCHEMAS ---

class SchoolClassResponse(BaseModel):
    id: int
    class_number: int
    title_en: str
    title_hi: str

    class Config:
        from_attributes = True

class SubjectResponse(BaseModel):
    id: int
    slug: str
    name_en: str
    name_hi: str
    description_en: Optional[str] = None
    description_hi: Optional[str] = None
    icon: str
    color_hex: str
    progress: float = 0.0
    total_chapters: int = 0
    completed_chapters: int = 0

    class Config:
        from_attributes = True

class LessonSectionResponse(BaseModel):
    id: int
    section_number: int
    heading_en: str
    heading_hi: str
    body_en: str
    body_hi: str
    example_en: Optional[str] = None
    example_hi: Optional[str] = None

    class Config:
        from_attributes = True

class KeyTakeawayResponse(BaseModel):
    id: int
    text_en: str
    text_hi: str

    class Config:
        from_attributes = True

class ChapterSummaryResponse(BaseModel):
    id: int
    slug: str
    chapter_number: int
    title_en: str
    title_hi: str
    summary_en: Optional[str] = None
    summary_hi: Optional[str] = None
    estimated_minutes: int
    xp_reward: int
    coins_reward: int
    is_completed: bool = False
    is_bookmarked: bool = False

    class Config:
        from_attributes = True

class ChapterDetailResponse(BaseModel):
    id: int
    slug: str
    chapter_number: int
    subject_id: int
    subject_slug: str
    subject_name_en: str
    subject_name_hi: str
    title_en: str
    title_hi: str
    summary_en: Optional[str] = None
    summary_hi: Optional[str] = None
    estimated_minutes: int
    xp_reward: int
    coins_reward: int
    is_completed: bool = False
    is_bookmarked: bool = False
    sections: List[LessonSectionResponse] = []
    key_takeaways: List[KeyTakeawayResponse] = []

    class Config:
        from_attributes = True

class LessonCompleteRequest(BaseModel):
    client_event_id: Optional[str] = None

class BookmarkRequest(BaseModel):
    is_bookmarked: bool

# --- QUIZ SCHEMAS ---

class QuestionResponse(BaseModel):
    id: int
    question_en: str
    question_hi: str
    options_en: List[str]
    options_hi: List[str]
    explanation_en: Optional[str] = None
    explanation_hi: Optional[str] = None

class QuestionWithAnswerResponse(QuestionResponse):
    correct_index: int

class QuizSummaryResponse(BaseModel):
    id: int
    slug: str
    title_en: str
    title_hi: str
    subject_name: str
    category: str
    total_questions: int
    time_limit_seconds: int
    potential_xp: int
    potential_coins: int

    class Config:
        from_attributes = True

class QuizDetailResponse(QuizSummaryResponse):
    questions: List[QuestionResponse] = []

class AnswerSubmission(BaseModel):
    question_id: int
    selected_index: int

class QuizSubmissionRequest(BaseModel):
    answers: List[AnswerSubmission]
    client_event_id: Optional[str] = None

class AnswerEvaluationResult(BaseModel):
    question_id: int
    selected_index: int
    correct_index: int
    is_correct: bool
    explanation_en: Optional[str] = None
    explanation_hi: Optional[str] = None

class QuizResultResponse(BaseModel):
    attempt_id: int
    quiz_id: Optional[int] = None
    quiz_title: str
    subject: str
    score: int
    total_questions: int
    accuracy: float
    xp_earned: int
    coins_earned: int
    new_total_xp: int
    new_total_coins: int
    new_level: int
    evaluations: List[AnswerEvaluationResult] = []

class QuizAttemptHistoryResponse(BaseModel):
    id: int
    quiz_title: str
    subject: str
    score: int
    total_questions: int
    accuracy: float
    xp_earned: int
    coins_earned: int
    completed_at: datetime

    class Config:
        from_attributes = True

# --- GAMIFICATION SCHEMAS ---

class BadgeResponse(BaseModel):
    id: int
    slug: str
    title_en: str
    title_hi: str
    description_en: str
    description_hi: str
    icon: str
    color_hex: str
    is_unlocked: bool = False
    unlocked_at: Optional[datetime] = None

    class Config:
        from_attributes = True

class DailyMissionResponse(BaseModel):
    id: int
    slug: str
    title_en: str
    title_hi: str
    description_en: str
    description_hi: str
    target_count: int
    xp_reward: int
    coins_reward: int
    icon: str
    is_completed: bool = False
    is_claimed: bool = False

    class Config:
        from_attributes = True

class RewardItemResponse(BaseModel):
    id: int
    slug: str
    title_en: str
    title_hi: str
    description_en: str
    description_hi: str
    cost_coins: int
    icon: str
    color_hex: str
    is_purchased: bool = False

    class Config:
        from_attributes = True

class LeaderboardUserResponse(BaseModel):
    rank: int
    student_id: int
    full_name: str
    student_class: int
    level: int
    xp: int
    is_current_user: bool = False

class GamificationSummaryResponse(BaseModel):
    level: int
    xp: int
    next_level_xp: int
    coins: int
    streak: int
    badges_count: int
    total_badges: int
    unlocked_badges: List[BadgeResponse] = []
    daily_missions: List[DailyMissionResponse] = []
    leaderboard_top: List[LeaderboardUserResponse] = []

class TransactionResponse(BaseModel):
    id: int
    type: str  # "xp" or "coin"
    amount: int
    reason: str
    created_at: datetime

# --- OFFLINE SYNC SCHEMAS ---

class SyncItem(BaseModel):
    client_event_id: str
    event_type: str  # "lesson_complete", "quiz_attempt", "mission_claim", "reward_purchase", "profile_update"
    payload: Dict[str, Any]
    client_timestamp: Optional[datetime] = None

class SyncBatchRequest(BaseModel):
    events: List[SyncItem]
    last_sync_timestamp: Optional[datetime] = None

class SyncEventResult(BaseModel):
    client_event_id: str
    status: str  # "applied", "duplicate", "ignored", "error"
    message: Optional[str] = None

class SyncBatchResponse(BaseModel):
    success: bool
    processed_count: int
    results: List[SyncEventResult]
    server_timestamp: datetime
    updated_profile: StudentProfileResponse

# --- AI TUTOR SCHEMAS ---

class AiQueryRequest(BaseModel):
    query: str = Field(..., min_length=2, max_length=1000)
    subject: Optional[str] = "General"
    language: Optional[str] = "English"  # "English" or "Hindi"
    conversation_id: Optional[int] = None

class AiQueryResponse(BaseModel):
    conversation_id: int
    response_text: str
    subject: str
    language: str
    suggested_quiz_category: Optional[str] = None
    created_at: datetime

class AiMessageResponse(BaseModel):
    id: int
    is_user: bool
    text: str
    language: str
    created_at: datetime

    class Config:
        from_attributes = True

# --- DASHBOARD SCHEMAS ---

class ParentDashboardResponse(BaseModel):
    parent_id: int
    students: List[StudentStatsResponse]

class TeacherDashboardResponse(BaseModel):
    teacher_id: int
    classes: List[int]
    total_students: int
    students: List[StudentStatsResponse]

class AdminPlatformStatsResponse(BaseModel):
    total_users: int
    total_students: int
    total_parents: int
    total_teachers: int
    total_quiz_attempts: int
    total_lessons_completed: int
    classes_count: int
    subjects_count: int
    chapters_count: int
