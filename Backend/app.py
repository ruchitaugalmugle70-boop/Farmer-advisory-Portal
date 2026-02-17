from flask import Flask
from flask_cors import CORS
from flask_jwt_extended import JWTManager
from pymongo import MongoClient
from config import Config
import os

# -----------------------------
# Initialize App
# -----------------------------
app = Flask(__name__)
app.config["JWT_SECRET_KEY"] = Config.JWT_SECRET_KEY

# Enable CORS
CORS(app)

# Initialize JWT
jwt = JWTManager(app)

# -----------------------------
# MongoDB Connection
# -----------------------------
client = MongoClient(Config.MONGO_URI)
db = client[Config.DB_NAME]
app.db = db

print("✅ MongoDB Connected Successfully")

# -----------------------------
# File Upload Configuration
# -----------------------------
BASE_UPLOAD_FOLDER = "uploads"

app.config["UPLOAD_FOLDER"] = BASE_UPLOAD_FOLDER

# Create required directories
os.makedirs(os.path.join(BASE_UPLOAD_FOLDER, "aadhar"), exist_ok=True)
os.makedirs(os.path.join(BASE_UPLOAD_FOLDER, "land"), exist_ok=True)
os.makedirs(os.path.join(BASE_UPLOAD_FOLDER, "crop_photos"), exist_ok=True)

print("✅ Upload folders ready")

# -----------------------------
# Register Blueprints
# -----------------------------
from routes.auth_routes import auth_bp
from routes.crop_routes import crop_bp

app.register_blueprint(auth_bp, url_prefix="/api/auth")
app.register_blueprint(crop_bp, url_prefix="/api/crop")

print("✅ Routes Registered")

# -----------------------------
# Home Route
# -----------------------------
@app.route("/")
def home():
    return {
        "status": "success",
        "message": "Farmer Advisory Backend Running"
    }

# -----------------------------
# Run Server
# -----------------------------
if __name__ == "__main__":
    app.run(debug=True)
