from flask import Blueprint, request, jsonify, current_app
from werkzeug.utils import secure_filename
from datetime import datetime
import os
import traceback

subsidy_bp = Blueprint("subsidy", __name__)

# =====================================================
# APPLY FOR SUBSIDY (FARMER)
# =====================================================
@subsidy_bp.route("/apply", methods=["POST"])
def apply_subsidy():
    db = current_app.db

    try:
        name = request.form.get("name")
        state = request.form.get("state")
        district = request.form.get("district")

        damage_photo = request.files.get("damage_photo")
        seed_bill = request.files.get("seed_bill")

        if not all([name, state, district, damage_photo, seed_bill]):
            return jsonify({"error": "All fields required"}), 400

        # Secure filenames
        damage_filename = secure_filename(f"{datetime.now().timestamp()}_{damage_photo.filename}")
        bill_filename = secure_filename(f"{datetime.now().timestamp()}_{seed_bill.filename}")

        damage_folder = os.path.join(
            current_app.config["UPLOAD_FOLDER"], "subsidy_damage"
        )
        bill_folder = os.path.join(
            current_app.config["UPLOAD_FOLDER"], "seed_bills"
        )

        os.makedirs(damage_folder, exist_ok=True)
        os.makedirs(bill_folder, exist_ok=True)

        damage_photo.save(os.path.join(damage_folder, damage_filename))
        seed_bill.save(os.path.join(bill_folder, bill_filename))

        # Save RELATIVE URL paths so they can be served via /uploads/<path>
        db.subsidy.insert_one({
            "name": name,
            "state": state,
            "district": district,
            "crop_photo_path": f"subsidy_damage/{damage_filename}",
            "seed_bill_path": f"seed_bills/{bill_filename}",
            "status": "pending",
            "applied_date": datetime.now()
        })

        return jsonify({"message": "Subsidy Applied Successfully"}), 200

    except Exception as e:
        print("🔥 SUBSIDY ERROR")
        traceback.print_exc()
        return jsonify({"error": str(e)}), 500