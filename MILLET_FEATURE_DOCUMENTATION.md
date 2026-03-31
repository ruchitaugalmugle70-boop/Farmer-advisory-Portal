# Millet Planting Registration & Overproduction Risk Tracking

## Overview
This feature allows farmers to register their millet plantings with live photos and automatically calculates overproduction risk based on various factors including registered plantings, historical production data, and market demand forecasts.

## Features

### 1. **Register Millet Planting** (`millet_registration_screen.dart`)
Farmers can register millet plantings with the following details:
- **Millet Name**: Type of millet (Pearl Millet, Finger Millet, etc.)
- **Variety**: Specific variety code (HB 3, Raj 171, etc.)
- **Live Photo**: Capture a real-time photo of the planting
- **Plot Area**: Area planted in acres
- **Expected Harvest Date**: Estimated harvest date (YYYY-MM-DD format)

All data is saved to MongoDB with the photo uploaded to the server.

### 2. **Track Plantings** (`millet_tracking_screen.dart`)
Farmers can view all their registered plantings with:
- Planting details (date, variety, plot area)
- Current planting status (planted, growing, harvested, processed)
- **Real-time Overproduction Risk Analysis**:
  - Risk Level: LOW, MEDIUM, HIGH, or UNKNOWN
  - Estimated Production vs Predicted Demand
  - Risk Ratio calculation
  - AI-powered recommendations

### 3. **Overproduction Risk Calculation**
The backend automatically calculates overproduction risk using:
- **Total area planted** for the specific millet
- **Historical production data** from CSV files
- **Market demand forecasts**
- **Risk formula**: Production ÷ Demand
  - **LOW**: Ratio < 0.8 (Under-supply, good opportunity)
  - **MEDIUM**: Ratio 0.8-1.2 (Balanced supply)
  - **HIGH**: Ratio > 1.2 (Over-supply risk)

## Backend Implementation

### API Endpoints

#### 1. Register Millet Planting
```
POST /api/millet/register-planting
Authorization: Bearer {token}

Form Data:
- millet_name: string (required)
- millet_variety: string (required)
- expected_harvest_date: string (required, YYYY-MM-DD)
- plot_area: float (required, acres)
- planting_photo: file (required, image)

Response:
{
  "status": "success",
  "message": "Millet planting registered successfully",
  "planting_id": "60d5ec49c1234567890abcde",
  "photo_path": "millet_planting/60d5ec49c1234567890abcde_photo.jpg"
}
```

#### 2. Get Farmer's Plantings
```
GET /api/millet/my-plantings
Authorization: Bearer {token}

Response:
{
  "status": "success",
  "plantings": [
    {
      "_id": "60d5ec49c1234567890abcde",
      "millet_name": "Pearl Millet",
      "millet_variety": "HB 3",
      "expected_harvest_date": "2024-12-01T00:00:00Z",
      "plot_area": 2.5,
      "planting_date": "2024-06-15T10:30:00Z",
      "photo_path": "millet_planting/...",
      "status": "growing"
    }
  ],
  "total": 1
}
```

#### 3. Calculate Overproduction Risk
```
POST /api/millet/calculate-overproduction-risk
Authorization: Bearer {token}
Content-Type: application/json

Body:
{
  "state": "Maharashtra",
  "millet_name": "Pearl Millet"
}

Response:
{
  "status": "success",
  "risk_level": "LOW",
  "risk_ratio": 0.75,
  "estimated_production_tons": 1.8,
  "predicted_demand_tons": 2.4,
  "total_area_planted": 2.5,
  "plantings_count": 1,
  "recommendation": "Good to plant! Low risk of overproduction. Expect stable prices."
}
```

#### 4. Update Planting Status
```
PUT /api/millet/update-planting/{planting_id}
Authorization: Bearer {token}
Content-Type: application/json

Body:
{
  "status": "harvested" // planted, growing, harvested, processed
}

Response:
{
  "status": "success",
  "message": "Planting status updated to harvested"
}
```

## Database Schema

### MongoDB Collection: `millet_plantings`
```javascript
{
  _id: ObjectId,
  farmer_id: ObjectId,
  millet_name: String,
  millet_variety: String,
  expected_harvest_date: Date,
  plot_area: Float,
  planting_date: Date,
  photo_path: String,
  status: String, // planted, growing, harvested, processed
  created_at: Date,
  updated_at: Date
}
```

## Flutter Implementation

### Service: `MilletService`
Handles all API communication:
```dart
// Register planting
await milletService.registerMilletPlanting(
  token: authToken,
  milletName: 'Pearl Millet',
  milletVariety: 'HB 3',
  expectedHarvestDate: '2024-12-01',
  plotArea: 2.5,
  plantingPhoto: xFile,
);

// Get plantings
List<Map> plantings = await milletService.getMyPlantings(token: authToken);

// Calculate risk
Map risk = await milletService.calculateOverproductionRisk(
  token: authToken,
  state: 'Maharashtra',
  milletName: 'Pearl Millet',
);

// Update status
await milletService.updatePlantingStatus(
  token: authToken,
  plantingId: 'id',
  status: 'growing',
);
```

### UI Screens

**MilletRegistrationScreen**
- Photo capture with camera
- Form inputs for millet details
- Validation and error handling
- Success confirmation with planting ID

**MilletTrackingScreen**
- List view of all plantings
- Risk level badges (color-coded)
- Detailed overproduction analysis
- Recommendations based on risk level

## Workflow

1. **Farmer checks commodity analysis** → Sees low risk for Pearl Millet
2. **Farmer registers planting** → Takes photo, enters details, selects harvest date
3. **System saves data** → MongoDB stores planting record + photo
4. **Backend calculates risk** → Compares planted area against market data
5. **Farmer tracks progress** → Views all plantings with real-time risk analysis
6. **Farmer updates status** → Marks planting as growing, harvested, etc.

## Key Configuration

### File Locations
- Backend Route: `/Backend/routes/millet_routes.py`
- Upload Folder: `/Backend/uploads/millet_planting/`
- Flutter Service: `/frontend/lib/services/millet_service.dart`
- Registration Screen: `/frontend/lib/screens/ml/millet_registration_screen.dart`
- Tracking Screen: `/frontend/lib/screens/ml/millet_tracking_screen.dart`

### Environment Variables (.env)
```
API_BASE_URL=http://192.168.1.110:5001
ML_BACKEND_URL=http://192.168.1.110:5002
```

## Data Flow Diagram

```
Farmer App
    ↓
[Take Photo] → [Enter Details] → [Register Button]
    ↓
API: POST /api/millet/register-planting
    ↓
Backend
    ├→ Save to MongoDB
    ├→ Upload Photo
    └→ Return Planting ID
    ↓
Farmer Views Plantings
    ↓
API: GET /api/millet/my-plantings
    ↓
For each planting:
    └→ API: POST /calculate-overproduction-risk
        ├→ Query MongoDB (millet_plantings)
        ├→ Check production forecasts
        ├→ Check demand forecasts
        ├→ Calculate risk ratio
        └→ Return risk level + recommendation
    ↓
Display Risk Analysis in UI
```

## Risk Calculation Algorithm

```python
# Get all plantings for a millet
total_area_planted = sum(planting.plot_area for all plantings)

# Estimate production (default 800 kg/acre for millet)
estimated_production = total_area_planted * 800 kg/acre + base_production

# Get market data
predicted_demand = forecast_demand(state, millet)

# Calculate risk
risk_ratio = estimated_production / predicted_demand

# Determine risk level
if risk_ratio < 0.8: risk_level = "LOW" (opportunity)
elif risk_ratio < 1.2: risk_level = "MEDIUM" (balanced)
else: risk_level = "HIGH" (over-supply)

# Generate recommendation
recommendation = get_recommendation(risk_level)
```

## Integration Points

### With ML Backend (/ml backend/)
- Uses commodity analysis data for demand/production forecasts
- Can integrate with `predict_suitable_crop` for variety recommendations

### With Main Backend
- Authentication via JWT tokens
- User management via farmer_id
- Photo upload to `/uploads/millet_planting/`
- MongoDB integration for data persistence

## Future Enhancements

1. **Real-time Price Updates** - Show market prices for different risk levels
2. **Pest & Disease Alerts** - Notify farmers about threats based on growth stage
3. **Yield Benchmarking** - Compare actual vs predicted yield
4. **Historical Analysis** - Show past planting outcomes and profitability
5. **Export Reports** - Generate PDF reports for bank loans
6. **Multi-season Tracking** - Track plantings across seasons
7. **Weather Integration** - Real-time weather alerts during planting cycle
8. **Harvest Prediction** - Estimate harvest date and quantity dynamically

## Testing

### Manual Testing Checklist
- [ ] Register millet planting with photo
- [ ] Verify photo is saved correctly
- [ ] Check MongoDB document creation
- [ ] View registered planting in tracking screen
- [ ] Verify risk calculation is correct
- [ ] Update planting status and confirm
- [ ] Test with different states/millets
- [ ] Verify error messages display correctly
- [ ] Test with offline connectivity handling

### Sample Test Data
```
Farmer: John (ID: 60d5ec49c1234567890abc00)
State: Maharashtra
Millet 1: Pearl Millet, HB 3, 2.5 acres, Low Risk
Millet 2: Finger Millet, RFL 81-1, 1.5 acres, Medium Risk
```

## Support & Maintenance

For issues or enhancements:
1. Check error messages in console
2. Verify MongoDB connection
3. Ensure proper JWT token in requests
4. Check file permissions for uploads folder
5. Validate date format (YYYY-MM-DD)
