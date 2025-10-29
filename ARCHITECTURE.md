# System Architecture

## Overview

The Medication Management System is a full-stack application consisting of an iOS mobile app and a Python-based server that communicate asynchronously. The system integrates with pharmacy APIs to provide real-time medication information, ordering, and tracking capabilities.

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                         iOS Application                          │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐          │
│  │   SwiftUI    │  │   Services   │  │    Models    │          │
│  │    Views     │◄─┤   Managers   │◄─┤     Data     │          │
│  └──────────────┘  └──────────────┘  └──────────────┘          │
│         │                  │                                     │
│         │                  │ Async HTTP/REST                     │
└─────────┼──────────────────┼─────────────────────────────────────┘
          │                  │
          ▼                  ▼
┌─────────────────────────────────────────────────────────────────┐
│                      Server Application                          │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐          │
│  │   FastAPI    │  │  Background  │  │   Pharmacy   │          │
│  │  Endpoints   │──┤    Tasks     │──┤  API Client  │          │
│  └──────────────┘  └──────────────┘  └──────────────┘          │
│         │                  │                  │                  │
│         ▼                  ▼                  ▼                  │
│  ┌──────────────────────────────────────────────────┐           │
│  │            SQLAlchemy Database ORM                │           │
│  └──────────────────────────────────────────────────┘           │
│         │                                                        │
│         ▼                                                        │
│  ┌──────────────────────────────────────────────────┐           │
│  │              SQLite Database                      │           │
│  └──────────────────────────────────────────────────┘           │
└─────────────────────────────────────────────────────────────────┘
                               │
                               │ Async HTTP
                               ▼
┌─────────────────────────────────────────────────────────────────┐
│                    External Pharmacy APIs                        │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐          │
│  │  Pharmacy 1  │  │  Pharmacy 2  │  │  Pharmacy 3  │          │
│  │     API      │  │     API      │  │     API      │          │
│  └──────────────┘  └──────────────┘  └──────────────┘          │
└─────────────────────────────────────────────────────────────────┘
```

## Component Details

### iOS Application Layer

#### Views (SwiftUI)
- **LoginView / RegistrationView**: User authentication
- **HomeView**: Dashboard with recommendations
- **MedicalProfileView**: Medical data input
- **MedicationDetailView**: Medication information and ordering
- **MedicationScheduleView**: Calendar-based medication schedule
- **OrdersView**: Order history and tracking
- **SettingsView**: User preferences and profile

#### Services
- **APIService**: HTTP client for server communication
  - Async/await pattern
  - JWT token management
  - Request/response serialization
  
- **AuthenticationManager**: User authentication state
  - Login/logout flows
  - Token persistence
  - User session management
  
- **MedicationManager**: Medication and treatment data
  - Medical profile management
  - Treatment recommendations
  - Schedule management
  
- **OrderManager**: Order lifecycle management
  - Order creation
  - Payment processing
  - Delivery tracking

#### Models
- **User**: User account data
- **Medication**: Medication information
- **Order**: Order details and status
- **MedicationSchedule**: Schedule items
- **Subscription**: Subscription data

### Server Application Layer

#### API Layer (FastAPI)
- **Authentication Endpoints**: `/api/auth/*`
  - User registration
  - Login/token generation
  - User profile retrieval
  
- **User Management**: `/api/users/*`
  - List users (admin)
  - Update permissions (admin)
  - Activate/deactivate accounts
  
- **Medication Endpoints**: `/api/medications/*`
  - Search medications
  - Get medication details
  - Generate recommendations
  
- **Order Endpoints**: `/api/orders/*`
  - Create orders
  - List user orders
  - Track deliveries
  - Update payment status
  
- **Subscription Endpoints**: `/api/subscriptions/*`
  - Create subscriptions
  - View active subscription
  - Cancel subscriptions

#### Business Logic Layer

**Authentication & Authorization** (`auth.py`)
- JWT token generation and validation
- Password hashing with bcrypt
- User session management

**Permission Management** (`permissions.py`)
- Role-based access control
- Permission checking
- Admin operations

**Pharmacy Integration** (`pharmacy_api.py`)
- Asynchronous API client
- Multiple pharmacy support
- Medication data retrieval
- Order submission
- Status tracking

#### Background Tasks
- **Periodic Pharmacy Sync** (5-minute interval)
  - Fetch medication inventory
  - Update prices
  - Sync stock quantities
  - Update delivery options
  
- **Order Status Updates** (5-minute interval)
  - Query pharmacy order status
  - Update delivery tracking
  - Sync payment status

#### Data Layer

**Database Models** (`models.py`)
- Users
- Subscriptions
- Medications (cached)
- Orders
- Treatment Plans
- Medication Schedules

**Schemas** (`schemas.py`)
- Request/response validation
- Data serialization
- Type safety

### Database Schema

```sql
-- Users
CREATE TABLE users (
    id INTEGER PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    full_name VARCHAR(255) NOT NULL,
    phone VARCHAR(50),
    hashed_password VARCHAR(255) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    permissions VARCHAR(500) DEFAULT 'user',
    medical_conditions TEXT,
    current_medications TEXT,
    symptoms TEXT,
    created_at TIMESTAMP
);

-- Subscriptions
CREATE TABLE subscriptions (
    id INTEGER PRIMARY KEY,
    user_id INTEGER REFERENCES users(id),
    plan_type VARCHAR(50) NOT NULL,
    status VARCHAR(50) DEFAULT 'active',
    start_date TIMESTAMP NOT NULL,
    end_date TIMESTAMP NOT NULL,
    amount FLOAT NOT NULL
);

-- Medications (cached from pharmacies)
CREATE TABLE medications (
    id INTEGER PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    pharmacy_id VARCHAR(100) NOT NULL,
    pharmacy_name VARCHAR(255),
    stock_quantity INTEGER DEFAULT 0,
    price FLOAT NOT NULL,
    delivery_methods VARCHAR(500),
    category VARCHAR(100),
    requires_prescription BOOLEAN DEFAULT FALSE,
    last_updated TIMESTAMP
);

-- Orders
CREATE TABLE orders (
    id INTEGER PRIMARY KEY,
    user_id INTEGER REFERENCES users(id),
    medication_id INTEGER REFERENCES medications(id),
    quantity INTEGER NOT NULL,
    pharmacy_id VARCHAR(100) NOT NULL,
    pharmacy_order_id VARCHAR(255),
    total_amount FLOAT NOT NULL,
    status VARCHAR(50) DEFAULT 'pending',
    payment_status VARCHAR(50) DEFAULT 'pending',
    delivery_address TEXT NOT NULL,
    delivery_method VARCHAR(100),
    tracking_number VARCHAR(255),
    created_at TIMESTAMP,
    updated_at TIMESTAMP
);
```

## Communication Flow

### User Registration Flow
```
iOS App → POST /api/auth/register
    ↓
Server validates input
    ↓
Hash password (bcrypt)
    ↓
Insert into database
    ↓
Return user object
    ↓
Auto-login → POST /api/auth/token
    ↓
Generate JWT token
    ↓
Return token to app
    ↓
App stores token locally
```

### Treatment Recommendation Flow
```
User inputs medical data
    ↓
iOS App → POST /api/medications/recommendations
    ↓
Server analyzes conditions/symptoms
    ↓
Query medication database
    ↓
Generate treatment plan
    ↓
Create medication schedule
    ↓
Return recommendations + schedule
    ↓
Display in app
```

### Order Placement Flow
```
User selects medication
    ↓
iOS App → POST /api/orders
    ↓
Server creates order (status: pending)
    ↓
Background task → Submit to pharmacy API
    ↓
Pharmacy confirms order
    ↓
Update order (status: confirmed)
    ↓
Return order details to app
    ↓
User processes payment
    ↓
iOS App → PUT /api/orders/{id}/payment
    ↓
Update payment status
    ↓
Pharmacy begins processing
```

### Asynchronous Pharmacy Sync
```
Background Task (every 5 min)
    ↓
Fetch pharmacy list
    ↓
For each pharmacy:
    ↓
    Async call → Get medications
        ↓
        Parse response
        ↓
        Update database
    ↓
Fetch active orders
    ↓
For each order:
    ↓
    Async call → Get order status
        ↓
        Update order in database
```

## Security Architecture

### Authentication
- **JWT Tokens**: Stateless authentication
- **Token Expiration**: 24-hour validity
- **Secure Storage**: iOS Keychain for tokens

### Authorization
- **Role-Based**: User, Admin roles
- **Permission Checks**: Before sensitive operations
- **Resource Ownership**: Users can only access their data

### Data Protection
- **Password Hashing**: bcrypt with salt
- **HTTPS**: Encrypted communication (production)
- **Input Validation**: Pydantic schemas
- **SQL Injection Prevention**: ORM parameterized queries

### API Security
- **CORS**: Configured allowed origins
- **Rate Limiting**: (to be implemented)
- **API Keys**: For pharmacy integration

## Scalability Considerations

### Current Architecture
- SQLite database (single file)
- Single server instance
- Synchronous pharmacy API calls

### Production Scalability
1. **Database**: Migrate to PostgreSQL
   - Connection pooling
   - Read replicas
   - Sharding by user_id

2. **Server**: Horizontal scaling
   - Load balancer
   - Multiple FastAPI instances
   - Stateless design (JWT)

3. **Caching**: Redis layer
   - Medication data cache
   - Session management
   - Rate limiting

4. **Background Tasks**: Dedicated workers
   - Celery task queue
   - Separate worker processes
   - Job prioritization

5. **CDN**: Static asset delivery
   - Medication images
   - App assets

## Technology Stack

### iOS
- **Language**: Swift 5.9+
- **UI Framework**: SwiftUI
- **Minimum iOS**: 16.0
- **Networking**: URLSession with async/await
- **Storage**: UserDefaults, Keychain

### Server
- **Language**: Python 3.9+
- **Web Framework**: FastAPI 0.104+
- **ORM**: SQLAlchemy 2.0+
- **Database**: SQLite (dev), PostgreSQL (prod)
- **Authentication**: python-jose (JWT)
- **Password Hashing**: passlib (bcrypt)
- **Async HTTP**: aiohttp
- **Validation**: Pydantic

### DevOps (Future)
- **Containerization**: Docker
- **Orchestration**: Kubernetes
- **CI/CD**: GitHub Actions
- **Monitoring**: Prometheus + Grafana
- **Logging**: ELK Stack

## Design Patterns

### iOS
- **MVVM**: Model-View-ViewModel pattern
- **Observable Objects**: Reactive state management
- **Dependency Injection**: EnvironmentObjects
- **Repository Pattern**: Service layer abstraction

### Server
- **REST API**: Resource-based endpoints
- **Async/Await**: Non-blocking I/O
- **Dependency Injection**: FastAPI Depends
- **Repository Pattern**: Database abstraction
- **Background Tasks**: Event-driven processing

## Future Architecture Enhancements

1. **Microservices**: Split into services
   - User service
   - Medication service
   - Order service
   - Payment service

2. **Event-Driven**: Message queue (RabbitMQ/Kafka)
   - Async order processing
   - Real-time notifications
   - Event sourcing

3. **Real-Time Updates**: WebSocket connections
   - Live order tracking
   - Push notifications
   - Chat support

4. **GraphQL**: Flexible data queries
   - Reduce over-fetching
   - Better mobile performance

5. **AI/ML Pipeline**:
   - Treatment recommendation engine
   - Predictive analytics
   - Personalized dosing
