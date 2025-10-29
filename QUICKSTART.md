# Quick Start Guide

## Get Started in 5 Minutes

### 1. Start the Server

```bash
# Navigate to server directory
cd server

# Create virtual environment (first time only)
python -m venv venv

# Activate virtual environment
source venv/bin/activate  # Mac/Linux
# OR
venv\Scripts\activate  # Windows

# Install dependencies (first time only)
pip install -r requirements.txt

# Run the server
python main.py
```

Server will start at: `http://localhost:8000`

### 2. Test the Server

Open your browser and visit:
- API Docs: http://localhost:8000/docs
- Health Check: http://localhost:8000/health

### 3. Run the iOS App

```bash
# Navigate to iOS directory
cd ../iOS/MedicationManager

# Open in Xcode
open MedicationManager.xcodeproj
```

In Xcode:
1. Select your target device (iPhone simulator)
2. Press `Cmd + R` to run
3. Wait for the app to build and launch

### 4. Test the Complete Flow

#### A. Register a New User
1. Tap "Don't have an account? Register"
2. Fill in:
   - Full Name: John Doe
   - Email: john@example.com
   - Password: password123
3. Tap "Register"

#### B. Set Up Medical Profile
1. You'll see "Complete Your Profile" card
2. Tap it and add:
   - Conditions: headache, fever
   - Symptoms: fatigue, pain
3. Tap "Save"

#### C. Get Treatment Recommendations
1. Back on Home screen
2. Tap "Get Treatment Recommendations"
3. View suggested medications with prices

#### D. Place an Order
1. Tap on a recommended medication
2. Select quantity (use +/- buttons)
3. Choose delivery method
4. Tap "Place Order"
5. Enter delivery address
6. Confirm order

#### E. Track Your Order
1. Go to "Orders" tab
2. See your order with status
3. Tap on the order
4. View tracking details
5. Process payment

#### F. View Medication Schedule
1. Go to "Schedule" tab
2. View calendar with scheduled medications
3. Mark medications as taken

### 5. Explore Features

**Home Tab:**
- View medical profile summary
- Get treatment recommendations
- Quick actions

**Schedule Tab:**
- Calendar view
- Medication times
- Mark doses as taken

**Orders Tab:**
- Order history
- Tracking information
- Payment processing

**Settings Tab:**
- Edit medical profile
- Manage subscription
- Notification preferences
- Log out

## Common Issues

### Server won't start?
- Make sure Python 3.9+ is installed
- Check if port 8000 is available
- Activate virtual environment first

### iOS app can't connect to server?
**Simulator:**
- Use `http://localhost:8000/api` in APIService.swift

**Physical Device:**
1. Find your computer's IP: `ipconfig getifaddr en0` (Mac)
2. Update APIService.swift: `http://YOUR_IP:8000/api`
3. Make sure both devices are on same Wi-Fi

### App crashes on launch?
- Clean build folder: `Cmd + Shift + K`
- Rebuild: `Cmd + B`
- If still failing, check Xcode console for errors

## What to Test

✅ User registration and login  
✅ Medical profile input  
✅ Treatment recommendations  
✅ Medication search  
✅ Order placement  
✅ Payment processing  
✅ Order tracking  
✅ Medication schedule  
✅ Settings management  

## Next Steps

- Read the full [README.md](README.md)
- Explore API docs at http://localhost:8000/docs
- Customize the treatment recommendation algorithm
- Add real pharmacy API integration
- Deploy to production

## Demo Credentials

After registering, you can log out and test with:
- Email: (your registered email)
- Password: (your password)

## Support

Having issues? Check:
1. Server is running on port 8000
2. iOS app's API URL is correct
3. Virtual environment is activated
4. All dependencies are installed

Enjoy managing your medications! 💊
