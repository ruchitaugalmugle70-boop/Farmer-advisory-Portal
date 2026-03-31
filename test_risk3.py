import pandas as pd

production_csv = "ml backend/production.csv"
demand_csv = "ml backend/demaind_prediction.csv"

def is_match(db_val, query_val):
    db_v = str(db_val).lower()
    q_v = str(query_val).lower()
    return (q_v in db_v) or (db_v in q_v)

def test_crop(state, commodity):
    prod_match = []
    dem_match = []
    baseline_production = 0
    baseline_demand = 0

    try:
        prod_df = pd.read_csv(production_csv)
        prod_match_df = prod_df[
            (prod_df['state'].str.lower() == state.lower()) &
            (prod_df['crop'].apply(lambda x: is_match(x, commodity)))
        ]
        if not prod_match_df.empty:
            baseline_production = float(prod_match_df.iloc[0]['predicted_production_tons'])
            prod_match = prod_match_df['crop'].tolist()
            
        dem_df = pd.read_csv(demand_csv)
        dem_match_df = dem_df[
            (dem_df['state'].str.lower() == state.lower()) &
            (dem_df['commodity'].apply(lambda x: is_match(x, commodity)))
        ]
        if not dem_match_df.empty:
            baseline_demand = float(dem_match_df.iloc[0]['predicted_demand_tons'])
            dem_match = dem_match_df['commodity'].tolist()
    except Exception as e:
        print("Error:", e)

    print(f"[{commodity}] Prod: {baseline_production} ({prod_match}) | Dem: {baseline_demand} ({dem_match})")

test_crop("Maharashtra", "Proso Millet")
test_crop("Maharashtra", "Foxtail Millet")
test_crop("Maharashtra", "Pearl Millet")
test_crop("Maharashtra", "Ragi")
test_crop("Maharashtra", "Jowar")
