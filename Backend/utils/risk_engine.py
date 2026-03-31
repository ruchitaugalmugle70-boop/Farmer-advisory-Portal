def calculate_risk(data):
    """
    Calculates risk score based on:
    - Aluminium phosphide usage
    - Storage duration
    - Lab report availability
    """

    score = 0

    # 1️⃣ Chemical Usage
    if data.get("chemical_used") == "yes":
        score += 0.5

    # 2️⃣ Long Storage
    if data.get("storage_months", 0) > 6:
        score += 0.3

    # 3️⃣ Lab Report Missing
    if not data.get("lab_report"):
        score += 0.2

    # Ensure max 1.0
    score = min(score, 1.0)

    # Determine Status
    if score <= 0.3:
        status = "Low Risk"
    elif score <= 0.6:
        status = "Moderate Risk"
    else:
        status = "High Risk"

    return round(score, 2), status