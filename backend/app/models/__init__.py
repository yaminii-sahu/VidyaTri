import enum
from datetime import datetime, timezone
from sqlalchemy import (
    Column, Integer, String, Boolean, DateTime, ForeignKey, Text, Float, Enum, Index, UniqueConstraint
)
from sqlalchemy.orm import relationship
from app.core.database import Base

class UserRole(str, enum.Enum):
    STUDENT = "student"
    PARENT = "parent"
    TEACHER = "teacher"
    ADMIN = "admin"

class MediumEnum(str, enum.Enum):
    ENGLISH = "English"
    HINDI = "Hindi"

class User(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True)
    email = Column(String(255), unique=True, index=True, nullable=True)
    phone_number = Column(String(30), unique=True, index=True, nullable=True)
    username = Column(String(100), unique=True, index=True, nullable=False)
    hashed_password = Column(String(255), nullable=False)
    role = Column(Enum(UserRole), default=UserRole.STUDENT, nullable=False)
    is_active = Column(Boolean, default=True, nullable=False)
    is_verified = Column(Boolean, default=False, nullable=False)
    created_at = Column(DateTime, default=lambda: datetime.now(timezone.utc), nullable=False)
    updated_at = Column(DateTime, default=lambda: datetime.now(timezone.utc), onupdate=lambda: datetime.now(timezone.utc), nullable=False)

    # Relationships
    student_profile = relationship("StudentProfile", back_populates="user", uselist=False, cascade="all, delete-orphan")
    parent_links = relationship("ParentStudentLink", foreign_keys="ParentStudentLink.parent_user_id", back_populates="parent_user")
    teacher_links = relationship("TeacherClassLink", back_populates="teacher_user")

class StudentProfile(Base):
    __tablename__ = "student_profiles"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), unique=True, nullable=False)
    full_name = Column(String(150), nullable=False)
    student_class = Column(Integer, default=6, nullable=False)
    medium = Column(String(20), default="English", nullable=False)  # English / Hindi
    profile_image_url = Column(String(500), nullable=True)
    
    # Gamification Attributes
    level = Column(Integer, default=1, nullable=False)
    xp = Column(Integer, default=0, nullable=False)
    coins = Column(Integer, default=0, nullable=False)
    streak = Column(Integer, default=0, nullable=False)
    last_active_date = Column(String(20), nullable=True)
    
    # Stats
    completed_chapters_count = Column(Integer, default=0, nullable=False)
    completed_quizzes_count = Column(Integer, default=0, nullable=False)
    
    created_at = Column(DateTime, default=lambda: datetime.now(timezone.utc), nullable=False)
    updated_at = Column(DateTime, default=lambda: datetime.now(timezone.utc), onupdate=lambda: datetime.now(timezone.utc), nullable=False)

    # Relationships
    user = relationship("User", back_populates="student_profile")
    lesson_progress = relationship("LessonProgress", back_populates="student", cascade="all, delete-orphan")
    quiz_attempts = relationship("QuizAttempt", back_populates="student", cascade="all, delete-orphan")
    xp_transactions = relationship("XPTransaction", back_populates="student", cascade="all, delete-orphan")
    coin_transactions = relationship("CoinTransaction", back_populates="student", cascade="all, delete-orphan")
    badges = relationship("StudentBadge", back_populates="student", cascade="all, delete-orphan")
    mission_claims = relationship("StudentMissionClaim", back_populates="student", cascade="all, delete-orphan")
    reward_purchases = relationship("StudentRewardPurchase", back_populates="student", cascade="all, delete-orphan")
    sync_events = relationship("SyncEvent", back_populates="student", cascade="all, delete-orphan")
    ai_conversations = relationship("AiConversation", back_populates="student", cascade="all, delete-orphan")

# --- LMS MODELS ---

class SchoolClass(Base):
    __tablename__ = "classes"

    id = Column(Integer, primary_key=True, index=True)
    class_number = Column(Integer, unique=True, nullable=False, index=True)
    title_en = Column(String(100), nullable=False)
    title_hi = Column(String(100), nullable=False)

    subjects = relationship("Subject", back_populates="school_class", cascade="all, delete-orphan")

class Subject(Base):
    __tablename__ = "subjects"

    id = Column(Integer, primary_key=True, index=True)
    slug = Column(String(50), nullable=False, index=True)
    name_en = Column(String(100), nullable=False)
    name_hi = Column(String(100), nullable=False)
    description_en = Column(Text, nullable=True)
    description_hi = Column(Text, nullable=True)
    icon = Column(String(50), default="menu_book", nullable=False)
    color_hex = Column(String(20), default="#6C63FF", nullable=False)
    class_id = Column(Integer, ForeignKey("classes.id", ondelete="CASCADE"), nullable=True)

    school_class = relationship("SchoolClass", back_populates="subjects")
    chapters = relationship("Chapter", back_populates="subject", cascade="all, delete-orphan")

class Chapter(Base):
    __tablename__ = "chapters"

    id = Column(Integer, primary_key=True, index=True)
    slug = Column(String(80), unique=True, index=True, nullable=False)
    subject_id = Column(Integer, ForeignKey("subjects.id", ondelete="CASCADE"), nullable=False)
    chapter_number = Column(Integer, nullable=False)
    title_en = Column(String(200), nullable=False)
    title_hi = Column(String(200), nullable=False)
    summary_en = Column(Text, nullable=True)
    summary_hi = Column(Text, nullable=True)
    estimated_minutes = Column(Integer, default=8, nullable=False)
    xp_reward = Column(Integer, default=25, nullable=False)
    coins_reward = Column(Integer, default=10, nullable=False)
    order_index = Column(Integer, default=1, nullable=False)

    subject = relationship("Subject", back_populates="chapters")
    lessons = relationship("Lesson", back_populates="chapter", cascade="all, delete-orphan", order_by="Lesson.section_number")
    key_takeaways = relationship("KeyTakeaway", back_populates="chapter", cascade="all, delete-orphan")
    quizzes = relationship("Quiz", back_populates="chapter", cascade="all, delete-orphan")
    questions = relationship("Question", back_populates="chapter", cascade="all, delete-orphan")

class Lesson(Base):
    __tablename__ = "lessons"

    id = Column(Integer, primary_key=True, index=True)
    chapter_id = Column(Integer, ForeignKey("chapters.id", ondelete="CASCADE"), nullable=False)
    section_number = Column(Integer, nullable=False)
    heading_en = Column(String(200), nullable=False)
    heading_hi = Column(String(200), nullable=False)
    body_en = Column(Text, nullable=False)
    body_hi = Column(Text, nullable=False)
    example_en = Column(Text, nullable=True)
    example_hi = Column(Text, nullable=True)

    chapter = relationship("Chapter", back_populates="lessons")

class KeyTakeaway(Base):
    __tablename__ = "key_takeaways"

    id = Column(Integer, primary_key=True, index=True)
    chapter_id = Column(Integer, ForeignKey("chapters.id", ondelete="CASCADE"), nullable=False)
    text_en = Column(Text, nullable=False)
    text_hi = Column(Text, nullable=False)

    chapter = relationship("Chapter", back_populates="key_takeaways")

class LessonProgress(Base):
    __tablename__ = "lesson_progress"

    id = Column(Integer, primary_key=True, index=True)
    student_id = Column(Integer, ForeignKey("student_profiles.id", ondelete="CASCADE"), nullable=False)
    chapter_id = Column(Integer, ForeignKey("chapters.id", ondelete="CASCADE"), nullable=False)
    chapter_slug = Column(String(80), nullable=False, index=True)
    completed = Column(Boolean, default=False, nullable=False)
    completed_at = Column(DateTime, nullable=True)
    is_bookmarked = Column(Boolean, default=False, nullable=False)
    last_accessed_at = Column(DateTime, default=lambda: datetime.now(timezone.utc), onupdate=lambda: datetime.now(timezone.utc))

    __table_args__ = (
        UniqueConstraint("student_id", "chapter_id", name="uq_student_chapter_progress"),
    )

    student = relationship("StudentProfile", back_populates="lesson_progress")
    chapter = relationship("Chapter")

# --- QUIZ & ASSESSMENT MODELS ---

class Quiz(Base):
    __tablename__ = "quizzes"

    id = Column(Integer, primary_key=True, index=True)
    slug = Column(String(100), unique=True, index=True, nullable=False)
    chapter_id = Column(Integer, ForeignKey("chapters.id", ondelete="SET NULL"), nullable=True)
    title_en = Column(String(200), nullable=False)
    title_hi = Column(String(200), nullable=False)
    subject_name = Column(String(100), default="General", nullable=False)
    category = Column(String(50), default="chapter_quiz", nullable=False)  # chapter_quiz, quick_quiz, daily_challenge, boss_battle
    total_questions = Column(Integer, default=0, nullable=False)
    min_class = Column(Integer, default=1, nullable=False)
    max_class = Column(Integer, default=12, nullable=False)
    time_limit_seconds = Column(Integer, default=300, nullable=False)
    base_xp_per_question = Column(Integer, default=10, nullable=False)
    bonus_xp = Column(Integer, default=15, nullable=False)
    base_coins_per_question = Column(Integer, default=3, nullable=False)
    bonus_coins = Column(Integer, default=5, nullable=False)

    chapter = relationship("Chapter", back_populates="quizzes")
    questions = relationship("Question", back_populates="quiz", cascade="all, delete-orphan")
    attempts = relationship("QuizAttempt", back_populates="quiz")

class Question(Base):
    __tablename__ = "questions"

    id = Column(Integer, primary_key=True, index=True)
    quiz_id = Column(Integer, ForeignKey("quizzes.id", ondelete="CASCADE"), nullable=True)
    chapter_id = Column(Integer, ForeignKey("chapters.id", ondelete="SET NULL"), nullable=True)
    question_en = Column(Text, nullable=False)
    question_hi = Column(Text, nullable=False)
    options_en = Column(Text, nullable=False)  # JSON-encoded array of options
    options_hi = Column(Text, nullable=False)  # JSON-encoded array of options
    correct_index = Column(Integer, nullable=False)
    explanation_en = Column(Text, nullable=True)
    explanation_hi = Column(Text, nullable=True)

    quiz = relationship("Quiz", back_populates="questions")
    chapter = relationship("Chapter", back_populates="questions")

class QuizAttempt(Base):
    __tablename__ = "quiz_attempts"

    id = Column(Integer, primary_key=True, index=True)
    student_id = Column(Integer, ForeignKey("student_profiles.id", ondelete="CASCADE"), nullable=False)
    quiz_id = Column(Integer, ForeignKey("quizzes.id", ondelete="SET NULL"), nullable=True)
    quiz_title = Column(String(200), nullable=False)
    subject = Column(String(100), default="General", nullable=False)
    score = Column(Integer, nullable=False)
    total_questions = Column(Integer, nullable=False)
    xp_earned = Column(Integer, default=0, nullable=False)
    coins_earned = Column(Integer, default=0, nullable=False)
    accuracy = Column(Float, default=0.0, nullable=False)
    completed_at = Column(DateTime, default=lambda: datetime.now(timezone.utc), nullable=False)
    client_event_id = Column(String(100), unique=True, nullable=True, index=True)

    student = relationship("StudentProfile", back_populates="quiz_attempts")
    quiz = relationship("Quiz", back_populates="attempts")
    answers = relationship("QuizAnswerRecord", back_populates="attempt", cascade="all, delete-orphan")

class QuizAnswerRecord(Base):
    __tablename__ = "quiz_answer_records"

    id = Column(Integer, primary_key=True, index=True)
    attempt_id = Column(Integer, ForeignKey("quiz_attempts.id", ondelete="CASCADE"), nullable=False)
    question_id = Column(Integer, ForeignKey("questions.id", ondelete="CASCADE"), nullable=False)
    selected_index = Column(Integer, nullable=False)
    is_correct = Column(Boolean, nullable=False)

    attempt = relationship("QuizAttempt", back_populates="answers")
    question = relationship("Question")

# --- GAMIFICATION MODELS ---

class XPTransaction(Base):
    __tablename__ = "xp_transactions"

    id = Column(Integer, primary_key=True, index=True)
    student_id = Column(Integer, ForeignKey("student_profiles.id", ondelete="CASCADE"), nullable=False)
    amount = Column(Integer, nullable=False)
    reason = Column(String(150), nullable=False)
    idempotency_key = Column(String(100), unique=True, nullable=True, index=True)
    created_at = Column(DateTime, default=lambda: datetime.now(timezone.utc), nullable=False)

    student = relationship("StudentProfile", back_populates="xp_transactions")

class CoinTransaction(Base):
    __tablename__ = "coin_transactions"

    id = Column(Integer, primary_key=True, index=True)
    student_id = Column(Integer, ForeignKey("student_profiles.id", ondelete="CASCADE"), nullable=False)
    amount = Column(Integer, nullable=False)  # positive for earn, negative for spend
    reason = Column(String(150), nullable=False)
    idempotency_key = Column(String(100), unique=True, nullable=True, index=True)
    created_at = Column(DateTime, default=lambda: datetime.now(timezone.utc), nullable=False)

    student = relationship("StudentProfile", back_populates="coin_transactions")

class Badge(Base):
    __tablename__ = "badges"

    id = Column(Integer, primary_key=True, index=True)
    slug = Column(String(60), unique=True, index=True, nullable=False)
    title_en = Column(String(100), nullable=False)
    title_hi = Column(String(100), nullable=False)
    description_en = Column(Text, nullable=False)
    description_hi = Column(Text, nullable=False)
    icon = Column(String(50), default="emoji_events", nullable=False)
    color_hex = Column(String(20), default="#FFC857", nullable=False)
    requirement_type = Column(String(50), nullable=False)  # chapters, quizzes, streak, xp
    requirement_value = Column(Integer, default=1, nullable=False)

class StudentBadge(Base):
    __tablename__ = "student_badges"

    id = Column(Integer, primary_key=True, index=True)
    student_id = Column(Integer, ForeignKey("student_profiles.id", ondelete="CASCADE"), nullable=False)
    badge_id = Column(Integer, ForeignKey("badges.id", ondelete="CASCADE"), nullable=False)
    unlocked_at = Column(DateTime, default=lambda: datetime.now(timezone.utc), nullable=False)

    __table_args__ = (
        UniqueConstraint("student_id", "badge_id", name="uq_student_badge"),
    )

    student = relationship("StudentProfile", back_populates="badges")
    badge = relationship("Badge")

class DailyMission(Base):
    __tablename__ = "daily_missions"

    id = Column(Integer, primary_key=True, index=True)
    slug = Column(String(60), unique=True, index=True, nullable=False)
    title_en = Column(String(150), nullable=False)
    title_hi = Column(String(150), nullable=False)
    description_en = Column(Text, nullable=False)
    description_hi = Column(Text, nullable=False)
    target_count = Column(Integer, default=1, nullable=False)
    xp_reward = Column(Integer, default=15, nullable=False)
    coins_reward = Column(Integer, default=5, nullable=False)
    icon = Column(String(50), default="task_alt", nullable=False)

class StudentMissionClaim(Base):
    __tablename__ = "student_mission_claims"

    id = Column(Integer, primary_key=True, index=True)
    student_id = Column(Integer, ForeignKey("student_profiles.id", ondelete="CASCADE"), nullable=False)
    mission_id = Column(Integer, ForeignKey("daily_missions.id", ondelete="CASCADE"), nullable=False)
    claim_date = Column(String(20), nullable=False, index=True)  # YYYY-MM-DD
    claimed_at = Column(DateTime, default=lambda: datetime.now(timezone.utc), nullable=False)

    __table_args__ = (
        UniqueConstraint("student_id", "mission_id", "claim_date", name="uq_student_mission_date"),
    )

    student = relationship("StudentProfile", back_populates="mission_claims")
    mission = relationship("DailyMission")

class RewardItem(Base):
    __tablename__ = "reward_items"

    id = Column(Integer, primary_key=True, index=True)
    slug = Column(String(60), unique=True, index=True, nullable=False)
    title_en = Column(String(150), nullable=False)
    title_hi = Column(String(150), nullable=False)
    description_en = Column(Text, nullable=False)
    description_hi = Column(Text, nullable=False)
    cost_coins = Column(Integer, nullable=False)
    icon = Column(String(50), default="workspace_premium", nullable=False)
    color_hex = Column(String(20), default="#FFC857", nullable=False)

class StudentRewardPurchase(Base):
    __tablename__ = "student_reward_purchases"

    id = Column(Integer, primary_key=True, index=True)
    student_id = Column(Integer, ForeignKey("student_profiles.id", ondelete="CASCADE"), nullable=False)
    reward_id = Column(Integer, ForeignKey("reward_items.id", ondelete="CASCADE"), nullable=False)
    purchased_at = Column(DateTime, default=lambda: datetime.now(timezone.utc), nullable=False)

    __table_args__ = (
        UniqueConstraint("student_id", "reward_id", name="uq_student_reward"),
    )

    student = relationship("StudentProfile", back_populates="reward_purchases")
    reward = relationship("RewardItem")

# --- OFFLINE SYNC MODELS ---

class SyncEvent(Base):
    __tablename__ = "sync_events"

    id = Column(Integer, primary_key=True, index=True)
    student_id = Column(Integer, ForeignKey("student_profiles.id", ondelete="CASCADE"), nullable=False)
    client_event_id = Column(String(100), unique=True, index=True, nullable=False)
    event_type = Column(String(60), nullable=False)  # lesson_complete, quiz_attempt, mission_claim, reward_purchase, profile_update
    payload_json = Column(Text, nullable=False)
    status = Column(String(30), default="applied", nullable=False)
    client_timestamp = Column(DateTime, nullable=True)
    server_timestamp = Column(DateTime, default=lambda: datetime.now(timezone.utc), nullable=False)

    student = relationship("StudentProfile", back_populates="sync_events")

# --- AI TUTOR MODELS ---

class AiConversation(Base):
    __tablename__ = "ai_conversations"

    id = Column(Integer, primary_key=True, index=True)
    student_id = Column(Integer, ForeignKey("student_profiles.id", ondelete="CASCADE"), nullable=False)
    subject = Column(String(100), default="General", nullable=False)
    created_at = Column(DateTime, default=lambda: datetime.now(timezone.utc), nullable=False)

    student = relationship("StudentProfile", back_populates="ai_conversations")
    messages = relationship("AiMessage", back_populates="conversation", cascade="all, delete-orphan", order_by="AiMessage.created_at")

class AiMessage(Base):
    __tablename__ = "ai_messages"

    id = Column(Integer, primary_key=True, index=True)
    conversation_id = Column(Integer, ForeignKey("ai_conversations.id", ondelete="CASCADE"), nullable=False)
    is_user = Column(Boolean, nullable=False)
    text = Column(Text, nullable=False)
    language = Column(String(20), default="English", nullable=False)
    created_at = Column(DateTime, default=lambda: datetime.now(timezone.utc), nullable=False)

    conversation = relationship("AiConversation", back_populates="messages")

# --- DASHBOARDS / RBAC RELATIONS ---

class ParentStudentLink(Base):
    __tablename__ = "parent_student_links"

    id = Column(Integer, primary_key=True, index=True)
    parent_user_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    student_id = Column(Integer, ForeignKey("student_profiles.id", ondelete="CASCADE"), nullable=False)
    verified = Column(Boolean, default=True, nullable=False)
    created_at = Column(DateTime, default=lambda: datetime.now(timezone.utc), nullable=False)

    parent_user = relationship("User", foreign_keys=[parent_user_id], back_populates="parent_links")
    student = relationship("StudentProfile")

class TeacherClassLink(Base):
    __tablename__ = "teacher_class_links"

    id = Column(Integer, primary_key=True, index=True)
    teacher_user_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    class_number = Column(Integer, nullable=False)
    subject_id = Column(Integer, ForeignKey("subjects.id", ondelete="CASCADE"), nullable=True)
    created_at = Column(DateTime, default=lambda: datetime.now(timezone.utc), nullable=False)

    teacher_user = relationship("User", back_populates="teacher_links")
    subject = relationship("Subject")
