# Millet Advisory Portal 🌾

A comprehensive, AI-powered advisory system for farmers to manage risk, increase profitability, and streamline government subsidy applications.

## 🚀 Key Features

- **AI Production Risk Engine**: Real-time analysis of surplus/production based on live farmer registration data and local state metrics.
- **Proactive Crop Suggestions**: Suggests alternative crops based on environmental suitability (FastAPI + Random Forest) when production risk is detected.
- **Subsidy Management System**: Complete end-to-end flow for farmers to apply for subsidies with live document capture and government review dashboard.
- **Millet Marketplace & Tracking**: Localized millet variety registration and tracking with photo evidence of planting.
- **Multi-Role Dashboards**: Dedicated experiences for Farmers and Government Officials.

## 🛠️ Technology Stack

- **Frontend**: Flutter (Cross-platform Mobile)
- **Primary Backend**: Flask (Python) + MongoDB
- **ML Microservice**: FastAPI (Python) + Scikit-Learn
- **Weather Services**: OpenWeatherMap API Integration

## 📥 Installation & Setup

### 1. Requirements
- Flutter SDK (latest stable)
- Python 3.9+
- MongoDB (Running locally or via Atlas)

### 2. Backend Setup
```bash
cd Backend
pip install -r requirements.txt
python3 app.py
```

### 3. ML Backend Setup
```bash
cd "ml backend"
pip install -r requirements.txt
python3 main.py
```

### 4. Frontend Setup
```bash
cd frontend
flutter pub get
flutter run
```

## 📬 GitHub Setup Guide

1. Create a **New Repository** on GitHub.
2. Open your terminal in this project folder.
3. Run the following commands:
   ```bash
   git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPO_NAME.git
   git branch -M main
   git push -u origin main
   ```
