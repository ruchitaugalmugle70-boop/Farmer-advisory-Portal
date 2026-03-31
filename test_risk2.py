import pandas as pd

production_csv = "ml backend/production.csv"
demand_csv = "ml backend/demaind_prediction.csv"

def test_crop(state, commodity):
    prod_match = []
    dem_match = []
    baseline_production = 0
    baseline_demand = 0

    try:
        prod_df = pd.read_csv(production_csv)
        prod_match_df = prod_df[
            (prod_df['state'].str.lower() == state.lower()) &
            ((prod_df['crop'].str.lower().str.contains(commodity.lower(), na=False)) |
             (commodity.lower() in prod_df['crop'].str.lower().values) |
             prod_df['crop'].str.lower().apply(lambda x: x in commodity.lower()))
        ]
        if not prod_match_df.empty:
            baseline_production = float(prod_match_df.iloc[0]['predicted_production_tons'])
            prod_match = prod_match_df['crop'].tolist()
            
        dem_df = pd.read_csv(demand_csv)
        dem_match_df = dem_df[
            (dem_df['state'].str.lower() == state.lower()) &
            ((dem_df['commodity'].str.lower().str.contains(commodity.lower(), na=False)) |
             dem_df['commodity'].str.lower().apply(lambda x: x in commodity.lower()))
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
