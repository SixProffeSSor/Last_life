"""
Database configuration and connection management
Uses SQLAlchemy with async support
"""
import databases
import sqlalchemy
from sqlalchemy import create_engine

DATABASE_URL = "sqlite:///./medication_management.db"

database = databases.Database(DATABASE_URL)
metadata = sqlalchemy.MetaData()

engine = create_engine(
    DATABASE_URL,
    connect_args={"check_same_thread": False}
)


async def init_db():
    """Initialize database tables"""
    metadata.create_all(engine)
    print("Database initialized successfully")
