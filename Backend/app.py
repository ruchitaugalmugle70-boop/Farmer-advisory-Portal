from flask import Flask, send_from_directory
from flask_cors import CORS
from flask_jwt_extended import JWTManager
from pymongo import MongoClient
from config import Config
import os

# ---------------- APP INIT (RELOADED FOR NEW IP) ----------------
app = Flask(__name__)
CORS(app)

# ---------------- JWT ----------------
app.config["JWT_SECRET_KEY"] = Config.JWT_SECRET_KEY
jwt = JWTManager(app)

# ---------------- MONGODB ----------------
client = MongoClient(Config.MONGO_URI)
db = client[Config.DB_NAME]
app.db = db

# ---------------- UPLOAD FOLDERS ----------------
BASE_UPLOAD_FOLDER = "uploads"
app.config["UPLOAD_FOLDER"] = BASE_UPLOAD_FOLDER

os.makedirs(BASE_UPLOAD_FOLDER, exist_ok=True)
os.makedirs(os.path.join(BASE_UPLOAD_FOLDER, "aadhar"), exist_ok=True)
os.makedirs(os.path.join(BASE_UPLOAD_FOLDER, "land"), exist_ok=True)
os.makedirs(os.path.join(BASE_UPLOAD_FOLDER, "crop_photos"), exist_ok=True)
os.makedirs(os.path.join(BASE_UPLOAD_FOLDER, "millet_reports"), exist_ok=True)
os.makedirs(os.path.join(BASE_UPLOAD_FOLDER, "millet_planting"), exist_ok=True)
os.makedirs(os.path.join(BASE_UPLOAD_FOLDER, "subsidy_damage"), exist_ok=True)
os.makedirs(os.path.join(BASE_UPLOAD_FOLDER, "seed_bills"), exist_ok=True)
os.makedirs(os.path.join(BASE_UPLOAD_FOLDER, "equipment"), exist_ok=True)

# ---------------- IMPORT ROUTES ----------------
from routes.auth_routes import auth_bp
from routes.crop_routes import crop_bp
from routes.government_routes import gov_bp
from routes.market_routes import market_bp
from routes.equipment_routes import equipment_bp
from routes.warehouse_routes import warehouse_bp
from routes.buyer_routes import buyer_bp
from routes.subsidy_routes import subsidy_bp
from routes.millet_routes import millet_bp
from routes.ml_routes import ml_bp
from routes.realtime_risk_routes import risk_bp
from routes.crop_suggestion_routes import suggestion_bp


# ---------------- REGISTER BLUEPRINTS ----------------
app.register_blueprint(auth_bp, url_prefix="/api/auth")
app.register_blueprint(crop_bp, url_prefix="/api/crop")
app.register_blueprint(gov_bp, url_prefix="/api/government")
app.register_blueprint(subsidy_bp, url_prefix="/api/subsidy")
app.register_blueprint(market_bp)
app.register_blueprint(warehouse_bp, url_prefix="/api")
app.register_blueprint(buyer_bp, url_prefix="/api/buyer")
app.register_blueprint(equipment_bp, url_prefix="/api/equipment")
app.register_blueprint(millet_bp, url_prefix="/api/millet")
app.register_blueprint(risk_bp, url_prefix="/api/risk")
app.register_blueprint(suggestion_bp, url_prefix="/api/crop-suggestion")
app.register_blueprint(ml_bp)


# ---------------- SERVE UPLOADS ----------------
@app.route("/uploads/<path:filename>")
def serve_uploaded_file(filename):
    return send_from_directory(BASE_UPLOAD_FOLDER, filename)

# ---------------- ROOT ----------------
@app.route("/")
def home():
    return {"status": "success", "message": "Backend Running"}

# ---------------- RUN ----------------
if __name__ == "__main__":
    print("🚀 Registered Routes:")
    print(app.url_map)

    app.run(
        host=Config.SERVER_HOST,
        port=Config.SERVER_PORT,
        debug=True
    )