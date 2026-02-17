from flask import Blueprint, request, jsonify, current_app
from utils.advisory_logic import check_crop_advisory

crop_bp = Blueprint("crop", __name__)

# -----------------------------------
# Crop Advisory Request Route
# -----------------------------------
@crop_bp.route("/request", methods=["POST"])
def crop_request():
    try:
        db = current_app.db
        data = request.get_json()

        # ----------------------------
        # Validate Required Fields
        # ----------------------------
        farmer_id = data.get("farmer_id")
        crop_name = data.get("crop_name")
        region = data.get("region")

        if not all([farmer_id, crop_name, region]):
            return jsonify({
                "error": "farmer_id, crop_name, and region are required"
            }), 400

        # ----------------------------
        # Call Advisory Logic
        # ----------------------------
        result = check_crop_advisory(region, crop_name, db)

        # ----------------------------
        # Store Crop Request in DB
        # ----------------------------
        crop_entry = {
            "farmer_id": farmer_id,
            "crop_name": crop_name,
            "region": region,
            "advisory": result.get("advisory"),
            "risk_level": result.get("risk_level"),
            "mandi_price": result.get("mandi_price"),
            "weather_risk": result.get("weather_risk"),
            "message": result.get("message")
        }

        db.crops.insert_one(crop_entry)

        # ----------------------------
        # Return Full Advisory Result
        # ----------------------------
        return jsonify(result), 200

    except Exception as e:
        return jsonify({
            "error": "Something went wrong",
            "details": str(e)
        }), 500
