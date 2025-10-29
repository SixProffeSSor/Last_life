"""
Pydantic schemas for request/response validation
"""
from pydantic import BaseModel, EmailStr, Field
from typing import Optional, List
from datetime import datetime


# ==================== User Schemas ====================

class UserCreate(BaseModel):
    email: EmailStr
    password: str = Field(..., min_length=8)
    full_name: str
    phone: Optional[str] = None


class UserResponse(BaseModel):
    id: int
    email: str
    full_name: str
    phone: Optional[str] = None
    is_active: bool
    permissions: Optional[str] = "user"
    created_at: Optional[datetime] = None


class UserUpdate(BaseModel):
    full_name: Optional[str] = None
    phone: Optional[str] = None
    medical_conditions: Optional[List[str]] = None
    current_medications: Optional[List[str]] = None
    symptoms: Optional[List[str]] = None


class Token(BaseModel):
    access_token: str
    token_type: str


class TokenData(BaseModel):
    email: Optional[str] = None
    user_id: Optional[int] = None


# ==================== Subscription Schemas ====================

class SubscriptionCreate(BaseModel):
    plan_type: str = Field(..., description="monthly or yearly")
    amount: float


class SubscriptionResponse(BaseModel):
    id: int
    user_id: int
    plan_type: str
    status: str
    start_date: datetime
    end_date: datetime
    amount: float


# ==================== Medication Schemas ====================

class MedicationResponse(BaseModel):
    id: int
    name: str
    description: Optional[str] = None
    pharmacy_id: str
    pharmacy_name: Optional[str] = None
    stock_quantity: int
    price: float
    delivery_methods: Optional[str] = None
    category: Optional[str] = None
    requires_prescription: Optional[bool] = False
    dosage_form: Optional[str] = None
    last_updated: Optional[datetime] = None


class TreatmentPlanRequest(BaseModel):
    conditions: List[str]
    symptoms: List[str]
    current_medications: Optional[List[str]] = []


class MedicationScheduleCreate(BaseModel):
    medication_name: str
    dosage: str
    frequency: str
    times: List[str]
    start_date: datetime
    end_date: Optional[datetime] = None
    instructions: Optional[str] = None


class MedicationScheduleResponse(BaseModel):
    id: int
    user_id: int
    medication_name: str
    dosage: str
    frequency: str
    times: str
    start_date: datetime
    end_date: Optional[datetime] = None
    instructions: Optional[str] = None
    is_active: bool
    created_at: datetime


# ==================== Order Schemas ====================

class OrderCreate(BaseModel):
    medication_id: int
    quantity: int = Field(..., gt=0)
    pharmacy_id: str
    total_amount: float
    delivery_address: str
    delivery_method: str = Field(default="standard")


class OrderResponse(BaseModel):
    id: int
    user_id: int
    medication_id: int
    quantity: int
    pharmacy_id: str
    pharmacy_order_id: Optional[str] = None
    total_amount: float
    status: str
    payment_status: str
    payment_method: Optional[str] = None
    delivery_address: str
    delivery_method: str
    delivery_status: Optional[str] = None
    tracking_number: Optional[str] = None
    created_at: datetime
    updated_at: Optional[datetime] = None
    notes: Optional[str] = None


class OrderStatusUpdate(BaseModel):
    status: str
    delivery_status: Optional[str] = None
    tracking_number: Optional[str] = None


# ==================== Treatment Plan Schemas ====================

class TreatmentPlanCreate(BaseModel):
    name: str
    conditions: List[str]
    medications: List[dict]
    start_date: datetime
    end_date: Optional[datetime] = None
    notes: Optional[str] = None


class TreatmentPlanResponse(BaseModel):
    id: int
    user_id: int
    name: str
    conditions: str
    medications: str
    start_date: datetime
    end_date: Optional[datetime] = None
    status: str
    created_at: datetime
    notes: Optional[str] = None
