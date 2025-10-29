"""
Database models using SQLAlchemy
"""
from sqlalchemy import Table, Column, Integer, String, Float, DateTime, Boolean, Text, ForeignKey
from database import metadata
from datetime import datetime

# User table
User = Table(
    "users",
    metadata,
    Column("id", Integer, primary_key=True, index=True),
    Column("email", String(255), unique=True, index=True, nullable=False),
    Column("full_name", String(255), nullable=False),
    Column("phone", String(50)),
    Column("hashed_password", String(255), nullable=False),
    Column("is_active", Boolean, default=True),
    Column("permissions", String(500), default="user"),  # Comma-separated permissions
    Column("created_at", DateTime, default=datetime.utcnow),
    Column("medical_conditions", Text),  # JSON string of conditions
    Column("current_medications", Text),  # JSON string of current meds
    Column("symptoms", Text),  # JSON string of symptoms
)

# Subscription table
Subscription = Table(
    "subscriptions",
    metadata,
    Column("id", Integer, primary_key=True, index=True),
    Column("user_id", Integer, ForeignKey("users.id"), nullable=False),
    Column("plan_type", String(50), nullable=False),  # monthly, yearly, etc.
    Column("status", String(50), default="active"),  # active, cancelled, expired
    Column("start_date", DateTime, nullable=False),
    Column("end_date", DateTime, nullable=False),
    Column("amount", Float, nullable=False),
    Column("payment_method", String(100)),
)

# Medication table (cached from pharmacy APIs)
Medication = Table(
    "medications",
    metadata,
    Column("id", Integer, primary_key=True, index=True),
    Column("name", String(255), nullable=False, index=True),
    Column("description", Text),
    Column("pharmacy_id", String(100), nullable=False),
    Column("pharmacy_name", String(255)),
    Column("stock_quantity", Integer, default=0),
    Column("price", Float, nullable=False),
    Column("delivery_methods", String(500)),  # Comma-separated methods
    Column("category", String(100)),
    Column("requires_prescription", Boolean, default=False),
    Column("dosage_form", String(100)),  # tablet, syrup, injection, etc.
    Column("last_updated", DateTime, default=datetime.utcnow),
)

# Order table
Order = Table(
    "orders",
    metadata,
    Column("id", Integer, primary_key=True, index=True),
    Column("user_id", Integer, ForeignKey("users.id"), nullable=False),
    Column("medication_id", Integer, ForeignKey("medications.id"), nullable=False),
    Column("quantity", Integer, nullable=False),
    Column("pharmacy_id", String(100), nullable=False),
    Column("pharmacy_order_id", String(255)),  # ID from pharmacy system
    Column("total_amount", Float, nullable=False),
    Column("status", String(50), default="pending"),  # pending, confirmed, processing, shipped, delivered, cancelled
    Column("payment_status", String(50), default="pending"),  # pending, completed, failed, refunded
    Column("payment_method", String(100)),
    Column("delivery_address", Text, nullable=False),
    Column("delivery_method", String(100)),  # standard, express, pickup
    Column("delivery_status", String(100)),
    Column("tracking_number", String(255)),
    Column("created_at", DateTime, default=datetime.utcnow),
    Column("updated_at", DateTime, default=datetime.utcnow, onupdate=datetime.utcnow),
    Column("notes", Text),
)

# Treatment Plan table
TreatmentPlan = Table(
    "treatment_plans",
    metadata,
    Column("id", Integer, primary_key=True, index=True),
    Column("user_id", Integer, ForeignKey("users.id"), nullable=False),
    Column("name", String(255), nullable=False),
    Column("conditions", Text),  # JSON string
    Column("medications", Text),  # JSON string of medication schedules
    Column("start_date", DateTime, nullable=False),
    Column("end_date", DateTime),
    Column("status", String(50), default="active"),  # active, completed, cancelled
    Column("created_at", DateTime, default=datetime.utcnow),
    Column("notes", Text),
)

# Medication Schedule table
MedicationSchedule = Table(
    "medication_schedules",
    metadata,
    Column("id", Integer, primary_key=True, index=True),
    Column("user_id", Integer, ForeignKey("users.id"), nullable=False),
    Column("treatment_plan_id", Integer, ForeignKey("treatment_plans.id")),
    Column("medication_name", String(255), nullable=False),
    Column("dosage", String(100), nullable=False),
    Column("frequency", String(100)),  # daily, twice daily, as needed, etc.
    Column("times", String(500)),  # JSON string of times
    Column("start_date", DateTime, nullable=False),
    Column("end_date", DateTime),
    Column("instructions", Text),
    Column("is_active", Boolean, default=True),
    Column("created_at", DateTime, default=datetime.utcnow),
)
