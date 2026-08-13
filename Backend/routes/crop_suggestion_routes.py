
from flask import Blueprint, request, jsonify, current_app
import os
import pickle
import pandas as pd
import numpy as np

suggestion_bp = Blueprint("crop_suggestion", __name__)

# Load model and data
BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ml_backend_path = os.path.join(BASE, "..", "ml backend")
model_path = os.path.join(ml_backend_path, "national_crop_suggestions_model.pkl")

print(f"[CROP_SUGGESTION] Loading model from: {model_path}")
print(f"[CROP_SUGGESTION] Path exists: {os.path.exists(model_path)}")

model_data = None
if os.path.exists(model_path):
    try:
        with open(model_path, "rb") as f:
            model_data = pickle.load(f)
        print(f"[CROP_SUGGESTION] ✅ Model loaded successfully!")
        print(f"[CROP_SUGGESTION] States: {len(model_data['le_state'].classes_)}")
    except Exception as e:
        print(f"[CROP_SUGGESTION] ❌ Error loading model: {e}")
else:
    print(f"[CROP_SUGGESTION] ⚠️ WARNING: crop_suggestions_model.pkl not found at {model_path}")

# =====================================================
# SUGGEST ALTERNATIVE CROPS
# =====================================================
@suggestion_bp.route("/suggest-alternatives", methods=["GET"])
def suggest_alternatives():
    """
    Suggest alternative millets when current crop has HIGH risk
    
    Query params:
    - state: State name (required)
    - commodity: Current crop name (required)
    - season: Planting season (required)
    - risk_level: Current risk level (optional - defaults to HIGH)
    """
    try:
        state = request.args.get("state", "").strip()
        commodity = request.args.get("commodity", "").strip()
        season = request.args.get("season", "").strip()
        risk_level = request.args.get("risk_level", "HIGH").strip().upper()
        
        # New weather parameters
        temperature = float(request.args.get("temperature", 25.0))
        rainfall = float(request.args.get("rainfall", 500.0))
        humidity = float(request.args.get("humidity", 60.0))
        
        if not state or not commodity or not season:
            return jsonify({
                "error": "state, commodity, and season are required"
            }), 400
        
        # Only suggest if risk is HIGH
        if risk_level != "HIGH":
            return jsonify({
                "suggestions": [],
                "message": f"Risk level is {risk_level}, no suggestions needed",
                "current_risk": risk_level
            }), 200
        
        # Check if model is available
        if model_data is None:
            return jsonify({
                "error": "ML model not available",
                "suggestions": []
            }), 500
        
        model = model_data['model']
        le_state = model_data['le_state']
        le_season = model_data['le_season']
        le_current = model_data['le_current']
        le_suggested = model_data['le_suggested']
        risk_df = model_data['risk_df']
        
        # Validate inputs
        valid_states = set(le_state.classes_)
        valid_seasons = set(le_season.classes_)
        valid_commodities = set(le_current.classes_)
        
        # Normalize inputs against training data classes (case-insensitive & alias/substring mapping)
        matched_state = next((s for s in valid_states if s.lower() == state.lower()), None)
        if matched_state:
            state = matched_state
            
        matched_season = next((s for s in valid_seasons if s.lower() == season.lower()), None)
        if matched_season:
            season = matched_season

        matched_commodity = next((c for c in valid_commodities if c.lower() == commodity.lower() or c.lower() in commodity.lower() or commodity.lower() in c.lower()), None)
        if matched_commodity:
            commodity = matched_commodity
        
        if state not in valid_states:
            return jsonify({
                "error": f"State '{state}' not in training data",
                "suggestions": []
            }), 400
        
        if season not in valid_seasons:
            return jsonify({
                "error": f"Season '{season}' not in training data",
                "suggestions": []
            }), 400
        
        if commodity not in valid_commodities:
            return jsonify({
                "error": f"Commodity '{commodity}' not in training data",
                "suggestions": []
            }), 400
        
        # Query risk_df directly instead of using the ML model classifier
        alternatives_df = risk_df[
            (risk_df['state'] == state) &
            (risk_df['season'] == season) &
            (risk_df['commodity'] != commodity) &
            (risk_df['risk'].isin(['LOW', 'MEDIUM']))
        ]
        
        # If no LOW/MEDIUM alternatives are found, relax the constraint to include any alternative commodity
        if alternatives_df.empty:
            alternatives_df = risk_df[
                (risk_df['state'] == state) &
                (risk_df['season'] == season) &
                (risk_df['commodity'] != commodity)
            ]
            
        suggestions = alternatives_df['commodity'].unique()
        
        try:
            db = current_app.db
        except Exception:
            db = None
            
        # Get risk levels for suggestions
        suggestions_with_risk = []
        
        for suggestion in suggestions:
            if suggestion == commodity:  # Skip current commodity
                continue
            
            risk_row = risk_df[
                (risk_df['state'] == state) &
                (risk_df['season'] == season) &
                (risk_df['commodity'] == suggestion)
            ]
            
            if not risk_row.empty:
                # Get live registered farmers count for this suggestion
                registered_count = 0
                try:
                    if hasattr(current_app, 'db') and current_app.db is not None:
                        registered_count = current_app.db.millet_plantings.count_documents({
                            "millet_type.name": {"$regex": suggestion, "$options": "i"},
                            "state": {"$regex": state, "$options": "i"} 
                        })
                except Exception:
                    pass
                    
                risk_info = {
                    "commodity": suggestion,
                    "risk_level": risk_row.iloc[0]['risk'],
                    "production_tons": round(risk_row.iloc[0]['production'], 2),
                    "demand_tons": round(risk_row.iloc[0]['demand'], 2),
                    "ratio": round(risk_row.iloc[0]['ratio'], 2),
                    "registered_farmers": registered_count
                }
                suggestions_with_risk.append(risk_info)
        
        # Sort by risk level (LOW first, then MEDIUM, then HIGH)
        risk_order = {'LOW': 0, 'MEDIUM': 1, 'HIGH': 2}
        suggestions_with_risk.sort(
            key=lambda x: risk_order.get(x['risk_level'], 99)
        )
        
        return jsonify({
            "state": state,
            "current_commodity": commodity,
            "current_season": season,
            "current_risk": risk_level,
            "weather_context": {
                "temperature": temperature,
                "rainfall": rainfall,
                "humidity": humidity
            },
            "message": f"⚠️ HIGH risk detected! Try these alternatives instead:",
            "suggestions": suggestions_with_risk[:3],  # Top 3 suggestions per requirement
            "total_alternatives": len(suggestions_with_risk)
        }), 200
    
    except Exception as e:
        return jsonify({"error": str(e)}), 500


# =====================================================
# GET ALL AVAILABLE CROPS FOR A STATE + SEASON
# =====================================================
@suggestion_bp.route("/available-crops", methods=["GET"])
def available_crops():
    """
    Get all available low/medium risk crops for a state and season
    
    Query params:
    - state: State name (required)
    - season: Planting season (required)
    """
    try:
        state = request.args.get("state", "").strip()
        season = request.args.get("season", "").strip()
        
        if not state or not season:
            return jsonify({"error": "state and season are required"}), 400
        
        if model_data is None:
            return jsonify({"error": "ML model not available"}), 500
        
        le_state = model_data['le_state']
        le_season = model_data['le_season']
        valid_states = set(le_state.classes_)
        valid_seasons = set(le_season.classes_)
        
        matched_state = next((s for s in valid_states if s.lower() == state.lower()), None)
        if matched_state:
            state = matched_state
            
        matched_season = next((s for s in valid_seasons if s.lower() == season.lower()), None)
        if matched_season:
            season = matched_season
            
        risk_df = model_data['risk_df']
        
        # Get all crops with LOW or MEDIUM risk
        low_med_crops = risk_df[
            (risk_df['state'] == state) &
            (risk_df['season'] == season) &
            (risk_df['risk'].isin(['LOW', 'MEDIUM']))
        ]
        
        if low_med_crops.empty:
            return jsonify({
                "state": state,
                "season": season,
                "crops": [],
                "message": "No low/medium risk crops available"
            }), 200
        
        crops_list = []
        for _, row in low_med_crops.iterrows():
            crops_list.append({
                "commodity": row['commodity'],
                "risk_level": row['risk'],
                "production_tons": round(row['production'], 2),
                "demand_tons": round(row['demand'], 2),
                "ratio": round(row['ratio'], 2)
            })
        
        # Sort by risk and ratio
        crops_list.sort(
            key=lambda x: (
                {'LOW': 0, 'MEDIUM': 1, 'HIGH': 2}.get(x['risk_level'], 99),
                x['ratio']
            )
        )
        
        return jsonify({
            "state": state,
            "season": season,
            "crops": crops_list,
            "total": len(crops_list)
        }), 200
    
    except Exception as e:
        return jsonify({"error": str(e)}), 500
