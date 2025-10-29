"""
Main FastAPI application for Medication Management Server
Handles user administration, permissions, subscriptions, and pharmacy integration
"""
from fastapi import FastAPI, Depends, HTTPException, status, BackgroundTasks
from fastapi.security import OAuth2PasswordBearer, OAuth2PasswordRequestForm
from fastapi.middleware.cors import CORSMiddleware
from datetime import datetime, timedelta
from typing import List, Optional
import asyncio

from database import database, init_db
from models import User, Medication, Order, Subscription
from schemas import (
    UserCreate, UserResponse, Token, MedicationResponse, 
    OrderCreate, OrderResponse, SubscriptionCreate, SubscriptionResponse,
    TreatmentPlanRequest
)
from auth import create_access_token, get_current_user, get_password_hash, verify_password
from pharmacy_api import PharmacyAPIClient
from permissions import check_permission

app = FastAPI(title="Medication Management API", version="1.0.0")

# CORS middleware for iOS app
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # In production, specify iOS app origins
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

oauth2_scheme = OAuth2PasswordBearer(tokenUrl="token")
pharmacy_client = PharmacyAPIClient()

# Initialize database on startup
@app.on_event("startup")
async def startup():
    await init_db()
    await database.connect()
    # Start background task for periodic pharmacy data sync
    asyncio.create_task(periodic_pharmacy_sync())

@app.on_event("shutdown")
async def shutdown():
    await database.disconnect()


# ==================== Authentication Routes ====================

@app.post("/api/auth/register", response_model=UserResponse, status_code=status.HTTP_201_CREATED)
async def register_user(user_data: UserCreate):
    """Register a new user"""
    # Check if user already exists
    query = User.select().where(User.c.email == user_data.email)
    existing_user = await database.fetch_one(query)
    
    if existing_user:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Email already registered"
        )
    
    # Create new user
    hashed_password = get_password_hash(user_data.password)
    query = User.insert().values(
        email=user_data.email,
        full_name=user_data.full_name,
        hashed_password=hashed_password,
        phone=user_data.phone,
        is_active=True,
        created_at=datetime.utcnow()
    )
    user_id = await database.execute(query)
    
    return {
        "id": user_id,
        "email": user_data.email,
        "full_name": user_data.full_name,
        "phone": user_data.phone,
        "is_active": True
    }


@app.post("/api/auth/token", response_model=Token)
async def login(form_data: OAuth2PasswordRequestForm = Depends()):
    """Authenticate user and return access token"""
    query = User.select().where(User.c.email == form_data.username)
    user = await database.fetch_one(query)
    
    if not user or not verify_password(form_data.password, user.hashed_password):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect email or password",
            headers={"WWW-Authenticate": "Bearer"},
        )
    
    if not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="User account is inactive"
        )
    
    access_token = create_access_token(data={"sub": user.email, "user_id": user.id})
    return {"access_token": access_token, "token_type": "bearer"}


@app.get("/api/auth/me", response_model=UserResponse)
async def get_current_user_info(current_user: dict = Depends(get_current_user)):
    """Get current authenticated user information"""
    return current_user


# ==================== User Management Routes ====================

@app.get("/api/users", response_model=List[UserResponse])
async def list_users(
    current_user: dict = Depends(get_current_user),
    skip: int = 0,
    limit: int = 100
):
    """List all users (admin only)"""
    check_permission(current_user, "admin")
    
    query = User.select().offset(skip).limit(limit)
    users = await database.fetch_all(query)
    return users


@app.put("/api/users/{user_id}/permissions")
async def update_user_permissions(
    user_id: int,
    permissions: List[str],
    current_user: dict = Depends(get_current_user)
):
    """Update user permissions (admin only)"""
    check_permission(current_user, "admin")
    
    query = User.update().where(User.c.id == user_id).values(
        permissions=",".join(permissions)
    )
    await database.execute(query)
    
    return {"message": "Permissions updated successfully"}


@app.put("/api/users/{user_id}/status")
async def update_user_status(
    user_id: int,
    is_active: bool,
    current_user: dict = Depends(get_current_user)
):
    """Activate or deactivate user account (admin only)"""
    check_permission(current_user, "admin")
    
    query = User.update().where(User.c.id == user_id).values(is_active=is_active)
    await database.execute(query)
    
    return {"message": "User status updated successfully"}


# ==================== Subscription Routes ====================

@app.post("/api/subscriptions", response_model=SubscriptionResponse, status_code=status.HTTP_201_CREATED)
async def create_subscription(
    subscription_data: SubscriptionCreate,
    current_user: dict = Depends(get_current_user)
):
    """Create a new subscription for the current user"""
    start_date = datetime.utcnow()
    
    # Calculate end date based on plan
    if subscription_data.plan_type == "monthly":
        end_date = start_date + timedelta(days=30)
    elif subscription_data.plan_type == "yearly":
        end_date = start_date + timedelta(days=365)
    else:
        end_date = start_date + timedelta(days=30)
    
    query = Subscription.insert().values(
        user_id=current_user["id"],
        plan_type=subscription_data.plan_type,
        status="active",
        start_date=start_date,
        end_date=end_date,
        amount=subscription_data.amount
    )
    subscription_id = await database.execute(query)
    
    return {
        "id": subscription_id,
        "user_id": current_user["id"],
        "plan_type": subscription_data.plan_type,
        "status": "active",
        "start_date": start_date,
        "end_date": end_date,
        "amount": subscription_data.amount
    }


@app.get("/api/subscriptions/my", response_model=SubscriptionResponse)
async def get_my_subscription(current_user: dict = Depends(get_current_user)):
    """Get current user's active subscription"""
    query = Subscription.select().where(
        (Subscription.c.user_id == current_user["id"]) &
        (Subscription.c.status == "active")
    ).order_by(Subscription.c.start_date.desc())
    
    subscription = await database.fetch_one(query)
    
    if not subscription:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="No active subscription found"
        )
    
    return subscription


@app.put("/api/subscriptions/{subscription_id}/cancel")
async def cancel_subscription(
    subscription_id: int,
    current_user: dict = Depends(get_current_user)
):
    """Cancel a subscription"""
    query = Subscription.update().where(
        (Subscription.c.id == subscription_id) &
        (Subscription.c.user_id == current_user["id"])
    ).values(status="cancelled")
    
    result = await database.execute(query)
    
    if result == 0:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Subscription not found"
        )
    
    return {"message": "Subscription cancelled successfully"}


# ==================== Medication Routes ====================

@app.get("/api/medications/search", response_model=List[MedicationResponse])
async def search_medications(
    query_text: str,
    current_user: dict = Depends(get_current_user)
):
    """Search for medications across all pharmacies"""
    # This will query the cached pharmacy data
    query = Medication.select().where(
        Medication.c.name.ilike(f"%{query_text}%")
    ).limit(50)
    
    medications = await database.fetch_all(query)
    return medications


@app.get("/api/medications/{medication_id}", response_model=MedicationResponse)
async def get_medication_details(
    medication_id: int,
    current_user: dict = Depends(get_current_user)
):
    """Get detailed information about a specific medication"""
    query = Medication.select().where(Medication.c.id == medication_id)
    medication = await database.fetch_one(query)
    
    if not medication:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Medication not found"
        )
    
    return medication


@app.post("/api/medications/recommendations")
async def get_medication_recommendations(
    treatment_request: TreatmentPlanRequest,
    current_user: dict = Depends(get_current_user)
):
    """Get medication recommendations based on medical conditions and symptoms"""
    # This is a simplified recommendation engine
    # In production, this would use ML models or medical knowledge bases
    
    recommendations = []
    
    # Simple keyword matching for demonstration
    condition_keywords = {
        "headache": ["Ibuprofen", "Acetaminophen", "Aspirin"],
        "fever": ["Acetaminophen", "Ibuprofen"],
        "cold": ["Cold Relief", "Decongestant"],
        "allergy": ["Antihistamine", "Loratadine"],
        "pain": ["Ibuprofen", "Acetaminophen"],
        "cough": ["Cough Syrup", "Dextromethorphan"]
    }
    
    for condition in treatment_request.conditions:
        condition_lower = condition.lower()
        for keyword, meds in condition_keywords.items():
            if keyword in condition_lower:
                recommendations.extend(meds)
    
    for symptom in treatment_request.symptoms:
        symptom_lower = symptom.lower()
        for keyword, meds in condition_keywords.items():
            if keyword in symptom_lower:
                recommendations.extend(meds)
    
    # Remove duplicates
    recommendations = list(set(recommendations))
    
    # Query database for these medications
    if recommendations:
        query = Medication.select().where(
            Medication.c.name.in_(recommendations)
        ).limit(20)
        results = await database.fetch_all(query)
        
        return {
            "recommendations": [dict(r) for r in results],
            "treatment_plan": {
                "conditions": treatment_request.conditions,
                "symptoms": treatment_request.symptoms,
                "suggested_schedule": generate_medication_schedule(results)
            }
        }
    
    return {
        "recommendations": [],
        "message": "No specific recommendations found. Please consult with a healthcare provider."
    }


def generate_medication_schedule(medications):
    """Generate a basic medication schedule"""
    schedule = []
    
    for med in medications:
        schedule.append({
            "medication_name": med.name,
            "dosage": "As directed on package",
            "frequency": "As needed",
            "times": ["08:00", "20:00"],
            "duration_days": 7,
            "instructions": "Take with food if stomach upset occurs"
        })
    
    return schedule


# ==================== Order Routes ====================

@app.post("/api/orders", response_model=OrderResponse, status_code=status.HTTP_201_CREATED)
async def create_order(
    order_data: OrderCreate,
    background_tasks: BackgroundTasks,
    current_user: dict = Depends(get_current_user)
):
    """Create a new medication order"""
    # Create order in database
    query = Order.insert().values(
        user_id=current_user["id"],
        medication_id=order_data.medication_id,
        quantity=order_data.quantity,
        pharmacy_id=order_data.pharmacy_id,
        total_amount=order_data.total_amount,
        delivery_address=order_data.delivery_address,
        delivery_method=order_data.delivery_method,
        status="pending",
        payment_status="pending",
        created_at=datetime.utcnow()
    )
    order_id = await database.execute(query)
    
    # Submit order to pharmacy asynchronously
    background_tasks.add_task(
        submit_order_to_pharmacy,
        order_id,
        order_data.pharmacy_id,
        order_data.medication_id,
        order_data.quantity
    )
    
    return {
        "id": order_id,
        "user_id": current_user["id"],
        "medication_id": order_data.medication_id,
        "quantity": order_data.quantity,
        "pharmacy_id": order_data.pharmacy_id,
        "total_amount": order_data.total_amount,
        "status": "pending",
        "payment_status": "pending",
        "delivery_address": order_data.delivery_address,
        "delivery_method": order_data.delivery_method,
        "created_at": datetime.utcnow()
    }


@app.get("/api/orders", response_model=List[OrderResponse])
async def list_user_orders(
    current_user: dict = Depends(get_current_user),
    skip: int = 0,
    limit: int = 50
):
    """List all orders for the current user"""
    query = Order.select().where(
        Order.c.user_id == current_user["id"]
    ).order_by(Order.c.created_at.desc()).offset(skip).limit(limit)
    
    orders = await database.fetch_all(query)
    return orders


@app.get("/api/orders/{order_id}", response_model=OrderResponse)
async def get_order_details(
    order_id: int,
    current_user: dict = Depends(get_current_user)
):
    """Get detailed information about a specific order"""
    query = Order.select().where(
        (Order.c.id == order_id) &
        (Order.c.user_id == current_user["id"])
    )
    order = await database.fetch_one(query)
    
    if not order:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Order not found"
        )
    
    return order


@app.put("/api/orders/{order_id}/payment")
async def update_payment_status(
    order_id: int,
    payment_status: str,
    payment_method: str,
    current_user: dict = Depends(get_current_user)
):
    """Update payment status for an order"""
    query = Order.update().where(
        (Order.c.id == order_id) &
        (Order.c.user_id == current_user["id"])
    ).values(
        payment_status=payment_status,
        payment_method=payment_method
    )
    
    result = await database.execute(query)
    
    if result == 0:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Order not found"
        )
    
    return {"message": "Payment status updated successfully"}


@app.get("/api/orders/{order_id}/tracking")
async def get_order_tracking(
    order_id: int,
    current_user: dict = Depends(get_current_user)
):
    """Get real-time tracking information for an order"""
    query = Order.select().where(
        (Order.c.id == order_id) &
        (Order.c.user_id == current_user["id"])
    )
    order = await database.fetch_one(query)
    
    if not order:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Order not found"
        )
    
    # Query pharmacy API for tracking info
    tracking_info = await pharmacy_client.get_order_tracking(
        order.pharmacy_id,
        order.pharmacy_order_id
    )
    
    return {
        "order_id": order_id,
        "status": order.status,
        "delivery_status": tracking_info.get("delivery_status", "unknown"),
        "estimated_delivery": tracking_info.get("estimated_delivery"),
        "tracking_number": tracking_info.get("tracking_number"),
        "last_updated": datetime.utcnow()
    }


# ==================== Background Tasks ====================

async def submit_order_to_pharmacy(order_id: int, pharmacy_id: str, medication_id: int, quantity: int):
    """Submit order to pharmacy API asynchronously"""
    try:
        # Get medication details
        query = Medication.select().where(Medication.c.id == medication_id)
        medication = await database.fetch_one(query)
        
        # Submit to pharmacy
        pharmacy_response = await pharmacy_client.submit_order(
            pharmacy_id=pharmacy_id,
            medication_name=medication.name,
            quantity=quantity
        )
        
        # Update order with pharmacy order ID
        update_query = Order.update().where(Order.c.id == order_id).values(
            pharmacy_order_id=pharmacy_response.get("order_id"),
            status="confirmed"
        )
        await database.execute(update_query)
        
    except Exception as e:
        # Update order status to failed
        update_query = Order.update().where(Order.c.id == order_id).values(
            status="failed",
            notes=f"Failed to submit to pharmacy: {str(e)}"
        )
        await database.execute(update_query)


async def periodic_pharmacy_sync():
    """Periodically sync medication data from pharmacy APIs"""
    while True:
        try:
            print("Starting pharmacy data sync...")
            
            # Get list of pharmacies
            pharmacies = await pharmacy_client.get_pharmacies()
            
            for pharmacy in pharmacies:
                # Fetch medication data from each pharmacy
                medications = await pharmacy_client.get_medications(pharmacy["id"])
                
                for med_data in medications:
                    # Update or insert medication in database
                    existing_query = Medication.select().where(
                        (Medication.c.name == med_data["name"]) &
                        (Medication.c.pharmacy_id == pharmacy["id"])
                    )
                    existing = await database.fetch_one(existing_query)
                    
                    if existing:
                        # Update existing medication
                        update_query = Medication.update().where(
                            Medication.c.id == existing.id
                        ).values(
                            stock_quantity=med_data["stock_quantity"],
                            price=med_data["price"],
                            delivery_methods=",".join(med_data.get("delivery_methods", [])),
                            last_updated=datetime.utcnow()
                        )
                        await database.execute(update_query)
                    else:
                        # Insert new medication
                        insert_query = Medication.insert().values(
                            name=med_data["name"],
                            description=med_data.get("description", ""),
                            pharmacy_id=pharmacy["id"],
                            pharmacy_name=pharmacy["name"],
                            stock_quantity=med_data["stock_quantity"],
                            price=med_data["price"],
                            delivery_methods=",".join(med_data.get("delivery_methods", [])),
                            last_updated=datetime.utcnow()
                        )
                        await database.execute(insert_query)
            
            print("Pharmacy data sync completed")
            
            # Update order statuses
            await update_order_statuses()
            
        except Exception as e:
            print(f"Error in pharmacy sync: {str(e)}")
        
        # Wait 5 minutes before next sync
        await asyncio.sleep(300)


async def update_order_statuses():
    """Update status of active orders"""
    try:
        # Get all active orders
        query = Order.select().where(
            Order.c.status.in_(["pending", "confirmed", "processing", "shipped"])
        )
        orders = await database.fetch_all(query)
        
        for order in orders:
            if order.pharmacy_order_id:
                # Query pharmacy for order status
                status_info = await pharmacy_client.get_order_status(
                    order.pharmacy_id,
                    order.pharmacy_order_id
                )
                
                # Update order status
                update_query = Order.update().where(Order.c.id == order.id).values(
                    status=status_info.get("status", order.status),
                    delivery_status=status_info.get("delivery_status"),
                    tracking_number=status_info.get("tracking_number")
                )
                await database.execute(update_query)
        
    except Exception as e:
        print(f"Error updating order statuses: {str(e)}")


# ==================== Health Check ====================

@app.get("/")
async def root():
    return {
        "service": "Medication Management API",
        "version": "1.0.0",
        "status": "running"
    }


@app.get("/health")
async def health_check():
    return {"status": "healthy", "timestamp": datetime.utcnow()}


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
