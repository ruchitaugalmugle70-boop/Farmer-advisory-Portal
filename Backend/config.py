import os
from dotenv import load_dotenv

load_dotenv()

class Config:

    # MongoDB
    MONGO_URI = os.getenv("MONGO_URI")
    DB_NAME = os.getenv("DB_NAME")

    # JWT
    JWT_SECRET_KEY = os.getenv("JWT_SECRET_KEY")

    # APIs
    WEATHER_API_KEY = os.getenv("WEATHER_API_KEY")
    MANDI_API_KEY = os.getenv("MANDI_API_KEY")

    # Server
    SERVER_HOST = os.getenv("SERVER_HOST", "0.0.0.0")
    SERVER_PORT = int(os.getenv("SERVER_PORT", 5001))

    # Base URL
    BASE_URL = os.getenv("BASE_URL")