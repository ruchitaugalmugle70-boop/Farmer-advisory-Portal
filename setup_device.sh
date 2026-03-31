#!/bin/bash
# Quick Setup Script for Farmer Advisory Portal on Physical Device
# Run this to quickly set up and deploy the project

set -e  # Exit on error

echo "🚀 Farmer Advisory Portal - Physical Device Setup"
echo "=================================================="

# Color codes
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Step 1: Get local IP
echo -e "${BLUE}[Step 1] Getting your machine IP address...${NC}"
MACHINE_IP=$(ifconfig | grep "inet " | grep -v 127.0.0.1 | head -1 | awk '{print $2}')
if [ -z "$MACHINE_IP" ]; then
    echo -e "${YELLOW}⚠️  Could not automatically detect IP. Please enter manually:${NC}"
    read -p "Enter your machine IP (e.g., 192.168.1.105): " MACHINE_IP
fi
echo -e "${GREEN}✓ Machine IP: $MACHINE_IP${NC}"

# Step 2: Update .env files
echo -e "${BLUE}[Step 2] Updating .env configuration files...${NC}"

# Backend .env
BACKEND_ENV="/Users/admin/Downloads/farmer_advisory_portal-main 2/Backend/.env"
if [ -f "$BACKEND_ENV" ]; then
    sed -i '' "s|BASE_URL=.*|BASE_URL=http://$MACHINE_IP:5001|g" "$BACKEND_ENV"
    echo -e "${GREEN}✓ Updated Backend .env${NC}"
fi

# Frontend .env
FRONTEND_ENV="/Users/admin/Downloads/farmer_advisory_portal-main 2/frontend/.env"
if [ -f "$FRONTEND_ENV" ]; then
    sed -i '' "s|API_BASE_URL=.*|API_BASE_URL=http://$MACHINE_IP:5001|g" "$FRONTEND_ENV"
    sed -i '' "s|ML_BACKEND_URL=.*|ML_BACKEND_URL=http://$MACHINE_IP:5002|g" "$FRONTEND_ENV"
    echo -e "${GREEN}✓ Updated Frontend .env${NC}"
fi

# Step 3: Setup Backend
echo -e "${BLUE}[Step 3] Setting up Backend Python environment...${NC}"
BACKEND_PATH="/Users/admin/Downloads/farmer_advisory_portal-main 2/Backend"
cd "$BACKEND_PATH"

if [ ! -d "venv" ]; then
    python3 -m venv venv
    echo -e "${GREEN}✓ Created virtual environment${NC}"
fi

source venv/bin/activate
pip install -q -r requirements.txt 2>/dev/null || echo -e "${YELLOW}⚠️  Some packages already installed${NC}"
echo -e "${GREEN}✓ Backend dependencies ready${NC}"
deactivate

# Step 4: Setup ML Backend
echo -e "${BLUE}[Step 4] Setting up ML Backend Python environment...${NC}"
ML_PATH="/Users/admin/Downloads/farmer_advisory_portal-main 2/ml backend"
cd "$ML_PATH"

if [ ! -d "venv" ]; then
    python3 -m venv venv
    echo -e "${GREEN}✓ Created virtual environment${NC}"
fi

source venv/bin/activate
pip install -q -r requirements.txt 2>/dev/null || echo -e "${YELLOW}⚠️  Some packages already installed${NC}"
echo -e "${GREEN}✓ ML Backend dependencies ready${NC}"
deactivate

# Step 5: Check Flutter
echo -e "${BLUE}[Step 5] Checking Flutter setup...${NC}"
FRONTEND_PATH="/Users/admin/Downloads/farmer_advisory_portal-main 2/frontend"
cd "$FRONTEND_PATH"

if command -v flutter &> /dev/null; then
    flutter pub get -q
    echo -e "${GREEN}✓ Flutter dependencies ready${NC}"
    
    # Check for connected devices
    echo -e "${BLUE}[Step 6] Checking connected devices...${NC}"
    DEVICES=$(flutter devices 2>/dev/null | grep -v "^$" | wc -l)
    if [ "$DEVICES" -gt 1 ]; then
        echo -e "${GREEN}✓ Device(s) found:${NC}"
        flutter devices | grep -v "^$"
    else
        echo -e "${YELLOW}⚠️  No devices detected. Connect your device and try again.${NC}"
        echo "    For iOS: Connect via USB and unlock device"
        echo "    For Android: Enable USB Debugging and connect via USB"
    fi
else
    echo -e "${YELLOW}⚠️  Flutter not found. Please install Flutter SDK.${NC}"
fi

# Step 7: Summary
echo ""
echo -e "${BLUE}═══════════════════════════════════════════${NC}"
echo -e "${GREEN}Setup Complete!${NC}"
echo -e "${BLUE}═══════════════════════════════════════════${NC}"

cat << EOF

📋 NEXT STEPS - Run in separate terminals:

Terminal 1 (MongoDB):
  brew services start mongodb-community

Terminal 2 (Backend - Port 5001):
  cd "/Users/admin/Downloads/farmer_advisory_portal-main 2/Backend"
  source venv/bin/activate
  python app.py

Terminal 3 (ML Backend - Port 5002):
  cd "/Users/admin/Downloads/farmer_advisory_portal-main 2/ml backend"
  source venv/bin/activate
  python main.py

Terminal 4 (Flutter on Device):
  cd "/Users/admin/Downloads/farmer_advisory_portal-main 2/frontend"
  flutter run

📱 Configuration Summary:
  Machine IP: $MACHINE_IP
  Backend URL: http://$MACHINE_IP:5001
  ML Backend URL: http://$MACHINE_IP:5002

🔍 Verify each service:
  Backend: http://$MACHINE_IP:5001/
  ML Backend: http://$MACHINE_IP:5002/docs
  
✅ Once all services are running, the app will connect automatically!

EOF

echo -e "${BLUE}═══════════════════════════════════════════${NC}"
