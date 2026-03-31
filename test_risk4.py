import pandas as pd

production_csv = "ml backend/production.csv"
demand_csv = "ml backend/demaind_prediction.csv"

def test_crop(state, commodity):
    prod_match = []
    dem_match = []
    baseline_production = 0
    baseline_demand = 0

    COMMODITY_ALIASES = {
        "bajra": ["bajra", "pearl millet"],
        "jowar": ["jowar", "sorghum"],
        "ragi": ["ragi", "finger millet"],
        "kodo": ["kodo", "kodo millet"],
        "kutki": ["kutki", "little millet"],
        "barnyard": ["barnyard", "barnyard millet"],
        "browntop": ["browntop", "browntop millet"],
        "proso": ["proso", "proso millet"],
        "foxtail": ["foxtail", "foxtail millet"]
    }
    
    request_key = commodity.lower()
    search_terms = [request_key]
    for standard, aliases in COMMODITY_ALIASES.items():
        if request_key == standard or request_key in aliases:
            search_terms = [standard] + aliases
            break

    def is_match(db_val):
        db_v = str(db_val).lower()
        for term in search_terms:
            if (term in db_v) or (db_v in term):
                return True
        return False

    try:
        prod_df = pd.read_csv(production_csv)
        prod_match_df = prod_df[
            (prod_df['state'].str.lower() == state.lower()) &
            (prod_df['crop'].apply(is_match))
        ]
        if not prod_match_df.empty:
            baseline_production = float(prod_match_df.iloc[0]['predicted_production_tons'])
            prod_match = prod_match_df['crop'].tolist()
            
        dem_df = pd.read_csv(demand_csv)
        dem_match_df = dem_df[
            (dem_df['state'].str.lower() == state.lower()) &
            (dem_df['commodity'].apply(is_match))
        ]
        if not dem_match_df.empty:
            baseline_demand = float(dem_match_df.iloc[0]['predicted_demand_tons'])
            dem_match = dem_match_df['commodity'].tolist()
    except Exception as e:
        print("Error:", e)

    print(f"[{commodity}] Prod: {baseline_production} ({prod_match}) | Dem: {baseline_demand} ({dem_match})")

test_crop("Rajasthan", "Sorghum")
