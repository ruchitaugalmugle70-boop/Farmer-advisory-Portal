# Quick Start Guide - Physical Device Deployment

## 🚀 Super Fast Setup (5 minutes)

### For the Impatient Developer

```bash
# 1. One-time setup (takes ~2 minutes)
bash "/Users/admin/Downloads/farmer_advisory_portal-main 2/setup_device.sh"

# 2. Then open 4 terminals and run:

# Terminal 1:
brew services start mongodb-community

# Terminal 2:
cd "/Users/admin/Downloads/farmer_advisory_portal-main 2/Backend"
source venv/bin/activate && python app.py

# Terminal 3:
cd "/Users/admin/Downloads/farmer_advisory_portal-main 2/ml backend"
source venv/bin/activate && python main.py

# Terminal 4:
cd "/Users/admin/Downloads/farmer_advisory_portal-main 2/frontend"
flutter run
```

**That's it! App will launch on your device in ~30 seconds.** ✅

---

## What Gets Deployed

### Backend Services
| Service | Port | Status |
|---------|------|--------|
| Flask Backend | 5001 | Running |
| FastAPI ML Backend | 5002 | Running |
| MongoDB | 27017 | Running |

### Frontend Features
- ✅ ML Dashboard (Crop Recommendations, Yield Prediction, Commodity Analysis)
- ✅ Millet Registration with Photo Capture
- ✅ Millet Tracking & Overproduction Risk Calculation
- ✅ Real-time Database Sync

---

## Verify Everything Works

### Test 1: Backend is Running
```bash
# In any terminal:
curl http://YOUR_IP:5001/
# Expected: {"status": "success", "message": "Backend Running"}
```

### Test 2: ML Backend is Running
```bash
# In any terminal:
curl http://YOUR_IP:5002/
# Expected: FastAPI documentation or success response
```

### Test 3: App Connects
- Open app on device
- Navigate to ML Dashboard
- Should load without errors
- Try crop recommendation with sample values

### Test 4: Millet Registration
- Go to Millet Registration Screen
- Fill in:
  - Millet Name: "Bajra"
  - Variety: "HB3"
  - Harvest Date: 2026-06-15
  - Plot Area: 2.5 acres
- Take photo
- Should save successfully

---

## Common Issues & Quick Fixes

### "Connection Refused"
```bash
# Check if backend is actually running
ps aux | grep python | grep app.py
ps aux | grep python | grep main.py

# If not, check port conflicts
lsof -i :5001
lsof -i :5002

# Kill old processes if needed
kill -9 PID_NUMBER
```

### "Device Not Found"
```bash
# Check device connection
flutter devices

# For iOS: 
# - Plug in USB cable
# - Unlock device
# - Trust the Mac when prompted

# For Android:
# - Enable USB Debugging in Settings > Developer Options
# - Plug in USB cable
# - Allow debugging when prompted
```

### "MongoDB Connection Error"
```bash
# Restart MongoDB
brew services restart mongodb-community

# Or check if it's running
brew services list | grep mongodb
```

### "Port Already in Use"
```bash
# Find what's using the port
lsof -i :5001

# Kill the process
kill -9 PID_NUMBER

# Then restart the service
```

---

## Useful Commands

```bash
# View Flask backend logs
ps aux | grep "python app.py"

# View ML backend logs
ps aux | grep "python main.py"

# View Flutter logs
flutter logs

# Check device connection status
flutter devices

# List running processes on ports
lsof -i :5001
lsof -i :5002
lsof -i :27017

# Force stop all Python processes
pkill -9 python

# Check network connectivity from device
# From device browser: http://YOUR_IP:5001/
```

---

## Development Workflow

### After Initial Setup

```bash
# Each time you want to develop:

# Terminal 1: Keep MongoDB running
brew services start mongodb-community

# Terminal 2: Start backend (or keep running)
cd Backend && source venv/bin/activate && python app.py

# Terminal 3: Start ML backend (or keep running)
cd "ml backend" && source venv/bin/activate && python main.py

# Terminal 4: Hot reload frontend
cd frontend && flutter run

# During development:
# Press 'R' for hot reload (fast)
# Press 'R' twice for hot restart (with state reset)
# Press 'Q' to quit
```

### Making Code Changes

**Frontend Changes:**
1. Edit `.dart` file in `frontend/lib/`
2. Press `R` in terminal → Instant reload on device
3. No rebuild needed!

**Backend Changes:**
1. Edit `.py` file in `Backend/routes/`
2. Backend auto-reloads (Flask debug mode)
3. Just refresh API call in app

**ML Model Changes:**
1. Edit `ml backend/main.py`
2. Restart ML backend (Terminal 3: Ctrl+C then up arrow + Enter)
3. Refresh app in Terminal 4

---

## Performance Tips

1. **Keep Terminals Open**: Don't close terminals - backends will stop
2. **Use Hot Reload**: Don't rebuild app for every change
3. **Check Logs**: Use `flutter logs` to debug issues
4. **Monitor Resources**: Keep an eye on Terminal logs for errors
5. **Clean Cache**: If things break, run `flutter clean` then `flutter pub get`

---

## Expected Output When Running

### Terminal 1 (MongoDB)
```
==> mongodb-community
It started successfully!
```

### Terminal 2 (Backend)
```
🚀 Registered Routes:
...
 * Running on http://0.0.0.0:5001
```

### Terminal 3 (ML Backend)
```
INFO:     Uvicorn running on http://0.0.0.0:5002 (Press CTRL+C to quit)
```

### Terminal 4 (Flutter)
```
Launching lib/main.dart on iPhone 14 in debug mode...
...
💪 Built ... in X seconds
🔥 To hot reload changes while running, press "r" or "R".
```

---

## Network Configuration

### Find Your IP
```bash
ifconfig | grep "inet " | grep -v 127.0.0.1
```

### Update Configuration
Both `.env` files should have:
```
API_BASE_URL=http://YOUR_IP:5001
ML_BACKEND_URL=http://YOUR_IP:5002
```

### Verify Device Can Connect
From physical device browser:
```
http://YOUR_IP:5001/
```
Should show: `{"status": "success", "message": "Backend Running"}`

---

## File Quick Reference

| File | Purpose |
|------|---------|
| `Backend/.env` | Backend configuration |
| `frontend/.env` | Frontend API URLs |
| `Backend/app.py` | Main Flask backend |
| `ml backend/main.py` | ML FastAPI backend |
| `frontend/lib/main.dart` | Flutter app entry |
| `DEVICE_SETUP_GUIDE.md` | Full setup guide |
| `DEPLOYMENT_CHECKLIST.md` | Pre-deployment checklist |
| `setup_device.sh` | Automated setup script |

---

## Troubleshooting Hierarchy

```
Issue
├── Device won't connect
│   ├── Check USB cable
│   ├── Run: flutter devices
│   └── Unlock device & trust Mac/Android
├── API calls fail
│   ├── Check .env files have correct IP
│   ├── Verify backends running (Terminal logs)
│   └── Ping IP from device: http://YOUR_IP:5001/
├── Backend crashes
│   ├── Check error in Terminal 2/3
│   ├── Kill old processes: pkill -9 python
│   └── Restart service
└── App crashes
    ├── Check flutter logs
    ├── Run: flutter clean
    └── Run: flutter pub get && flutter run
```

---

## Getting Help

### Check Logs First
```bash
# Terminal 4 (Flutter):
flutter logs -v

# Terminal 2 (Backend):
# Look at Terminal 2 output directly

# Terminal 3 (ML):
# Look at Terminal 3 output directly
```

### Key Files to Check
- Backend errors: `Backend/app.py` output
- ML errors: `ml backend/main.py` output
- Frontend errors: Run `flutter logs`

### Reset Everything
```bash
# Stop all services (Ctrl+C in each terminal)

# Full reset:
pkill -9 python
pkill -9 mongo
flutter clean

# Start fresh:
bash setup_device.sh
# Then run terminals again
```

---

## Success Checklist ✅

- [ ] `.env` files updated with your IP
- [ ] MongoDB running
- [ ] Backend running on port 5001
- [ ] ML Backend running on port 5002
- [ ] Physical device connected via USB/WiFi
- [ ] Flutter app launched on device
- [ ] App can make API calls
- [ ] ML Dashboard loads without errors
- [ ] Can register millet with photo
- [ ] Millet appears in tracking screen

**All checked? You're ready to develop!** 🎉

---

## Next Steps

1. Explore the app features on the device
2. Make code changes and hot reload
3. Test all features (ML Dashboard, Millet Registration, Commodity Analysis)
4. Build production APK/IPA when ready

**Questions? Check DEVICE_SETUP_GUIDE.md for detailed information.**
