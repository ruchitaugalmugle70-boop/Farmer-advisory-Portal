from flask import Blueprint, request, jsonify, current_app, send_from_directory
from flask_jwt_extended import jwt_required, get_jwt_identity
from werkzeug.utils import secure_filename
from datetime import datetime
from bson import ObjectId
import os
import requests
from config import Config

crop_bp = Blueprint("crop", __name__)

# =====================================================
# WEATHER FUNCTION
# =====================================================
def get_weather_data(region):
    try:
        url = f"http://api.openweathermap.org/data/2.5/weather?q={region},IN&appid={Config.WEATHER_API_KEY}&units=metric"
        response = requests.get(url)
        data = response.json()

        if response.status_code != 200:
            return None

        return {
            "temperature": data["main"]["temp"],
            "humidity": data["main"]["humidity"],
            "rainfall": data.get("rain", {}).get("1h", 0)
        }
    except:
        return None


# =====================================================
# WEATHER ROUTE
# =====================================================
@crop_bp.route("/weather/<region>", methods=["GET"])
def get_weather(region):
    weather = get_weather_data(region)
    if not weather:
        return jsonify({"error": "Weather data not available"}), 400
    return jsonify(weather), 200


# =====================================================
# ADD MILLET
# =====================================================
@crop_bp.route("/add-millet", methods=["POST"])
@jwt_required()
def add_millet():
    try:
        db = current_app.db
        farmer_id = get_jwt_identity()

        farmer = db.farmers.find_one({"_id": ObjectId(farmer_id)})

        if not farmer or not farmer.get("approved", False):
            return jsonify({"error": "Unauthorized farmer"}), 403

        millet_name = request.form.get("millet_name")
        millet_variety = request.form.get("millet_variety")
        quantity = int(request.form.get("quantity"))
        price_per_kg = float(request.form.get("price_per_kg"))
        storage_method = request.form.get("storage_method")
        hardware_verified = request.form.get("hardware_verified") == "true"

        report_file = request.files.get("hardware_report")
        report_path = None

        if storage_method == "Fumigation":

            if not report_file:
                return jsonify({"error": "Hardware report image required"}), 400

            upload_folder = os.path.join(
                current_app.config["UPLOAD_FOLDER"],
                "millet_reports"
            )

            os.makedirs(upload_folder, exist_ok=True)

            file_extension = report_file.filename.split(".")[-1].lower()

            filename = secure_filename(
                f"{farmer_id}_{int(datetime.utcnow().timestamp())}.{file_extension}"
            )

            full_path = os.path.join(upload_folder, filename)
            report_file.save(full_path)

            # store only filename (not full path)
            report_path = filename

        millet = {
            "farmer_id": farmer_id,
            "farmer_name": farmer.get("name"),
            "millet_name": millet_name,
            "millet_variety": millet_variety,
            "quantity": quantity,
            "price_per_kg": price_per_kg,
            "location": farmer.get("district"),
            "storage_method": storage_method,
            "hardware_verified": hardware_verified,
            "hardware_report": report_path,
            "created_at": datetime.utcnow(),
            "status": "available"
        }

        db.millets.insert_one(millet)

        return jsonify({"message": "Millet added successfully"}), 201

    except Exception as e:
        return jsonify({"error": str(e)}), 500


# =====================================================
# SERVE IMAGE
# =====================================================
@crop_bp.route("/millet-report/<filename>", methods=["GET"])
def get_millet_report(filename):
    upload_folder = os.path.join(
        current_app.config["UPLOAD_FOLDER"],
        "millet_reports"
    )
    return send_from_directory(upload_folder, filename)

    
# =====================================================
# AI CROP PREDICTION (CALL ML SERVER)
# =====================================================
# =====================================================
# AI CROP PREDICTION (CALL ML SERVER)
# =====================================================
@crop_bp.route("/predict", methods=["GET"])
def predict_crop():

    state = request.args.get("state", "").strip()
    commodity = request.args.get("commodity", "").strip()
    acres = request.args.get("acres")
    harvest_date = request.args.get("harvest_date")
    season = request.args.get("season", "").strip()

    # Validate required fields
    if not state or not commodity:
        return jsonify({"error": "State and commodity are required"}), 400

    try:
        ml_url = "http://localhost:5002/commodity-data"

        params = {
            "state": state,
            "commodity": commodity,
            "acres": float(acres) if acres else 1,
            "harvest_date": harvest_date,
            "season": season
        }

        response = requests.get(ml_url, params=params, timeout=60)

        print("ML URL:", response.url)
        print("ML RESPONSE:", response.text)

        if response.status_code != 200:
            return jsonify({
                "error": "ML server error",
                "details": response.text
            }), 500

        return jsonify(response.json()), 200

    except requests.exceptions.Timeout:
        return jsonify({"error": "ML server timeout"}), 500

    except Exception as e:
        return jsonify({"error": str(e)}), 500
# =====================================================
# REGISTER FARMER CROP (FOR SUPPLY TRACKING)
# =====================================================
@crop_bp.route("/register-crop", methods=["POST"])
@jwt_required()
def register_crop():
    try:
        db = current_app.db
        farmer_id = get_jwt_identity()

        farmer = db.farmers.find_one({"_id": ObjectId(farmer_id)})

        if not farmer:
            return jsonify({"error": "Farmer not found"}), 404

        crop_name = request.form.get("crop_name")
        variety = request.form.get("variety")
        acres = request.form.get("acres")
        expected_harvest = request.form.get("expected_harvest")

        if not all([crop_name, variety, acres, expected_harvest]):
            return jsonify({"error": "All fields required"}), 400

        crop_data = {
            "farmer_id": farmer_id,
            "crop_name": crop_name.lower(),
            "variety": variety,
            "acres": float(acres),
            "district": farmer.get("district"),
            "state": farmer.get("state"),
            "expected_harvest": expected_harvest,
            "created_at": datetime.utcnow()
        }

        db.farmer_crops.insert_one(crop_data)

        crop_data["_id"] = str(crop_data.get("_id", ""))
        return jsonify({
            "message": "Crop registered successfully",
            "data": crop_data
        }), 201

    except Exception as e:
        return jsonify({"error": str(e)}), 500
# =====================================================
# SUPPLY CALCULATION (ML BASED)
# =====================================================
def calculate_supply(db, crop_name, district):

    crops = list(db.farmer_crops.find({
        "crop_name": crop_name.lower(),
        "district": district
    }))

    # 🔥 Get ML-based yield
    avg_yield = get_ml_yield(district)

    total_supply = 0

    for c in crops:
        total_supply += c["acres"] * avg_yield

    return total_supply
# =====================================================
# GET YIELD FROM ML MODEL
# =====================================================
def get_ml_yield(district):

    weather = get_weather_data(district)

    if not weather:
        return 800  # fallback

    try:
        response = requests.get(
            "http://localhost:5002/predict-yield",
            params={
                "temperature": weather["temperature"],
                "rainfall": weather["rainfall"],
                "humidity": weather["humidity"]
            },
            timeout=60
        )

        data = response.json()

        return data.get("predicted_yield_kg_per_acre", 800)

    except:
        return 800
# =====================================================
@crop_bp.route("/test-supply", methods=["GET"])
def test_supply():
    db = current_app.db

    crop = request.args.get("crop")
    district = request.args.get("district")

    if not crop or not district:
        return jsonify({"error": "crop and district required"}), 400

    supply = calculate_supply(db, crop, district)

    return jsonify({
        "crop": crop,
        "district": district,
        "total_supply_kg": supply
    })
