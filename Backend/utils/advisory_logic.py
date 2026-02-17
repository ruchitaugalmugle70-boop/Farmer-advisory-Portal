import requests
from config import Config

# ---------------------------------
# Get Weather Risk
# ---------------------------------
def get_weather_risk(city):
    try:
        api_key = Config.WEATHER_API_KEY
        url = f"https://api.openweathermap.org/data/2.5/weather?q={city}&appid={api_key}"

        response = requests.get(url)
        data = response.json()

        weather_main = data["weather"][0]["main"]

        if weather_main in ["Rain", "Thunderstorm"]:
            return "High"
        elif weather_main in ["Clouds"]:
            return "Medium"
        else:
            return "Low"

    except:
        return "Unknown"


# ---------------------------------
# Advisory Logic
# ---------------------------------
def check_crop_advisory(region, crop_name, db):

    crop_count = db.crops.count_documents({
        "region": region,
        "crop_name": crop_name
    })

    weather_risk = get_weather_risk(region)

    if crop_count > 20:
        advisory = "NO-GO"
        risk = "High"
        message = "High regional saturation detected."
    elif weather_risk == "High":
        advisory = "CAUTION"
        risk = "Medium"
        message = "Weather risk detected."
    else:
        advisory = "GO"
        risk = "Low"
        message = "Conditions stable."

    return {
        "advisory": advisory,
        "message": message,
        "risk_level": risk,
        "mandi_price": None,
        "weather_risk": weather_risk
    }
