# Project Structure & File Organization

## Directory Tree

```
farmer_advisory_portal/
│
├── 📚 Documentation (Read these!)
│   ├── README.md                      ← Project overview
│   ├── DEVICE_SETUP_GUIDE.md          ← Full setup instructions
│   ├── DEPLOYMENT_CHECKLIST.md        ← Pre-deployment checklist
│   ├── QUICK_START.md                 ← TL;DR version
│   └── PROJECT_STRUCTURE.md           ← This file
│
├── 🔧 Setup Scripts
│   └── setup_device.sh                ← Automated setup (run once)
│
├── Backend/
│   ├── app.py                         ← Main Flask application
│   ├── config.py                      ← Configuration settings
│   ├── requirements.txt               ← Python dependencies
│   ├── .env                           ← Environment variables
│   ├── venv/                          ← Virtual environment (auto-created)
│   │
│   ├── routes/
│   │   ├── __init__.py
│   │   ├── auth_routes.py             ← Authentication & farmer registration
│   │   ├── crop_routes.py             ← Crop management
│   │   ├── millet_routes.py           ← Millet planting & tracking ⭐ NEW
│   │   ├── farmer.routes.py           ← Farmer specific routes
│   │   ├── buyer_routes.py            ← Buyer management
│   │   ├── government_routes.py       ← Government officer routes
│   │   ├── market_routes.py           ← Market data
│   │   ├── equipment_routes.py        ← Equipment management
│   │   ├── warehouse_routes.py        ← Warehouse operations
│   │   ├── subsidy_routes.py          ← Subsidy management
│   │   └── uploads/
│   │       └── millet_reports/
│   │
│   ├── utils/
│   │   ├── __init__.py
│   │   ├── advisory_logic.py          ← Business logic
│   │   └── risk_engine.py             ← Risk calculations
│   │
│   ├── uploads/                       ← File storage
│   │   ├── aadhar/                    ← ID documents
│   │   ├── crop_photos/               ← Crop images
│   │   ├── equipment/                 ← Equipment photos
│   │   ├── land/                      ← Land documents
│   │   ├── millet_reports/            ← Millet reports
│   │   ├── millet_planting/           ← Millet registration photos ⭐ NEW
│   │   ├── seed_bills/                ← Seed purchase bills
│   │   └── subsidy_damage/            ← Subsidy claim photos
│   │
│   └── market_prices.csv              ← Market data
│
├── ml backend/
│   ├── main.py                        ← FastAPI ML server ⭐ UPDATED
│   ├── train_crop_model.py            ← Model training script
│   ├── requirements.txt               ← Python dependencies
│   ├── venv/                          ← Virtual environment (auto-created)
│   │
│   ├── Crop_recommendation.csv        ← Training data
│   ├── demand_prediction.csv          ← Demand forecasts
│   ├── production.csv                 ← Production data
│   ├── oversupply_realtime_predictions.csv
│   ├── crop_model.pkl                 ← Trained ML model
│   │
│   └── __pycache__/                   ← Python cache (auto-created)
│
├── frontend/ (Flutter App)
│   ├── pubspec.yaml                   ← Flutter dependencies
│   ├── analysis_options.yaml
│   ├── .env                           ← Frontend config
│   │
│   ├── lib/
│   │   ├── main.dart                  ← App entry point & routing ⭐ UPDATED
│   │   │
│   │   ├── config/                    ← App configuration
│   │   │
│   │   ├── services/
│   │   │   ├── ml_service.dart        ← ML API calls ⭐ NEW
│   │   │   └── millet_service.dart    ← Millet API calls ⭐ NEW
│   │   │
│   │   ├── screens/
│   │   │   ├── role_selection_screen.dart
│   │   │   ├── farmer_auth_screen.dart
│   │   │   ├── login_screen.dart
│   │   │   ├── register_screen.dart
│   │   │   ├── government_login_screen.dart
│   │   │   ├── government_screen.dart
│   │   │   ├── buyer_auth_screen.dart
│   │   │   ├── buyer_login_screen.dart
│   │   │   ├── buyer_register_screen.dart
│   │   │   ├── buyer_dashboard_screen.dart
│   │   │   ├── browse_equipment_screen.dart
│   │   │   │
│   │   │   └── ml/ ⭐ NEW FOLDER
│   │   │       ├── ml_dashboard_screen.dart           ← ML features hub
│   │   │       ├── crop_recommendation_screen.dart    ← AI crop suggestions
│   │   │       ├── yield_prediction_screen.dart       ← Yield forecasts
│   │   │       ├── commodity_analysis_screen.dart     ← Market analysis
│   │   │       ├── millet_registration_screen.dart    ← Register plantings ⭐
│   │   │       └── millet_tracking_screen.dart        ← Track plantings ⭐
│   │   │
│   │   └── widgets/                   ← Reusable UI components
│   │
│   ├── assets/                        ← Images, fonts, etc.
│   │
│   ├── android/                       ← Android configuration
│   │   ├── app/
│   │   │   ├── build.gradle.kts
│   │   │   └── src/
│   │   ├── gradle/
│   │   ├── build.gradle.kts
│   │   └── settings.gradle.kts
│   │
│   ├── ios/                           ← iOS configuration
│   │   ├── Runner/
│   │   ├── Runner.xcodeproj/
│   │   ├── Runner.xcworkspace/
│   │   ├── Podfile
│   │   └── Flutter/
│   │
│   ├── web/                           ← Web support
│   │   ├── index.html
│   │   ├── manifest.json
│   │   └── icons/
│   │
│   ├── linux/                         ← Linux support
│   │   ├── CMakeLists.txt
│   │   ├── flutter/
│   │   └── runner/
│   │
│   ├── windows/                       ← Windows support
│   │   ├── CMakeLists.txt
│   │   ├── flutter/
│   │   └── runner/
│   │
│   ├── test/
│   │   └── widget_test.dart
│   │
│   ├── build/                         ← Build output (auto-created)
│   │   └── app/
│   │       ├── outputs/
│   │       └── intermediates/
│   │
│   └── README.md
│
└── 📖 Documentation Files
    ├── DEVICE_SETUP_GUIDE.md
    ├── DEPLOYMENT_CHECKLIST.md
    ├── QUICK_START.md
    └── setup_device.sh
```

---

## New Components (⭐)

### Backend ML Features
- **`Backend/routes/millet_routes.py`**: Millet registration & overproduction calculation
- **Database Collections**:
  - `millet_plantings`: Stores farmer millet registrations
  - `oversupply_predictions`: Overproduction risk data
  - `demand_predictions`: Market demand forecasts
  - `production_predictions`: Production forecasts

### Frontend ML Features
- **Services**:
  - `ml_service.dart`: Handles ML backend API calls
  - `millet_service.dart`: Handles millet-specific API calls
  
- **Screens** (in `lib/screens/ml/`):
  - `ml_dashboard_screen.dart`: Main ML feature hub
  - `crop_recommendation_screen.dart`: Get AI crop recommendations
  - `yield_prediction_screen.dart`: Predict crop yield
  - `commodity_analysis_screen.dart`: Market trend analysis
  - `millet_registration_screen.dart`: Register millet plantings ⭐
  - `millet_tracking_screen.dart`: View & track plantings ⭐

### Configuration Files
- `.env` files for API URLs
- `setup_device.sh` for automated setup

---

## Data Flow Architecture

```
Physical Device (iOS/Android)
        │
        └─── Flutter Frontend App
             ├─ ML Dashboard
             ├─ Crop Recommendation ─── API Call ──┐
             ├─ Yield Prediction ───── API Call ──┤
             ├─ Commodity Analysis ─── API Call ──┤
             ├─ Millet Registration ── API Call ──┤
             └─ Millet Tracking ────── API Call ──┤
                                                  │
                        ┌─────────────────────────┘
                        │
                        ▼
            Backend (Flask + FastAPI)
            ├─ API Server (Port 5001)
            │  ├─ /api/auth/* (Authentication)
            │  ├─ /api/millet/* (Millet Management) ⭐
            │  ├─ /api/crop/* (Crop Management)
            │  └─ ...
            │
            └─ ML Server (Port 5002)
               ├─ /predict-suitable-crop
               ├─ /predict-yield
               ├─ /commodity-data
               └─ /check-suitability
                        │
                        ▼
                    MongoDB
                    ├─ farmers
                    ├─ millet_plantings ⭐
                    ├─ crops
                    └─ ...
```

---

## API Endpoints

### Millet Endpoints (⭐ NEW)
```
POST   /api/millet/register-planting      Register new millet planting
GET    /api/millet/my-plantings           Get farmer's plantings
POST   /api/millet/calculate-overproduction-risk  Calculate risk
GET    /api/millet/state-overproduction-status/:state/:millet  Get state status
PUT    /api/millet/update-planting/:id    Update planting status
```

### ML Endpoints
```
GET    /predict-suitable-crop             Get crop recommendation
GET    /predict-yield                     Predict yield
GET    /commodity-data                    Get commodity analysis
GET    /check-suitability                 Check crop suitability
```

---

## Key Technologies

| Layer | Technology | Port |
|-------|-----------|------|
| Frontend | Flutter (Dart) | Device |
| Backend | Flask (Python) | 5001 |
| ML Backend | FastAPI (Python) | 5002 |
| Database | MongoDB | 27017 |
| Auth | JWT Tokens | - |
| File Storage | Local FS | `/uploads/` |

---

## Development Commands

```bash
# Backend
cd Backend
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
python app.py

# ML Backend
cd ml\ backend
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
python main.py

# Frontend
cd frontend
flutter pub get
flutter devices
flutter run

# Setup (One-time)
bash setup_device.sh
```

---

## File Size Reference

| Component | Est. Size | Note |
|-----------|-----------|------|
| Backend | ~50 MB | With venv |
| ML Backend | ~200 MB | With ML libraries |
| Frontend | ~100 MB | With build cache |
| MongoDB | ~100 MB | Initial database |
| **Total** | **~450 MB** | All components |

---

## What's Included

✅ **Core Features**:
- Farmer authentication & registration
- Crop management & advisory
- Government officer dashboard
- Buyer marketplace
- Equipment management
- Warehouse operations
- Subsidy management

✅ **ML Features** (NEW):
- Crop recommendation engine
- Yield prediction model
- Commodity market analysis
- Millet planting registration
- Overproduction risk calculation
- Real-time risk tracking

✅ **Infrastructure**:
- MongoDB database
- JWT authentication
- Image upload handling
- API rate limiting
- Error handling & logging
- CORS support

---

## Next Steps After Setup

1. ✅ Run setup script
2. ✅ Start all services (MongoDB, Backend, ML, Flutter)
3. ✅ Test on physical device
4. ✅ Explore features
5. ✅ Make customizations
6. ✅ Build for production

See **QUICK_START.md** for immediate deployment!
