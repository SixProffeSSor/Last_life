# Project Structure

## Complete File Organization

```
medication-management-system/
│
├── README.md                          # Main project documentation
├── QUICKSTART.md                      # Quick start guide
├── ARCHITECTURE.md                    # System architecture documentation
├── LICENSE                            # Project license
├── .gitignore                         # Git ignore rules
│
├── server/                            # Server application (Python/FastAPI)
│   ├── main.py                        # Main FastAPI application
│   ├── database.py                    # Database configuration
│   ├── models.py                      # SQLAlchemy database models
│   ├── schemas.py                     # Pydantic request/response schemas
│   ├── auth.py                        # Authentication utilities
│   ├── permissions.py                 # Permission management
│   ├── pharmacy_api.py                # Pharmacy API integration
│   ├── config.py                      # Configuration settings
│   ├── requirements.txt               # Python dependencies
│   ├── .gitignore                     # Server-specific ignore rules
│   └── medication_management.db       # SQLite database (auto-generated)
│
└── iOS/                               # iOS application (Swift/SwiftUI)
    ├── .gitignore                     # iOS-specific ignore rules
    └── MedicationManager/             # Xcode project
        ├── MedicationManagerApp.swift # App entry point
        ├── ContentView.swift          # Main navigation view
        ├── Info.plist                 # App configuration
        │
        ├── Models/                    # Data models
        │   ├── User.swift             # User data structures
        │   ├── Medication.swift       # Medication models
        │   └── Order.swift            # Order models
        │
        ├── Services/                  # Business logic layer
        │   ├── APIService.swift       # HTTP client for server communication
        │   ├── AuthenticationManager.swift  # Authentication state management
        │   ├── MedicationManager.swift      # Medication data management
        │   └── OrderManager.swift           # Order lifecycle management
        │
        └── Views/                     # UI components
            ├── Authentication/        # Login & registration
            │   ├── LoginView.swift
            │   └── RegistrationView.swift
            │
            ├── Home/                  # Home screen
            │   └── HomeView.swift
            │
            ├── Medical/               # Medical profile
            │   └── MedicalProfileView.swift
            │
            ├── Medication/            # Medication views
            │   └── MedicationDetailView.swift
            │
            ├── Schedule/              # Medication schedule
            │   └── MedicationScheduleView.swift
            │
            ├── Orders/                # Order management
            │   └── OrdersView.swift
            │
            └── Settings/              # Settings & preferences
                └── SettingsView.swift
```

## File Descriptions

### Root Level

- **README.md**: Comprehensive project documentation including features, setup instructions, and deployment guide
- **QUICKSTART.md**: 5-minute quick start guide for immediate testing
- **ARCHITECTURE.md**: Detailed system architecture, component diagrams, and design patterns
- **LICENSE**: MIT license file
- **.gitignore**: Combined ignore patterns for both server and iOS projects

### Server Application (`/server`)

#### Core Application Files
- **main.py** (497 lines): FastAPI application with all API endpoints, background tasks, and business logic
  - Authentication endpoints (`/api/auth/*`)
  - User management (`/api/users/*`)
  - Medication endpoints (`/api/medications/*`)
  - Order management (`/api/orders/*`)
  - Subscription management (`/api/subscriptions/*`)
  - Background tasks for pharmacy sync

#### Data Layer
- **database.py**: SQLAlchemy async database configuration
- **models.py**: Database table definitions (Users, Subscriptions, Medications, Orders, Treatment Plans, Medication Schedules)
- **schemas.py**: Pydantic schemas for request/response validation and serialization

#### Business Logic
- **auth.py**: JWT token management, password hashing, user authentication
- **permissions.py**: Role-based access control and permission checking
- **pharmacy_api.py**: Async pharmacy API client with mock implementation
- **config.py**: Application configuration and environment variables

#### Configuration
- **requirements.txt**: Python package dependencies
- **.gitignore**: Python and database file exclusions

### iOS Application (`/iOS/MedicationManager`)

#### Application Core
- **MedicationManagerApp.swift**: SwiftUI app entry point with environment objects
- **ContentView.swift**: Main navigation and tab view structure
- **Info.plist**: App metadata and permissions

#### Models (`/Models`)
Data structures for:
- **User.swift**: User account, authentication, and medical profile
- **Medication.swift**: Medications, schedules, and treatment plans
- **Order.swift**: Orders, tracking, and subscriptions

#### Services (`/Services`)
Business logic managers:
- **APIService.swift**: HTTP client with async/await, JWT token management, all API calls
- **AuthenticationManager.swift**: User authentication state, login/logout flows
- **MedicationManager.swift**: Medical profile, treatment recommendations, schedule management
- **OrderManager.swift**: Order creation, payment processing, delivery tracking

#### Views (`/Views`)

**Authentication** - User onboarding
- LoginView: Email/password login with error handling
- RegistrationView: New user registration form

**Home** - Main dashboard
- HomeView: Welcome screen, medical profile card, treatment recommendations, quick actions

**Medical** - Health information
- MedicalProfileView: Input/edit medical conditions, medications, symptoms, allergies

**Medication** - Medication details
- MedicationDetailView: Medication info, pricing, ordering interface, address input

**Schedule** - Medication calendar
- MedicationScheduleView: Calendar view, daily schedule, intake tracking

**Orders** - Order management
- OrdersView: Order history, tracking details, payment processing

**Settings** - User preferences
- SettingsView: Profile management, medical information, subscription, preferences, logout

## Key Features by File

### Server Features

**main.py**
- ✅ User registration with validation
- ✅ JWT authentication
- ✅ Admin user management
- ✅ Permission-based access control
- ✅ Medication search and recommendations
- ✅ Treatment plan generation
- ✅ Order placement and tracking
- ✅ Payment status management
- ✅ Subscription management
- ✅ Background pharmacy data sync (every 5 min)
- ✅ Automated order status updates

**pharmacy_api.py**
- ✅ Multiple pharmacy support
- ✅ Async medication data retrieval
- ✅ Order submission to pharmacies
- ✅ Real-time order tracking
- ✅ Stock and price updates

### iOS Features

**All Views**
- ✅ Modern SwiftUI design
- ✅ Responsive layouts
- ✅ Error handling
- ✅ Loading states
- ✅ Pull-to-refresh
- ✅ Form validation

**Managers**
- ✅ Async/await network calls
- ✅ State management with @Published
- ✅ Local data persistence
- ✅ Token management
- ✅ Error propagation

## Data Flow

### Authentication Flow
```
LoginView → AuthenticationManager → APIService → Server (/api/auth/token)
    ↓
JWT Token stored
    ↓
Navigate to MainTabView
```

### Order Flow
```
MedicationDetailView → OrderManager → APIService → Server (/api/orders)
    ↓
Background task submits to pharmacy
    ↓
OrdersView shows updated status
```

### Schedule Flow
```
MedicalProfileView → MedicationManager → APIService → Server (/api/medications/recommendations)
    ↓
Treatment plan generated
    ↓
MedicationScheduleView displays schedule
```

## Setup Requirements

### Server
- Python 3.9+
- All packages in `requirements.txt`
- Port 8000 available

### iOS
- macOS with Xcode 14+
- iOS 16.0+ simulator or device
- Swift 5.9+

## Running the Application

### Server
```bash
cd server
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
python main.py
```

### iOS
```bash
cd iOS/MedicationManager
open MedicationManager.xcodeproj
# Press Cmd+R in Xcode
```

## Development Workflow

1. **Start Server**: Always run server first
2. **Update API URL**: Point iOS app to server (localhost for simulator)
3. **Test Features**: Follow user flows in QUICKSTART.md
4. **Check Logs**: Server console shows all requests
5. **Debug**: Use Xcode debugger for iOS issues

## Extension Points

### Adding New Features

**New Server Endpoint**:
1. Add route in `main.py`
2. Create schema in `schemas.py`
3. Update database model if needed
4. Test with Swagger UI

**New iOS View**:
1. Create SwiftUI view in appropriate folder
2. Add navigation in `ContentView.swift`
3. Connect to existing manager or create new one
4. Test in simulator

**New Pharmacy Integration**:
1. Update `pharmacy_api.py` with real API calls
2. Add authentication headers
3. Map response to our schema
4. Test background sync

## Code Statistics

- **Total Files**: 30+
- **Server Code**: ~2,000 lines
- **iOS Code**: ~2,500 lines
- **Documentation**: ~1,500 lines
- **Languages**: Python, Swift, Markdown

## Quality Checklist

✅ Type hints throughout Python code  
✅ Pydantic validation on all inputs  
✅ Async/await for I/O operations  
✅ Error handling with try/catch  
✅ JWT security implementation  
✅ CORS configuration  
✅ SwiftUI best practices  
✅ MVVM architecture in iOS  
✅ Reusable components  
✅ Comprehensive documentation  

## Next Steps

1. Review README.md for full feature documentation
2. Follow QUICKSTART.md to test the system
3. Read ARCHITECTURE.md to understand design decisions
4. Customize treatment recommendation algorithm
5. Integrate real pharmacy APIs
6. Deploy to production environment

---

For questions or issues, refer to the documentation files or check server logs at `http://localhost:8000/docs`
