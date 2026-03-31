from flask import Blueprint, request, jsonify, current_app
from flask_jwt_extended import jwt_required, get_jwt_identity
from werkzeug.utils import secure_filename
from datetime import datetime
from bson import ObjectId
import os
import re

millet_bp = Blueprint("millet", __name__)

# =====================================================
# ALLOWED FILE EXTENSIONS
# =====================================================
ALLOWED_EXTENSIONS = {'png', 'jpg', 'jpeg', 'gif', 'webp'}

def allowed_file(filename):
    return '.' in filename and filename.rsplit('.', 1)[1].lower() in ALLOWED_EXTENSIONS

# =====================================================
# REGISTER MILLET PLANTING
# =====================================================
@millet_bp.route("/register-planting", methods=["POST"])
@jwt_required()
def register_millet_planting():
    """
    Register millet planting with photo and details
    Body: {
        "millet_name": string,
        "millet_variety": string,
        "expected_harvest_date": string (YYYY-MM-DD),
        "plot_area": float (acres)
    }
    Files: {
        "planting_photo": image file
    }
    """
    try:
        db = current_app.db
        farmer_id = get_jwt_identity()

        # Verify farmer
        farmer = db.farmers.find_one({"_id": ObjectId(farmer_id)})
        if not farmer:
            return jsonify({"error": "Farmer not found"}), 404

        # Get form data
        millet_name = request.form.get("millet_name", "").strip()
        millet_variety = request.form.get("millet_variety", "").strip()
        expected_harvest_date = request.form.get("expected_harvest_date", "").strip()
        plot_area = request.form.get("plot_area", 0)
        state_field = request.form.get("state", "").strip()

        # Validation
        if not all([millet_name, millet_variety, expected_harvest_date]):
            return jsonify({"error": "Missing required fields"}), 400

        try:
            plot_area = float(plot_area)
            if plot_area <= 0:
                raise ValueError("Plot area must be positive")
        except (ValueError, TypeError):
            return jsonify({"error": "Invalid plot area"}), 400

        # Validate date format
        try:
            harvest_date_obj = datetime.strptime(expected_harvest_date, "%Y-%m-%d")
        except ValueError:
            return jsonify({"error": "Invalid date format. Use YYYY-MM-DD"}), 400

        # Handle photo upload
        photo_path = None
        if "planting_photo" in request.files:
            file = request.files["planting_photo"]
            if file and file.filename and allowed_file(file.filename):
                upload_folder = os.path.join(
                    current_app.config["UPLOAD_FOLDER"],
                    "millet_planting"
                )
                os.makedirs(upload_folder, exist_ok=True)

                filename = secure_filename(f"{farmer_id}_{datetime.now().timestamp()}_{file.filename}")
                file_path = os.path.join(upload_folder, filename)
                file.save(file_path)
                photo_path = f"millet_planting/{filename}"

        # Create planting record
        planting_record = {
            "farmer_id": ObjectId(farmer_id),
            "millet_name": millet_name,
            "millet_variety": millet_variety,
            "expected_harvest_date": harvest_date_obj,
            "plot_area": plot_area,
            "state": state_field,
            "planting_date": datetime.utcnow(),
            "photo_path": photo_path,
            "status": "planted",
            "created_at": datetime.utcnow(),
            "updated_at": datetime.utcnow()
        }

        result = db.millet_plantings.insert_one(planting_record)

        return jsonify({
            "status": "success",
            "message": "Millet planting registered successfully",
            "planting_id": str(result.inserted_id),
            "photo_path": photo_path
        }), 201

    except Exception as e:
        return jsonify({"error": str(e)}), 500

# =====================================================
# GET FARMER'S MILLET PLANTINGS
# =====================================================
@millet_bp.route("/my-plantings", methods=["GET"])
@jwt_required()
def get_my_plantings():
    """Get all millet plantings for the logged-in farmer"""
    try:
        db = current_app.db
        farmer_id = get_jwt_identity()

        plantings = list(db.millet_plantings.find(
            {"farmer_id": ObjectId(farmer_id)},
            {"_id": 1, "millet_name": 1, "millet_variety": 1, "expected_harvest_date": 1,
             "plot_area": 1, "planting_date": 1, "photo_path": 1, "status": 1}
        ).sort("planting_date", -1))

        # Convert ObjectIds to strings
        for planting in plantings:
            planting["_id"] = str(planting["_id"])
            planting["planting_date"] = planting["planting_date"].isoformat()
            planting["expected_harvest_date"] = planting["expected_harvest_date"].isoformat()

        return jsonify({
            "status": "success",
            "plantings": plantings,
            "total": len(plantings)
        }), 200

    except Exception as e:
        return jsonify({"error": str(e)}), 500

# =====================================================
# CALCULATE OVERPRODUCTION RISK
# =====================================================
@millet_bp.route("/calculate-overproduction-risk", methods=["POST"])
@jwt_required()
def calculate_overproduction_risk():
    """
    Calculate overproduction risk based on registered plantings
    Body: {
        "state": string,
        "millet_name": string
    }
    """
    try:
        db = current_app.db
        farmer_id = get_jwt_identity()

        data = request.get_json()
        state = data.get("state", "").strip()
        millet_name = data.get("millet_name", "").strip()

        if not all([state, millet_name]):
            return jsonify({"error": "Missing state or millet_name"}), 400

        # Get all plantings for this millet
        plantings = list(db.millet_plantings.find({
            "farmer_id": ObjectId(farmer_id),
            "millet_name": {"$regex": millet_name, "$options": "i"}
        }))

        if not plantings:
            return jsonify({"error": "No plantings found for this millet"}), 404

        # Calculate total area planted
        total_area_planted = sum(p["plot_area"] for p in plantings)

        # Get historical production data from oversupply CSV
        oversupply_data = db.oversupply_predictions.find_one(
            {"crop": {"$regex": millet_name, "$options": "i"}}
        )

        if not oversupply_data:
            return jsonify({
                "status": "success",
                "risk_level": "UNKNOWN",
                "message": "No historical data available for risk calculation",
                "total_area_planted": total_area_planted,
                "plantings_count": len(plantings)
            }), 200

        # Get demand and production forecasts
        demand_data = db.demand_predictions.find_one({
            "state": {"$regex": state, "$options": "i"},
            "commodity": {"$regex": millet_name, "$options": "i"}
        })

        production_data = db.production_predictions.find_one({
            "state": {"$regex": state, "$options": "i"},
            "crop": {"$regex": millet_name, "$options": "i"}
        })

        # Calculate estimated production (simple model)
        estimated_yield_per_acre = 800  # kg per acre (default for millet)
        estimated_production = total_area_planted * estimated_yield_per_acre

        # Get demand
        if production_data:
            base_production = production_data.get("predicted_production_tons", 0)
            estimated_production = (estimated_production / 1000) + base_production
        else:
            estimated_production = estimated_production / 1000

        predicted_demand = demand_data.get("predicted_demand_tons", 0) if demand_data else 0

        # Calculate risk
        risk_ratio = estimated_production / predicted_demand if predicted_demand > 0 else 0

        if risk_ratio < 0.8:
            risk_level = "LOW"
        elif risk_ratio < 1.2:
            risk_level = "MEDIUM"
        else:
            risk_level = "HIGH"

        return jsonify({
            "status": "success",
            "risk_level": risk_level,
            "risk_ratio": round(risk_ratio, 2),
            "estimated_production_tons": round(estimated_production, 2),
            "predicted_demand_tons": predicted_demand,
            "total_area_planted": total_area_planted,
            "plantings_count": len(plantings),
            "recommendation": get_risk_recommendation(risk_level)
        }), 200

    except Exception as e:
        return jsonify({"error": str(e)}), 500

# =====================================================
# GET OVERPRODUCTION STATUS FOR STATE
# =====================================================
@millet_bp.route("/state-overproduction-status/<state>/<millet_name>", methods=["GET"])
def get_state_overproduction(state, millet_name):
    """Get overproduction status for a specific state and millet"""
    try:
        db = current_app.db

        oversupply_data = db.oversupply_predictions.find_one({
            "crop": {"$regex": millet_name, "$options": "i"}
        })

        if not oversupply_data:
            return jsonify({"error": "No data available"}), 404

        return jsonify({
            "status": "success",
            "crop": oversupply_data.get("crop"),
            "oversupply_label": oversupply_data.get("oversupply_risk_label"),
            "risk_score": oversupply_data.get("risk_score")
        }), 200

    except Exception as e:
        return jsonify({"error": str(e)}), 500

# =====================================================
# UPDATE PLANTING STATUS
# =====================================================
@millet_bp.route("/update-planting/<planting_id>", methods=["PUT"])
@jwt_required()
def update_planting_status(planting_id):
    """Update planting status"""
    try:
        db = current_app.db
        farmer_id = get_jwt_identity()

        data = request.get_json()
        new_status = data.get("status", "").strip()

        if new_status not in ["planted", "growing", "harvested", "processed"]:
            return jsonify({"error": "Invalid status"}), 400

        result = db.millet_plantings.update_one(
            {"_id": ObjectId(planting_id), "farmer_id": ObjectId(farmer_id)},
            {"$set": {"status": new_status, "updated_at": datetime.utcnow()}}
        )

        if result.matched_count == 0:
            return jsonify({"error": "Planting not found"}), 404

        return jsonify({
            "status": "success",
            "message": f"Planting status updated to {new_status}"
        }), 200

    except Exception as e:
        return jsonify({"error": str(e)}), 500

# =====================================================
# HELPER FUNCTIONS
# =====================================================
def get_risk_recommendation(risk_level):
    """Get recommendation based on risk level"""
    recommendations = {
        "LOW": "Good to plant! Low risk of overproduction. Expect stable prices.",
        "MEDIUM": "Moderate risk. Consider market conditions before planting.",
        "HIGH": "High overproduction risk. Consider planting a different variety or crop.",
        "UNKNOWN": "Insufficient data. Consult local agricultural office."
    }
    return recommendations.get(risk_level, "")
