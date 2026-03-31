"""
FastAPI – Commodity Data API
"""

from fastapi import FastAPI, Query
from fastapi.responses import JSONResponse
import pandas as pd
import os
import numpy as np
import pickle
from sklearn.linear_model import LinearRegression

# ==================================================
# BASE PATH (FIXED)
# ==================================================
BASE = os.path.dirname(os.path.abspath(__file__))

# ==================================================
# LOAD ML MODEL (SAFE)
# ==================================================
model_path = os.path.join(BASE, "crop_model.pkl")

crop_model = None
if os.path.exists(model_path):
    with open(model_path, "rb") as f:
        crop_model = pickle.load(f)
else:
    print("⚠️ crop_model.pkl not found, suitability model disabled")

nat_model_path = os.path.join(BASE, "national_crop_suggestions_model.pkl")
nat_model_data = None
if os.path.exists(nat_model_path):
    with open(nat_model_path, "rb") as f:
        nat_model_data = pickle.load(f)
else:
    print("⚠️ national_crop_suggestions_model.pkl not found")

# ==================================================
# FASTAPI INIT
# ==================================================
app = FastAPI(title="Commodity Data API", version="2.0")

# ==================================================
# SIMPLE YIELD MODEL (ML)
# ==================================================
X = np.array([
    [30, 60, 70],
    [28, 80, 75],
    [32, 40, 60],
    [25, 90, 85]
])

y = np.array([800, 900, 700, 950])

model = LinearRegression()
model.fit(X, y)

# ==================================================
# LOAD CSV DATA
# ==================================================
oversupply_df = pd.read_csv(os.path.join(BASE, "oversupply_realtime_predictions.csv"))
production_df = pd.read_csv(os.path.join(BASE, "production.csv"))
demand_df = pd.read_csv(os.path.join(BASE, "demaind_prediction.csv"))

# ==================================================
# COMMODITY ALIASES
# ==================================================
COMMODITY_ALIASES = {
    "bajra": ["bajra", "pearl millet"],
    "jowar": ["jowar", "sorghum"],
    "ragi": ["ragi", "finger millet"],
    "kodo": ["kodo", "kodo millet"],
    "kutki": ["kutki", "little millet"],
    "barnyard": ["barnyard", "barnyard millet"],
    "browntop": ["browntop", "browntop millet"],
    "maize": ["maize", "corn"],
    "rice": ["rice", "paddy"],
    "wheat": ["wheat"],
    "millets": ["millets", "combined"],
}

# ==================================================
# HELPER FUNCTIONS
# ==================================================
def get_aliases(commodity: str):
    key = commodity.strip().lower()

    for canon, aliases in COMMODITY_ALIASES.items():
        if key == canon or key in aliases:
            return list(set([key] + aliases))

    return [key]


def match_any(series: pd.Series, terms: list):
    mask = pd.Series(False, index=series.index)

    for term in terms:
        mask |= series.str.lower().str.contains(term, na=False)

    return mask

# ==================================================
# MAIN API (DEMAND + PRODUCTION)
# ==================================================
@app.get("/commodity-data")
def get_commodity_data(
        state: str = Query(...),
        commodity: str = Query(...),
        acres: float = Query(1),
        harvest_date: str = Query(None),
        season: str = Query(None)
):

    aliases = get_aliases(commodity)

    # Try to find demand data for the commodity
    d_rows = demand_df[
        match_any(demand_df["state"], [state.lower()]) &
        match_any(demand_df["commodity"], aliases)
    ]

    # If not found and it's a millet, try "Millets (Combined)"
    if d_rows.empty and any(alias in ["ragi", "kodo", "kutki", "barnyard", "browntop", "millets"] for alias in aliases):
        d_rows = demand_df[
            match_any(demand_df["state"], [state.lower()]) &
            match_any(demand_df["commodity"], ["bajra"])  # Use Bajra as proxy for general millet demand
        ]

    # Try to find production data for the commodity
    p_rows = production_df[
        match_any(production_df["state"], [state.lower()]) &
        match_any(production_df["crop"], aliases)
    ]

    # If not found and it's a millet, try "Millets (Combined)"
    if p_rows.empty and any(alias in ["ragi", "kodo", "kutki", "barnyard", "browntop", "millets"] for alias in aliases):
        p_rows = production_df[
            match_any(production_df["state"], [state.lower()]) &
            match_any(production_df["crop"], ["Millets (Combined)"])
        ]

    o_rows = oversupply_df[
        match_any(oversupply_df["crop"], aliases)
    ]

    demand_value = d_rows.iloc[0]["predicted_demand_tons"] if not d_rows.empty else 0

    production_value = 0
    if not p_rows.empty:
        base = p_rows.iloc[0]["predicted_production_tons"]
        production_value = base * acres

    oversupply_value = o_rows.iloc[0]["oversupply_risk_label"] if not o_rows.empty else None

    risk_level = "UNKNOWN"
    if demand_value > 0:
        ratio = production_value / demand_value

        if ratio < 0.8:
            risk_level = "LOW"
        elif ratio < 1.2:
            risk_level = "MEDIUM"
        else:
            risk_level = "HIGH"

    return JSONResponse(content={
        "state": state,
        "commodity": commodity,
        "predicted_demand_tons": demand_value,
        "predicted_production_tons": production_value,
        "oversupply_label": oversupply_value,
        "risk_level": risk_level
    })

# ==================================================
# YIELD PREDICTION (ML)
# ==================================================
@app.get("/predict-yield")
def predict_yield(temperature: float, rainfall: float, humidity: float):

    prediction = model.predict([[temperature, rainfall, humidity]])

    return {
        "predicted_yield_kg_per_acre": float(prediction[0])
    }

# ==================================================
# CROP SUITABILITY (REAL ML MODEL)
# ==================================================
@app.get("/predict-suitable-crop")
def predict_suitable_crop(
    temperature: float,
    humidity: float,
    rainfall: float,
    ph: float = 6.5,
    N: int = 50,
    P: int = 50,
    K: int = 50
):
    if crop_model is None:
        return {"error": "ML model not loaded"}

    # ✅ SAME order as training
    features = [[N, P, K, temperature, humidity, ph, rainfall]]

    prediction = crop_model.predict(features)

    return {
        "recommended_crop": str(prediction[0])
    }

# ==================================================
# WEATHER-BASED SUITABILITY CHECK (NO STATIC REGION)
# ==================================================
@app.get("/check-suitability")
def check_suitability(
    temperature: float,
    rainfall: float,
    humidity: float,
    crop: str
):

    crop = crop.lower()

    score = 0

    if 20 <= temperature <= 35:
        score += 1

    if rainfall > 40:
        score += 1

    if humidity > 50:
        score += 1

    # adaptive ML-style logic (not region hardcoding)
    if crop in ["rice", "paddy"] and rainfall < 40:
        score -= 2

    suitability = "SUITABLE" if score >= 2 else "NOT_SUITABLE"

    return {
        "crop": crop,
        "score": score,
        "suitability": suitability
    }

# ==================================================
# SUGGEST ALTERNATIVES (MIGRATED TO FASTAPI 5002)
# ==================================================
@app.get("/api/crop-suggestion/suggest-alternatives")
def suggest_alternatives(
    state: str = Query(...),
    commodity: str = Query(...),
    season: str = Query(...),
    risk_level: str = Query("HIGH"),
    temperature: float = Query(25.0),
    rainfall: float = Query(500.0),
    humidity: float = Query(60.0)
):
    state = state.strip()
    commodity = commodity.strip()
    season = season.strip()
    risk_level = risk_level.strip().upper()
    # Return suggestions for all risk levels — even LOW/MEDIUM farmers deserve proactive advice

    if nat_model_data is None:
        return JSONResponse(status_code=500, content={"error": "ML model not available", "suggestions": []})

    model = nat_model_data['model']
    le_state = nat_model_data['le_state']
    le_season = nat_model_data['le_season']
    le_current = nat_model_data['le_current']
    le_suggested = nat_model_data['le_suggested']
    risk_df = nat_model_data['risk_df']

    valid_states = set(le_state.classes_)
    valid_seasons = set(le_season.classes_)
    valid_commodities = set(le_current.classes_)

    # ── Normalize state matching (for trailing spaces or casing differences) ──
    matched_state = next(
        (s for s in valid_states if s.lower() == state.lower()), None
    )
    if matched_state:
        state = matched_state

    # ── Normalize commodity alias so any user input maps to exact model name ──

    # ── Normalize season capitalization ──
    season = season.strip().capitalize()

    if state not in valid_states:
        return JSONResponse(status_code=400, content={"error": f"State '{state}' not in training data", "valid_states": list(valid_states)[:5], "suggestions": []})
    if season not in valid_seasons:
        return JSONResponse(status_code=400, content={"error": f"Season '{season}' not in training data", "valid_seasons": list(valid_seasons), "suggestions": []})
    if commodity not in valid_commodities:
        return JSONResponse(status_code=400, content={"error": f"Commodity '{commodity}' not in training data", "valid_commodities": sorted(list(valid_commodities)), "suggestions": []})

    state_encoded = le_state.transform([state])[0]
    season_encoded = le_season.transform([season])[0]
    current_encoded = le_current.transform([commodity])[0]
    
    X_pred = np.array([[state_encoded, season_encoded, current_encoded, temperature, rainfall, humidity]])
    
    # Use predict_proba to get multiple suggestions
    probs = model.predict_proba(X_pred)[0]
    # Map probabilities to commodity names
    all_suggestions = []
    for idx, prob in enumerate(probs):
        crop_name = le_suggested.inverse_transform([idx])[0]
        if crop_name != commodity: # Don't suggest the current crop
            all_suggestions.append((crop_name, prob))
            
    # Sort by probability descending
    all_suggestions.sort(key=lambda x: x[1], reverse=True)
    top_suggestions = [s[0] for s in all_suggestions[:5]] # Take top 5 candidates
    
    suggestions_with_risk = []
    for suggestion in top_suggestions:
        risk_row = risk_df[
            (risk_df['state'] == state) &
            (risk_df['season'] == season) &
            (risk_df['commodity'] == suggestion)
        ]
        
        if not risk_row.empty:
            risk_info = {
                "commodity": suggestion,
                "risk_level": risk_row.iloc[0]['risk'],
                "production_tons": round(risk_row.iloc[0]['production'], 2),
                "demand_tons": round(risk_row.iloc[0]['demand'], 2),
                "ratio": round(risk_row.iloc[0]['ratio'], 2),
                "probability": round(float(next(p for s, p in all_suggestions if s == suggestion)), 4),
                "registered_farmers": 0
            }
            suggestions_with_risk.append(risk_info)
            
    # Re-sort suggestions by risk (LOW first)
    risk_order = {'LOW': 0, 'MEDIUM': 1, 'HIGH': 2}
    suggestions_with_risk.sort(key=lambda x: risk_order.get(x['risk_level'], 99))
    
    return {
        "state": state,
        "current_commodity": commodity,
        "current_season": season,
        "current_risk": risk_level,
        "weather_context": {
            "temperature": temperature,
            "rainfall": rainfall,
            "humidity": humidity
        },
        "message": f"Alternative suggestions for your region:",
        "suggestions": suggestions_with_risk[:3],
        "total_alternatives": len(suggestions_with_risk)
    }

# ==================================================
# RUN SERVER
# ==================================================
if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=5002, reload=True)
