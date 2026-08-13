"""
ML Routes - Proxy to ML Backend
Routes all ML API calls to the ML backend running on port 5002
"""

from flask import Blueprint, request, jsonify
import requests

ml_bp = Blueprint('ml', __name__, url_prefix='/api/ml')

ML_BACKEND_URL = "http://localhost:5002"


@ml_bp.route('/commodity-data', methods=['GET'])
def get_commodity_data():
    """Proxy: Get commodity data from ML backend"""
    try:
        state = request.args.get('state')
        commodity = request.args.get('commodity')
        acres = request.args.get('acres', 1.0)
        
        url = f"{ML_BACKEND_URL}/commodity-data?state={state}&commodity={commodity}&acres={acres}"
        response = requests.get(url, timeout=60)
        
        if response.status_code == 200:
            return jsonify(response.json())
        else:
            return jsonify({"error": response.text}), response.status_code
    except requests.Timeout:
        return jsonify({"error": "ML backend timeout"}), 504
    except Exception as e:
        return jsonify({"error": str(e)}), 500


@ml_bp.route('/predict-yield', methods=['GET'])
def predict_yield():
    """Proxy: Predict yield from ML backend"""
    try:
        temperature = request.args.get('temperature', 25)
        rainfall = request.args.get('rainfall', 100)
        humidity = request.args.get('humidity', 60)
        crop = request.args.get('crop')
        state = request.args.get('state')
        
        url = f"{ML_BACKEND_URL}/predict-yield?temperature={temperature}&rainfall={rainfall}&humidity={humidity}"
        if crop:
            url += f"&crop={crop}"
        if state:
            url += f"&state={state}"
            
        response = requests.get(url, timeout=60)
        
        if response.status_code == 200:
            return jsonify(response.json())
        else:
            return jsonify({"error": response.text}), response.status_code
    except requests.Timeout:
        return jsonify({"error": "ML backend timeout"}), 504
    except Exception as e:
        return jsonify({"error": str(e)}), 500


@ml_bp.route('/predict-suitable-crop', methods=['GET'])
def predict_suitable_crop():
    """Proxy: Get crop recommendation from ML backend"""
    try:
        temperature = request.args.get('temperature', 25)
        humidity = request.args.get('humidity', 60)
        rainfall = request.args.get('rainfall', 100)
        ph = request.args.get('ph', 6.5)
        n = request.args.get('N', 50)
        p = request.args.get('P', 50)
        k = request.args.get('K', 50)
        
        url = f"{ML_BACKEND_URL}/predict-suitable-crop?temperature={temperature}&humidity={humidity}&rainfall={rainfall}&ph={ph}&N={n}&P={p}&K={k}"
        response = requests.get(url, timeout=60)
        
        if response.status_code == 200:
            return jsonify(response.json())
        else:
            return jsonify({"error": response.text}), response.status_code
    except requests.Timeout:
        return jsonify({"error": "ML backend timeout"}), 504
    except Exception as e:
        return jsonify({"error": str(e)}), 500


@ml_bp.route('/check-suitability', methods=['GET'])
def check_suitability():
    """Proxy: Check crop suitability from ML backend"""
    try:
        temperature = request.args.get('temperature', 25)
        rainfall = request.args.get('rainfall', 100)
        humidity = request.args.get('humidity', 60)
        crop = request.args.get('crop', 'rice')
        
        url = f"{ML_BACKEND_URL}/check-suitability?temperature={temperature}&rainfall={rainfall}&humidity={humidity}&crop={crop}"
        response = requests.get(url, timeout=60)
        
        if response.status_code == 200:
            return jsonify(response.json())
        else:
            return jsonify({"error": response.text}), response.status_code
    except requests.Timeout:
        return jsonify({"error": "ML backend timeout"}), 504
    except Exception as e:
        return jsonify({"error": str(e)}), 500
