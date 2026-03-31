# Physical Device Setup Checklist

## Pre-Deployment Checklist

### Network Configuration
- [ ] Find your Mac's IP address (run `ifconfig | grep "inet " | grep -v 127.0.0.1`)
- [ ] Update `/Backend/.env` with your IP in `BASE_URL`
- [ ] Update `/frontend/.env` with your IP in `API_BASE_URL` and `ML_BACKEND_URL`
- [ ] Verify Mac and device are on same WiFi network
- [ ] Check Mac firewall allows ports 5001 and 5002

### Database Setup
- [ ] MongoDB is running locally OR MongoDB Atlas URI configured
- [ ] Verify MongoDB connection: `mongosh` or connection string test
- [ ] Database `farmer_advisory` exists

### Backend Services
- [ ] Python virtual environment created in `/Backend` directory
- [ ] Python virtual environment created in `/ml backend` directory
- [ ] Dependencies installed: `pip install -r requirements.txt`
- [ ] Backend `.env` file configured
- [ ] Frontend `.env` file configured

### Physical Device Preparation

#### iOS Device
- [ ] iPhone/iPad connected via USB to Mac
- [ ] Device is unlocked
- [ ] Trust device when prompted
- [ ] Run `flutter devices` to verify connection

#### Android Device
- [ ] Android phone connected via USB to Mac
- [ ] USB Debugging enabled (Settings > Developer Options)
- [ ] Trust the computer when prompted
- [ ] Run `adb devices` to verify connection

---

## Deployment Steps

### Step 1: Start MongoDB (Terminal 1)
```bash
brew services start mongodb-community
# Wait 5 seconds for startup
```

### Step 2: Start Main Backend (Terminal 2)
```bash
cd "/Users/admin/Downloads/farmer_advisory_portal-main 2/Backend"
source venv/bin/activate
python app.py
# Wait until you see: "Running on http://0.0.0.0:5001"
```

✓ Check: Open browser → `http://192.168.1.105:5001/` (use your IP)
Expected: `{"status": "success", "message": "Backend Running"}`

### Step 3: Start ML Backend (Terminal 3)
```bash
cd "/Users/admin/Downloads/farmer_advisory_portal-main 2/ml backend"
source venv/bin/activate
python main.py
# Wait until you see: "Uvicorn running on http://0.0.0.0:5002"
```

✓ Check: Open browser → `http://192.168.1.105:5002/docs` (use your IP)
Expected: FastAPI Swagger UI loads

### Step 4: Deploy to Physical Device (Terminal 4)
```bash
cd "/Users/admin/Downloads/farmer_advisory_portal-main 2/frontend"
flutter pub get
flutter devices
# Verify your device appears in the list
flutter run
# Wait until app launches on device
```

---

## Testing on Device

### 1. Test Backend Connectivity
- [ ] Open app Settings
- [ ] Verify API calls work (check app for "Backend Running" status)

### 2. Test ML Dashboard
- [ ] Navigate to ML Dashboard
- [ ] Test Crop Recommendation (enter: temp=30, humidity=60, rainfall=70)
- [ ] Expected: Gets crop recommendation from ML backend

### 3. Test Commodity Analysis
- [ ] Enter state: "Maharashtra"
- [ ] Enter commodity: "bajra"
- [ ] Expected: Shows demand, production, and risk level

### 4. Test Millet Registration
- [ ] Go to Millet Registration
- [ ] Enter millet details
- [ ] Capture live photo
- [ ] Submit
- [ ] Expected: Success message with planting ID

### 5. Check Millet Tracking
- [ ] Go to Millet Tracking
- [ ] View registered plantings
- [ ] Check overproduction risk calculation

---

## Port Verification

Run these commands to verify all services are running:

```bash
# Check if ports are listening
lsof -i :5001    # Backend
lsof -i :5002    # ML Backend
lsof -i :27017   # MongoDB
```

Expected output: Process names and PIDs for each service

---

## Troubleshooting Quick Reference

| Issue | Solution |
|-------|----------|
| Device not found | Run `flutter devices` or `adb devices`, ensure USB debugging enabled |
| Connection timeout | Check `.env` files have correct IP, verify firewall settings |
| MongoDB connection error | Run `brew services restart mongodb-community` |
| Backend won't start | Check port 5001 not in use: `lsof -i :5001` |
| ML backend won't start | Check port 5002 not in use: `lsof -i :5002` |
| Pod error on iOS | Run `flutter clean`, then `flutter pub get` |
| API calls failing | Verify device and Mac on same WiFi, ping machine IP from device |
| Photo upload fails | Check `/uploads/millet_planting/` folder exists |

---

## After Deployment

### Hot Reload During Development
Once app is running on device:
- Press `R` → Hot reload (code changes only)
- Press `R` twice → Hot restart (with state reset)
- Press `Q` → Quit app

### View Logs
```bash
flutter logs          # All logs
flutter run -v        # Verbose mode
```

### Update `.env` Without Rebuilding
For network configuration changes:
1. Update `.env` file
2. Hot restart app: Press `R` twice in terminal

---

## File Locations Reference

```
farmer_advisory_portal/
├── Backend/
│   ├── app.py              ← Main backend entry
│   ├── .env                ← Backend config
│   ├── routes/
│   │   ├── millet_routes.py
│   │   ├── crop_routes.py
│   │   └── ...
│   └── uploads/
│       └── millet_planting/    ← Photo storage
│
├── ml backend/
│   ├── main.py             ← ML backend entry
│   ├── train_crop_model.py
│   └── ...
│
├── frontend/
│   ├── lib/
│   │   ├── main.dart
│   │   ├── services/
│   │   │   ├── ml_service.dart
│   │   │   └── millet_service.dart
│   │   └── screens/ml/
│   │       ├── ml_dashboard_screen.dart
│   │       ├── millet_registration_screen.dart
│   │       ├── millet_tracking_screen.dart
│   │       └── ...
│   ├── .env                ← Frontend config
│   └── pubspec.yaml
│
└── DEVICE_SETUP_GUIDE.md   ← Full setup documentation
```

---

## Success Indicators

✅ All services running:
- Terminal 1: MongoDB running
- Terminal 2: Backend running on port 5001
- Terminal 3: ML Backend running on port 5002
- Terminal 4: Flutter app running on physical device

✅ App functionality working:
- ML Dashboard loads
- API calls succeed
- Photos upload successfully
- Millet registrations save to database
- Overproduction risk calculates correctly

---

**You're ready to deploy! Follow the steps above in order.** 🚀
