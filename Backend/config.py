import os
from dotenv import load_dotenv

load_dotenv()

class Config:
    MONGO_URI = "mongodb://localhost:27017/"
    DB_NAME = "farmer_advisory"
    JWT_SECRET_KEY = "super-secret-key"
    WEATHER_API_KEY="09382f3811b878954f982e175b72ee69"
