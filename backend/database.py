"""Database connection: engine, session factory and the FastAPI session dependency."""
import os
from dotenv import load_dotenv
from sqlalchemy import create_engine
from sqlalchemy.orm import declarative_base, sessionmaker

# The PostgreSQL URL (with the password) lives in backend/.env, which is not committed.
load_dotenv()
DATABASE_URL = os.getenv("DATABASE_URL")
if not DATABASE_URL:
    raise RuntimeError("DATABASE_URL is missing. Copy .env.example to .env and set your password.")

# create_engine manages the physical connection with PostgreSQL
engine = create_engine(DATABASE_URL)

# sessionmaker creates one session per request
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

# Declarative base for the ORM entities
Base = declarative_base()


def get_db():
    """Opens a session for one request and always closes it."""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
