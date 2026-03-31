import pandas as pd
import numpy as np
from datetime import datetime

STATES = [
    "Andhra Pradesh", "Arunachal Pradesh", "Assam", "Bihar", "Chhattisgarh", 
    "Goa", "Gujarat", "Haryana", "Himachal Pradesh", "Jharkhand", "Karnataka", 
    "Kerala", "Madhya Pradesh", "Maharashtra", "Manipur", "Meghalaya", "Mizoram", 
    "Nagaland", "Odisha", "Punjab", "Rajasthan", "Sikkim", "Tamil Nadu", 
    "Telangana", "Tripura", "Uttar Pradesh", "Uttarakhand", "West Bengal"
]

MILLETS = [
    ('Bajra', 'Bajra (Pearl Millet)', [25, 35], [200, 600]),  # Hot & Dry
    ('Jowar', 'Jowar (Sorghum)', [25, 32], [300, 700]),
    ('Ragi', 'Ragi (Finger Millet)', [20, 30], [500, 1000]),  # More rainfall
    ('Kodo', 'Kodo Millet', [25, 30], [400, 800]),
    ('Kutki', 'Kutki (Little Millet)', [25, 35], [300, 600]),
    ('Barnyard', 'Barnyard Millet', [20, 27], [500, 800]),
    ('Browntop', 'Browntop Millet', [25, 32], [300, 500]),
    ('Proso', 'Proso Millet', [20, 25], [200, 400]),
    ('Foxtail', 'Foxtail Millet', [20, 30], [300, 500])
]

# Generate production.csv
# timestamp,state,crop,area_sown_current_ha,area_sown_last_year_ha,area_growth_rate_pct,production_last_year_tons,production_2yr_back_tons,production_growth_rate_pct,total_rainfall_mm,rainfall_deviation_pct,avg_temp_c,max_temp_c,min_temp_c,avg_humidity_pct,extreme_heat_days,extreme_rain_days,drought_index,predicted_production_tons,weather_source,weather_fetched_at

production_data = []
demand_data = []

timestamp = datetime.now().isoformat()
demand_id = 1.0

for state in STATES:
    # Give random base multiplier for states
    state_multiplier = np.random.uniform(0.5, 5.0)
    
    # State climate base
    state_base_temp = np.random.uniform(22, 30)
    state_base_rain = np.random.uniform(200, 1500)
    
    for short_name, crop_name, temp_range, rain_range in MILLETS:
        # Determine if crop is highly suitable
        temp_suitability = 1.0 if temp_range[0] <= state_base_temp <= temp_range[1] else 0.5
        rain_suitability = 1.0 if rain_range[0] <= state_base_rain <= rain_range[1] else 0.5
        suitability = temp_suitability * rain_suitability
        
        # PRODUCTION
        area_last_year = np.random.uniform(1000, 200000) * state_multiplier * suitability
        area_current = area_last_year * np.random.uniform(0.8, 1.2)
        growth_rate = ((area_current - area_last_year) / area_last_year) * 100
        
        prod_last = area_last_year * np.random.uniform(0.5, 1.5)
        prod_2yr = prod_last * np.random.uniform(0.8, 1.2)
        prod_growth = ((prod_last - prod_2yr) / prod_2yr) * 100
        
        rain = state_base_rain * np.random.uniform(0.8, 1.2)
        temp = state_base_temp + np.random.uniform(-2, 2)
        
        predicted_prod = area_current * np.random.uniform(0.6, 1.4) * suitability
        
        production_data.append({
            'timestamp': timestamp,
            'state': state,
            'crop': crop_name,
            'area_sown_current_ha': area_current,
            'area_sown_last_year_ha': area_last_year,
            'area_growth_rate_pct': growth_rate,
            'production_last_year_tons': prod_last,
            'production_2yr_back_tons': prod_2yr,
            'production_growth_rate_pct': prod_growth,
            'total_rainfall_mm': rain,
            'rainfall_deviation_pct': np.random.uniform(-20, 20),
            'avg_temp_c': temp,
            'max_temp_c': temp + 5,
            'min_temp_c': temp - 5,
            'avg_humidity_pct': np.random.uniform(40, 80),
            'extreme_heat_days': int(np.random.uniform(0, 10)),
            'extreme_rain_days': int(np.random.uniform(0, 5)),
            'drought_index': np.random.uniform(-5, 0),
            'predicted_production_tons': predicted_prod,
            'weather_source': 'Synthetic Model',
            'weather_fetched_at': timestamp
        })
        
        # DEMAND
        # id,run_id,created_at,target_year,state,commodity,population,population_growth_pct,urbanization_rate,avg_mandi_price,msp,price_change_pct,export_quantity_tons,import_quantity_tons,global_price_index,processing_industry_demand,govt_procurement_target,predicted_demand_tons,pop_source,mandi_source,gpi_source
        
        # To simulate high or low risks randomly, we vary demand massively
        demand_multiplier = np.random.uniform(0.4, 1.8)
        predicted_demand = predicted_prod * demand_multiplier
        
        demand_data.append({
            'id': demand_id,
            'run_id': 'run_synth',
            'created_at': timestamp,
            'target_year': 2026,
            'state': state,
            'commodity': short_name,
            'population': np.random.uniform(1000000, 200000000),
            'population_growth_pct': np.random.uniform(1, 4),
            'urbanization_rate': np.random.uniform(20, 60),
            'avg_mandi_price': np.random.uniform(2000, 4000),
            'msp': 2500,
            'price_change_pct': np.random.uniform(-10, 20),
            'export_quantity_tons': np.random.uniform(1000, 50000),
            'import_quantity_tons': np.random.uniform(0, 5000),
            'global_price_index': 150,
            'processing_industry_demand': np.random.uniform(10000, 100000),
            'govt_procurement_target': np.random.uniform(5000, 50000),
            'predicted_demand_tons': predicted_demand,
            'pop_source': 'Synthetic',
            'mandi_source': 'Synthetic',
            'gpi_source': 'Synthetic'
        })
        demand_id += 1

pd.DataFrame(production_data).to_csv('production.csv', index=False)
pd.DataFrame(demand_data).to_csv('demaind_prediction.csv', index=False)

print(f"Generated {len(production_data)} production records and {len(demand_data)} demand records.")
