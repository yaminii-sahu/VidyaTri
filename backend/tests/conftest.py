import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from app.core.database import Base, get_db
from app.core.security import create_access_token
from app.models import User, StudentProfile, UserRole
from app.services.seed_service import seed_database
from app.main import app

# In-memory SQLite for testing
TEST_DATABASE_URL = "sqlite:///:memory:"

engine = create_engine(
    TEST_DATABASE_URL,
    connect_args={"check_same_thread": False},
    poolclass=StaticPool,
)
TestingSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

@pytest.fixture(scope="session", autouse=True)
def setup_test_db():
    Base.metadata.create_all(bind=engine)
    db = TestingSessionLocal()
    seed_database(db)
    db.close()
    yield
    Base.metadata.drop_all(bind=engine)

@pytest.fixture
def db():
    connection = engine.connect()
    transaction = connection.begin()
    session = TestingSessionLocal(bind=connection)
    yield session
    session.close()
    transaction.rollback()
    connection.close()

@pytest.fixture
def client(db):
    from app.core.limiter import limiter
    limiter.reset()

    def override_get_db():
        try:
            yield db
        finally:
            pass

    app.dependency_overrides[get_db] = override_get_db
    with TestClient(app) as test_client:
        yield test_client
    app.dependency_overrides.clear()

@pytest.fixture
def student_auth_headers(client, db):
    # Register student
    resp = client.post(
        "/api/v1/auth/register",
        json={
            "full_name": "Test Student",
            "username": "teststudent",
            "email": "teststudent@example.com",
            "phone_number": "9876543210",
            "password": "Password123!",
            "student_class": 6,
            "medium": "English",
            "role": "student"
        }
    )
    if resp.status_code == 201:
        token = resp.json()["access_token"]
    else:
        # Already exists, login
        login_res = client.post(
            "/api/v1/auth/login",
            json={"identifier": "teststudent", "password": "Password123!"}
        )
        token = login_res.json()["access_token"]
        
    return {"Authorization": f"Bearer {token}"}

@pytest.fixture
def admin_auth_headers(client, db):
    resp = client.post(
        "/api/v1/auth/register",
        json={
            "full_name": "Admin User",
            "username": "adminuser",
            "email": "admin@example.com",
            "password": "AdminPassword123!",
            "role": "admin"
        }
    )
    if resp.status_code == 201:
        token = resp.json()["access_token"]
    else:
        login_res = client.post(
            "/api/v1/auth/login",
            json={"identifier": "adminuser", "password": "AdminPassword123!"}
        )
        token = login_res.json()["access_token"]
    return {"Authorization": f"Bearer {token}"}
