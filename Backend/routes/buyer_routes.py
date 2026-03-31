from flask import Blueprint, request, jsonify, current_app
from werkzeug.security import generate_password_hash, check_password_hash
from flask_jwt_extended import create_access_token
from datetime import datetime
from bson import ObjectId
from config import Config

buyer_bp = Blueprint("buyer", __name__)

# =====================================================
# REGISTER BUYER
# =====================================================
@buyer_bp.route("/register", methods=["POST"])
def register_buyer():
    try:
        db = current_app.db
        print("DEBUG DB:", db)

        data = request.get_json(silent=True)
        print("DEBUG incoming data:", data)

        if data is None:
            return jsonify({"error": "Invalid JSON format"}), 400

        name = data.get("name")
        region = data.get("region")
        phone = data.get("phone")
        password = data.get("password")

        print("DEBUG fields:", name, region, phone, password)

        if not all([name, region, phone, password]):
            return jsonify({"error": "All fields required"}), 400

        print("DEBUG checking existing phone")

        if db.buyers.find_one({"phone": phone}):
            return jsonify({"error": "Phone already registered"}), 400

        print("DEBUG hashing password")

        # FIX: avoid hashlib scrypt error
        hashed_password = generate_password_hash(
            password, method="pbkdf2:sha256"
        )

        buyer = {
            "name": name,
            "region": region,
            "phone": phone,
            "password": hashed_password,
            "role": "buyer",
            "created_at": datetime.utcnow()
        }

        print("DEBUG inserting buyer")

        db.buyers.insert_one(buyer)

        return jsonify({"message": "Buyer registered successfully"}), 201

    except Exception as e:
        print("REGISTER ERROR:", e)
        return jsonify({"error": str(e)}), 500


# =====================================================
# LOGIN BUYER
# =====================================================
@buyer_bp.route("/login", methods=["POST"])
def login_buyer():
    try:
        db = current_app.db
        data = request.get_json(silent=True)

        if data is None:
            return jsonify({"error": "Invalid JSON"}), 400

        phone = data.get("phone")
        password = data.get("password")

        if not phone or not password:
            return jsonify({"error": "Phone and password required"}), 400

        buyer = db.buyers.find_one({"phone": phone})

        if not buyer:
            return jsonify({"error": "Buyer not found"}), 404

        if not check_password_hash(buyer["password"], password):
            return jsonify({"error": "Invalid password"}), 401

        access_token = create_access_token(identity=str(buyer["_id"]))

        return jsonify({
            "access_token": access_token,
            "buyer": {
                "id": str(buyer["_id"]),
                "name": buyer.get("name"),
                "region": buyer.get("region"),
                "phone": buyer.get("phone")
            }
        }), 200

    except Exception as e:
        print("LOGIN ERROR:", e)
        return jsonify({"error": str(e)}), 500


# =====================================================
# BUYER MARKETPLACE
# =====================================================
@buyer_bp.route("/marketplace", methods=["GET"])
def view_marketplace():
    try:
        db = current_app.db

        millets = list(db.millets.find({"status": "available"}))

        result = []

        for m in millets:

            image_url = None

            if m.get("hardware_report"):
                filename = m.get("hardware_report")
                image_url = f"{Config.BASE_URL}/api/crop/millet-report/{filename}"

            result.append({
                "id": str(m["_id"]),
                "millet_name": m.get("millet_name"),
                "millet_variety": m.get("millet_variety"),
                "quantity": m.get("quantity"),
                "price_per_kg": m.get("price_per_kg"),
                "location": m.get("location"),
                "farmer_name": m.get("farmer_name"),
                "storage_method": m.get("storage_method"),
                "hardware_verified": bool(m.get("hardware_verified", False)),
                "hardware_report": image_url
            })

        return jsonify(result), 200

    except Exception as e:
        print("MARKETPLACE ERROR:", e)
        return jsonify({"error": str(e)}), 500