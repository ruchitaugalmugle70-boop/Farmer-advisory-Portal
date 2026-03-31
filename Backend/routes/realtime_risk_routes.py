"""
Unified Real-time Risk Calculation using Farmer Registration Data
This automatically aggregates farmer registrations with baseline data
"""

from flask import Blueprint, request, jsonify, current_app
from datetime import datetime
import pandas as pd
import os

risk_bp = Blueprint("realtime_risk", __name__)

# =====================================================
# UNIFIED RISK CALCULATION (BASELINE + REAL FARMERS)
# =====================================================
@risk_bp.route("/calculate-risk", methods=["GET"])
def calculate_risk():
    """
    Single unified endpoint for risk calculation
    Automatically combines:
    1. Static ML baseline production/demand
    2. Real farmer registrations from database
    
    Query params:
    - state: State name (required)
    - commodity: Crop/millet name (required)
    - acres: Acres planted (optional - for personal calculation)
    - season: Planting season (optional: kharif, rabi, summer)
    - harvest_date: Expected harvest date YYYY-MM-DD (optional - filters farmers by date)
    """
    try:
        db = current_app.db
        
        state = request.args.get("state", "").strip()
        commodity = request.args.get("commodity", "").strip()
        acres = request.args.get("acres", "").strip()
        season = request.args.get("season", "").strip()
        harvest_date_str = request.args.get("harvest_date", "").strip()
        
        if not state or not commodity:
            return jsonify({"error": "state and commodity are required"}), 400
            
        # =====================================================
        # COMMODITY ALIAS MAPPER
        # =====================================================
        COMMODITY_ALIASES = {
            "bajra": ["bajra", "pearl millet"],
            "jowar": ["jowar", "sorghum"],
            "ragi": ["ragi", "finger millet"],
            "kodo": ["kodo", "kodo millet"],
            "kutki": ["kutki", "little millet"],
            "barnyard": ["barnyard", "barnyard millet"],
            "browntop": ["browntop", "browntop millet"],
            "proso": ["proso", "proso millet"],
            "foxtail": ["foxtail", "foxtail millet"],
            "rice": ["rice", "paddy"],
            "wheat": ["wheat"]
        }
        
        # Normalize incoming request
        request_key = commodity.lower()
        search_terms = [request_key]
        for standard, aliases in COMMODITY_ALIASES.items():
            if request_key == standard or request_key in aliases:
                search_terms = [standard] + aliases
                break
        
        # =====================================================
        # STEP 1: GET BASELINE DATA FROM ML CSVs
        # =====================================================
        base_path = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
        ml_backend_path = os.path.join(base_path, "..", "ml backend")
        
        production_csv = os.path.join(ml_backend_path, "production.csv")
        demand_csv = os.path.join(ml_backend_path, "demaind_prediction.csv")
        
        baseline_production = 0
        baseline_demand = 0
        
        def is_match(db_val):
            db_v = str(db_val).lower()
            for term in search_terms:
                if (term in db_v) or (db_v in term):
                    return True
            return False

        if os.path.exists(production_csv):
            prod_df = pd.read_csv(production_csv)
            prod_match = prod_df[
                (prod_df['state'].str.lower() == state.lower()) &
                (prod_df['crop'].apply(is_match))
            ]
            if not prod_match.empty:
                baseline_production = float(prod_match.iloc[0]['predicted_production_tons'])
        
        if os.path.exists(demand_csv):
            dem_df = pd.read_csv(demand_csv)
            dem_match = dem_df[
                (dem_df['state'].str.lower() == state.lower()) &
                (dem_df['commodity'].apply(is_match))
            ]
            if not dem_match.empty:
                baseline_demand = float(dem_match.iloc[0]['predicted_demand_tons'])
        
        # =====================================================
        # USER'S PERSONAL CALCULATION (if acres provided)
        # =====================================================
        personal_production = 0
        personal_acres = 0
        
        if acres:
            try:
                personal_acres = float(acres)
                # Average yield: 800 kg/acre = 0.8 tons/acre
                personal_production = personal_acres * 0.8
            except ValueError:
                personal_acres = 0
        
        # =====================================================
        # STEP 2: GET REAL FARMER REGISTRATIONS
        # =====================================================
        farm_registrations = list(db.millet_plantings.find({
            "millet_name": {"$regex": f"^{commodity}$", "$options": "i"},
            "state": {"$regex": f"^{state}$", "$options": "i"}
        }))
        
        # Filter by harvest date if provided (±30 days tolerance)
        if harvest_date_str:
            try:
                harvest_target = datetime.strptime(harvest_date_str, "%Y-%m-%d")
                farm_registrations = [
                    r for r in farm_registrations
                    if r.get('expected_harvest_date') and
                    abs((r['expected_harvest_date'] - harvest_target).days) <= 30
                ]
            except ValueError:
                pass
        
        # Filter by season if provided
        if season:
            farm_registrations = [
                r for r in farm_registrations
                if r.get('planting_season', '').lower() == season.lower()
            ]
        
        # =====================================================
        # STEP 3: CALCULATE PRODUCTION FROM FARMERS
        # =====================================================
        farmer_count = len(farm_registrations)
        total_farmer_acres = 0
        farmer_production = 0
        
        if farmer_count > 0:
            # Average yield: 800 kg/acre = 0.8 tons/acre
            average_yield_per_acre = 0.8  # tons
            
            total_farmer_acres = sum([r.get('plot_area', 0) for r in farm_registrations])
            farmer_production = total_farmer_acres * average_yield_per_acre
        
        # =====================================================
        # STEP 4: COMBINE BASELINE + REAL DATA + PERSONAL
        # =====================================================
        total_production = baseline_production + farmer_production + personal_production
        total_demand = baseline_demand
        
        # =====================================================
        # STEP 5: CALCULATE RISK
        # =====================================================
        risk_level = "UNKNOWN"
        surplus_percentage = 0
        
        if total_demand > 0:
            ratio = total_production / total_demand
            surplus_percentage = ((total_production - total_demand) / total_demand) * 100
            
            if ratio < 0.8:
                risk_level = "LOW"
            elif ratio < 1.2:
                risk_level = "MEDIUM"
            else:
                risk_level = "HIGH"
        
        return jsonify({
            "state": state,
            "commodity": commodity,
            "input_parameters": {
                "acres": personal_acres if personal_acres > 0 else None,
                "season": season if season else None,
                "harvest_date": harvest_date_str if harvest_date_str else None
            },
            "production_breakdown": {
                "baseline_tons": round(baseline_production, 2),
                "farmer_registered_tons": round(farmer_production, 2),
                "your_production_tons": round(personal_production, 2),
                "total_production_tons": round(total_production, 2)
            },
            "demand_tons": round(total_demand, 2),
            "farmer_registrations": {
                "count": farmer_count,
                "total_acres": round(total_farmer_acres, 2),
                "avg_acres_per_farmer": round(total_farmer_acres / farmer_count, 2) if farmer_count > 0 else 0
            },
            "risk_analysis": {
                "surplus_percentage": round(surplus_percentage, 2),
                "risk_level": risk_level,
                "ratio": round(total_production / total_demand if total_demand > 0 else 0, 2)
            }
        }), 200
    
    except Exception as e:
        return jsonify({"error": str(e)}), 500
