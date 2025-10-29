# Medication Management System

A comprehensive medication management solution consisting of an iOS application and a server-side application that communicate asynchronously. The system helps users manage their medications, receive treatment recommendations, place orders from pharmacies, and track deliveries.

## 🏗️ Architecture

### System Components

1. **iOS Mobile Application** - User-facing Swift/SwiftUI app
2. **Server Application** - Python FastAPI backend with async support
3. **Database** - SQLite (upgradeable to PostgreSQL for production)
4. **Pharmacy API Integration** - Asynchronous communication with pharmacy systems

### Communication Model

The system uses **asynchronous REST API** communication:
- iOS app makes HTTP requests to the server
- Server processes requests asynchronously
- Background tasks handle pharmacy API synchronization
- Real-time order status updates

## 🚀 Features

### Server Application

#### User Administration
- User registration and authentication
- JWT token-based security
- User profile management
- Role-based access control

#### Permission Management
- Admin and user roles
- Permission-based access control
- User status management (active/inactive)

#### Subscription Management
- Multiple subscription plans (monthly, yearly)
- Subscription status tracking
- Payment integration hooks
- Automatic renewal handling

#### Pharmacy API Integration
- **Asynchronous medication data sync** - Periodic background tasks retrieve:
  - Available stock quantities
  - Current prices
  - Delivery methods (standard, express, pickup)
- **Order submission** - Submit orders to pharmacy systems
- **Order tracking** - Real-time status updates:
  - Payment status
  - Delivery progress
  - Tracking numbers

### iOS Application

#### User Registration & Authentication
- Secure registration with validation
- JWT-based authentication
- Persistent login sessions
- Profile management

#### Medical Profile Management
- Input medical conditions
- List current medications
- Track symptoms
- Record allergies
- Edit anytime in settings

#### Treatment Plan Recommendations
- AI-powered medication suggestions based on:
  - Medical conditions
  - Symptoms
  - Current medications
- Automatic schedule generation:
  - Medication intake times
  - Dosages
  - Duration
  - Special instructions

#### Medication Ordering
- Browse medication catalog
- Search functionality
- View prices and availability
- Place orders with multiple delivery options
- Integrated payment processing

#### Order Tracking
- Real-time order status
- Delivery tracking
- Payment status monitoring
- Order history

#### Medication Schedule
- Calendar-based schedule view
- Daily medication reminders
- Dosage tracking
- Intake confirmation

## 📋 Prerequisites

### Server Requirements
- Python 3.9 or higher
- pip (Python package manager)

### iOS Requirements
- macOS with Xcode 14 or higher
- iOS 16.0+ deployment target
- Swift 5.9+

## 🔧 Installation & Setup

### Server Setup

1. **Navigate to server directory:**
```bash
cd server
```

2. **Create virtual environment:**
```bash
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
```

3. **Install dependencies:**
```bash
pip install -r requirements.txt
```

4. **Configure environment (optional):**
Edit `main.py` to update:
- `SECRET_KEY` for JWT tokens
- Database connection settings
- CORS origins for iOS app

5. **Run the server:**
```bash
python main.py
```

The server will start on `http://localhost:8000`

6. **Access API documentation:**
- Swagger UI: `http://localhost:8000/docs`
- ReDoc: `http://localhost:8000/redoc`

### iOS App Setup

1. **Navigate to iOS directory:**
```bash
cd iOS/MedicationManager
```

2. **Update server URL:**
Open `Services/APIService.swift` and update the `baseURL`:
```swift
private let baseURL = "http://YOUR_SERVER_ADDRESS:8000/api"
```

For local development:
- Simulator: `http://localhost:8000/api`
- Physical device: `http://YOUR_COMPUTER_IP:8000/api`

3. **Open in Xcode:**
```bash
open MedicationManager.xcodeproj
```

4. **Build and run:**
- Select your target device/simulator
- Press `Cmd + R` to build and run

## 📱 Usage Guide

### First-Time User Flow

1. **Launch the app** → Login screen appears
2. **Register** → Tap "Register" and fill in your details
3. **Complete medical profile** → Add conditions, symptoms, medications
4. **Get recommendations** → System suggests treatment plans
5. **Review medications** → Browse suggested medications with prices
6. **Place order** → Select medication, quantity, and delivery method
7. **Track order** → Monitor payment and delivery status
8. **Manage schedule** → View and track medication intake

### Key User Journeys

#### Getting Treatment Recommendations
1. Go to Settings → Medical Profile
2. Add your conditions (e.g., "headache", "fever")
3. Add symptoms you're experiencing
4. Return to Home screen
5. Tap "Get Treatment Recommendations"
6. View personalized medication suggestions

#### Placing an Order
1. Browse recommended medications or search
2. Tap on a medication to view details
3. Select quantity and delivery method
4. Enter delivery address
5. Confirm order
6. Process payment

#### Tracking Medication Schedule
1. Navigate to Schedule tab
2. View calendar with scheduled medications
3. Tap on medication to see details
4. Mark as taken when you take your medication

## 🔐 Security Features

- **Password Hashing**: bcrypt for secure password storage
- **JWT Tokens**: Secure authentication with expiration
- **HTTPS Ready**: Configure SSL for production
- **Input Validation**: Pydantic schemas validate all inputs
- **SQL Injection Protection**: SQLAlchemy ORM prevents SQL injection
- **CORS Protection**: Configurable allowed origins

## 🗄️ Database Schema

### Users Table
- User authentication and profile data
- Medical conditions, medications, symptoms

### Subscriptions Table
- Subscription plans and status
- Payment tracking

### Medications Table
- Cached pharmacy inventory
- Prices and availability
- Stock quantities

### Orders Table
- User orders and payment status
- Delivery tracking
- Pharmacy integration data

### Treatment Plans Table
- User-specific treatment plans
- Medication schedules

### Medication Schedules Table
- Detailed medication timing
- Dosage instructions

## 🔄 Asynchronous Operations

### Background Tasks

The server runs continuous background tasks:

1. **Pharmacy Data Sync** (every 5 minutes)
   - Fetches latest medication prices
   - Updates stock quantities
   - Retrieves delivery options

2. **Order Status Updates** (every 5 minutes)
   - Queries pharmacy APIs for order status
   - Updates delivery tracking
   - Notifies users of status changes

### Async API Communication

- All iOS → Server communication uses async/await
- Server uses FastAPI's async capabilities
- Background tasks don't block request handling
- Real-time updates without polling

## 📊 API Endpoints

### Authentication
- `POST /api/auth/register` - Register new user
- `POST /api/auth/token` - Login and get JWT token
- `GET /api/auth/me` - Get current user info

### Medications
- `GET /api/medications/search` - Search medications
- `GET /api/medications/{id}` - Get medication details
- `POST /api/medications/recommendations` - Get treatment recommendations

### Orders
- `POST /api/orders` - Create new order
- `GET /api/orders` - List user orders
- `GET /api/orders/{id}` - Get order details
- `GET /api/orders/{id}/tracking` - Get tracking info
- `PUT /api/orders/{id}/payment` - Update payment status

### Subscriptions
- `POST /api/subscriptions` - Create subscription
- `GET /api/subscriptions/my` - Get active subscription
- `PUT /api/subscriptions/{id}/cancel` - Cancel subscription

### Admin (requires admin permission)
- `GET /api/users` - List all users
- `PUT /api/users/{id}/permissions` - Update permissions
- `PUT /api/users/{id}/status` - Activate/deactivate user

## 🧪 Testing

### Server Testing
```bash
# Run with test database
python -m pytest tests/

# Test specific endpoint
curl http://localhost:8000/health
```

### iOS Testing
- Unit tests: `Cmd + U` in Xcode
- UI tests: Use XCTest framework
- Manual testing with iOS Simulator

## 🚀 Production Deployment

### Server Deployment

1. **Update security settings:**
   - Generate strong `SECRET_KEY`
   - Enable HTTPS
   - Configure allowed CORS origins
   - Use PostgreSQL instead of SQLite

2. **Deploy options:**
   - AWS EC2 / DigitalOcean
   - Heroku
   - Docker container
   - Kubernetes

3. **Environment variables:**
```bash
export SECRET_KEY="your-production-secret-key"
export DATABASE_URL="postgresql://user:pass@host/db"
export ALLOWED_ORIGINS="https://your-app-domain.com"
```

### iOS App Deployment

1. **Update configuration:**
   - Set production server URL
   - Configure code signing
   - Update bundle identifier

2. **App Store submission:**
   - Archive app in Xcode
   - Upload to App Store Connect
   - Submit for review

## 🔮 Future Enhancements

- [ ] Push notifications for medication reminders
- [ ] Integration with Apple Health
- [ ] Barcode scanning for medication input
- [ ] Multiple language support
- [ ] Video consultations with pharmacists
- [ ] Insurance claim integration
- [ ] Prescription image upload and OCR
- [ ] Family account management
- [ ] Analytics dashboard
- [ ] Machine learning for better recommendations

## 🤝 Integration with Real Pharmacy APIs

The current implementation uses mock pharmacy APIs. To integrate with real pharmacies:

1. **Update `pharmacy_api.py`:**
   - Replace mock methods with actual HTTP requests
   - Implement pharmacy-specific authentication
   - Handle API rate limiting
   - Add error handling and retries

2. **Example real integration:**
```python
async def get_medications(self, pharmacy_id: str) -> List[Dict]:
    async with aiohttp.ClientSession() as session:
        headers = {"Authorization": f"Bearer {self.get_pharmacy_token()}"}
        async with session.get(
            f"{self.pharmacy_base_url}/medications",
            headers=headers
        ) as response:
            return await response.json()
```

## 📞 Support

For issues and questions:
- Create an issue in the repository
- Contact support team
- Check API documentation at `/docs`

## 📄 License

See LICENSE file for details.

## 🙏 Acknowledgments

- FastAPI framework for async Python web APIs
- SwiftUI for modern iOS development
- SQLAlchemy for database management
- JWT for secure authentication

---

**Note**: This is a demonstration application. For production use, ensure proper security audits, compliance with healthcare regulations (HIPAA, etc.), and thorough testing.
