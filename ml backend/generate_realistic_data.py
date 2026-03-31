import pandas as pd
import numpy as np
from datetime import datetime

print("Generating Highly Realistic Agricultural Data...")

STATES = [
    "Andhra Pradesh", "Arunachal Pradesh", "Assam", "Bihar", "Chhattisgarh", 
    "Goa", "Gujarat", "Haryana", "Himachal Pradesh", "Jharkhand", "Karnataka", 
    "Kerala", "Madhya Pradesh", "Maharashtra", "Manipur", "Meghalaya", "Mizoram", 
    "Nagaland", "Odisha", "Punjab", "Rajasthan", "Sikkim", "Tamil Nadu", 
    "Telangana", "Tripura", "Uttar Pradesh", "Uttarakhand", "West Bengal"
]

# State populations (approximate millions)
STATE_POPULATION = {
    "Uttar Pradesh": 230, "Bihar": 125, "Maharashtra": 125, "West Bengal": 100,
    "Madhya Pradesh": 85, "Rajasthan": 80, "Tamil Nadu": 76, "Gujarat": 70,
    "Karnataka": 68, "Andhra Pradesh": 54, "Odisha": 46, "Telangana": 38,
    "Jharkhand": 38, "Kerala": 35, "Assam": 35, "Punjab": 30, "Chhattisgarh": 29,
    "Haryana": 29, "Uttarakhand": 11, "Himachal Pradesh": 7, "Tripura": 4,
    "Meghalaya": 3, "Manipur": 3, "Nagaland": 2, "Goa": 1.5, "Arunachal Pradesh": 1.5,
    "Mizoram": 1.2, "Sikkim": 0.7
}

# Real-world crop data: (short_name, full_name, MSP_per_quintal)
MILLETS = [
    ('Bajra', 'Bajra (Pearl Millet)', 2500),
    ('Jowar', 'Jowar (Sorghum)', 3180),
    ('Ragi', 'Ragi (Finger Millet)', 3846),
    ('Kodo', 'Kodo Millet', 2500),
    ('Kutki', 'Kutki (Little Millet)', 2500),
    ('Barnyard', 'Barnyard Millet', 2500),
    ('Browntop', 'Browntop Millet', 2500),
    ('Proso', 'Proso Millet', 2500),
    ('Foxtail', 'Foxtail Millet', 2500),
    ('Rice', 'Rice', 2183),
    ('Wheat', 'Wheat', 2275)
]

# Major states for specific millets (approx production in TONS)
REALISTIC_PRODUCTION = {
    'Bajra': {
        'Rajasthan': 4500000, 'Uttar Pradesh': 2000000, 'Haryana': 1100000,
        'Gujarat': 1000000, 'Maharashtra': 700000, 'Madhya Pradesh': 300000, 'Karnataka': 250000
    },
    'Jowar': {
        'Maharashtra': 1700000, 'Karnataka': 900000, 'Rajasthan': 500000,
        'Tamil Nadu': 400000, 'Andhra Pradesh': 250000, 'Uttar Pradesh': 200000
    },
    'Ragi': {
        'Karnataka': 1500000, 'Tamil Nadu': 300000, 'Uttarakhand': 150000,
        'Maharashtra': 100000, 'Andhra Pradesh': 90000, 'Odisha': 80000
    },
    # Small millets are generally low, highest in MP, Chhattisgarh, Uttarakhand, TN
    'Small_Millets': {
        'Madhya Pradesh': 300000, 'Chhattisgarh': 150000, 'Uttarakhand': 100000,
        'Maharashtra': 50000, 'Tamil Nadu': 40000, 'Andhra Pradesh': 30000, 'Odisha': 20000
    }
}

production_data = []
demand_data = []

timestamp = datetime.now().isoformat()
demand_id = 1.0

for state in STATES:
    pop = STATE_POPULATION.get(state, 10) * 1000000
    
    for short_name, crop_name, msp in MILLETS:
        # Determine base production dynamically
        if short_name in ['Bajra', 'Jowar', 'Ragi']:
            base_prod = REALISTIC_PRODUCTION[short_name].get(state, np.random.uniform(500, 5000))
        elif short_name in ['Rice', 'Wheat']:
            base_prod = np.random.uniform(50000, 500000)
        else:
            base_prod = REALISTIC_PRODUCTION['Small_Millets'].get(state, np.random.uniform(100, 2000)) / 6 # split among 6 small millets
        
        # Add random 10-15% variance for current year
        variance = np.random.uniform(0.85, 1.15)
        current_prod = base_prod * variance
        
        # Calculate Area sown (Yield across India varies from 0.8 to 1.5 tons/ha)
        base_yield = np.random.uniform(0.8, 1.4)
        area_sown_last_year = base_prod / base_yield
        area_sown_current = current_prod / base_yield
        
        growth_rate = ((area_sown_current - area_sown_last_year) / max(1, area_sown_last_year)) * 100
        prod_2yr = base_prod * np.random.uniform(0.9, 1.1)
        prod_growth = ((base_prod - prod_2yr) / max(1, prod_2yr)) * 100
        
        # === YIELD MULTIPLIERS BY STATE ===
        base = 1.0
        if crop_name == "Bajra (Pearl Millet)":
            if state in ["Rajasthan"]: base = 4.5
            elif state in ["Uttar Pradesh", "Haryana", "Gujarat"]: base = 2.0
            elif state in ["Maharashtra"]: base = 1.5
            elif "Arunachal" in state or "Sikkim" in state or "Mizoram" in state: base = 0.05
        elif crop_name == "Jowar (Sorghum)":
            if state in ["Maharashtra"]: base = 4.0
            elif state in ["Karnataka", "Tamil Nadu", "Andhra Pradesh"]: base = 2.0
        elif crop_name == "Ragi (Finger Millet)":
            if state in ["Karnataka"]: base = 3.5
            elif state in ["Tamil Nadu", "Uttarakhand"]: base = 1.5
        elif crop_name == "Rice":
            if state in ["West Bengal", "Uttar Pradesh", "Punjab", "Andhra Pradesh"]: base = 15.0  # Massive scalable growth
            elif state in ["Goa", "Sikkim"]: base = 0.5
            else: base = 3.0
        elif crop_name == "Wheat":
            if state in ["Uttar Pradesh", "Madhya Pradesh", "Punjab", "Haryana"]: base = 15.0     # Massive scalable growth
            elif state in ["Kerala", "Tamil Nadu"]: base = 0.1 # Very little wheat grown down south
            else: base = 2.0
        else:
            # Small millets
            if state in ["Madhya Pradesh", "Chhattisgarh", "Odisha", "Jharkhand"]: base = 1.5
        
        current_prod *= base
        area_sown_current *= base

        # Environmental data approximations
        is_desert = state == "Rajasthan"
        is_coastal = state in ["Kerala", "Goa", "Odisha", "West Bengal", "Andhra Pradesh", "Tamil Nadu", "Maharashtra", "Karnataka"]
        
        rain = np.random.uniform(150, 400) if is_desert else np.random.uniform(600, 1500)
        if is_coastal: rain += 500
            
        temp = np.random.uniform(25, 35) if is_desert else np.random.uniform(22, 30)
        
        production_data.append({
            'timestamp': timestamp,
            'state': state,
            'crop': crop_name,
            'area_sown_current_ha': area_sown_current,
            'area_sown_last_year_ha': area_sown_last_year,
            'area_growth_rate_pct': growth_rate,
            'production_last_year_tons': base_prod,
            'production_2yr_back_tons': prod_2yr,
            'production_growth_rate_pct': prod_growth,
            'total_rainfall_mm': rain,
            'rainfall_deviation_pct': np.random.uniform(-15, 15),
            'avg_temp_c': temp,
            'max_temp_c': temp + 6,
            'min_temp_c': temp - 5,
            'avg_humidity_pct': np.random.uniform(30, 60) if is_desert else np.random.uniform(50, 85),
            'extreme_heat_days': int(np.random.uniform(5, 20) if is_desert else np.random.uniform(0, 5)),
            'extreme_rain_days': int(np.random.uniform(0, 2) if is_desert else np.random.uniform(1, 10)),
            'drought_index': np.random.uniform(-4, 0),
            'predicted_production_tons': current_prod,
            'weather_source': 'IMD Historical Avg',
            'weather_fetched_at': timestamp
        })
        
        # DEMAND CALCULATION
        # Consumption of millets correlates heavily with production regions natively
        if short_name in ['Bajra', 'Jowar', 'Ragi']:
            if current_prod > 50000:
                # If they produce a lot, they consume a lot, but demand might slightly lag or exceed
                demand = current_prod * np.random.uniform(0.7, 1.25)
            else:
                # Modest demand elsewhere based on population
                demand = (pop * 0.05) * np.random.uniform(0.5, 2.0) / 1000 # 50g per person per year? Very low in non-native states
        else:
            # Small millets have a booming health food market pan-India
            demand = (pop * 0.01) * np.random.uniform(1.0, 3.0) / 1000
            
            # Additional high demand if produced locally
            if current_prod > 5000:
                demand += current_prod * np.random.uniform(0.6, 1.1)

        demand_data.append({
            'id': demand_id,
            'run_id': 'run_realistic',
            'created_at': timestamp,
            'target_year': 2026,
            'state': state,
            'commodity': short_name,
            'population': pop,
            'population_growth_pct': np.random.uniform(1.0, 2.0),
            'urbanization_rate': np.random.uniform(25, 55),
            'avg_mandi_price': msp * np.random.uniform(0.9, 1.3),
            'msp': msp,
            'price_change_pct': np.random.uniform(-5, 15),
            'export_quantity_tons': current_prod * 0.05,
            'import_quantity_tons': 0,
            'global_price_index': 160,
            'processing_industry_demand': demand * 0.15,
            'govt_procurement_target': current_prod * 0.10,
            'predicted_demand_tons': demand,
            'pop_source': 'Census Estimates',
            'mandi_source': 'Agmarknet Avg',
            'gpi_source': 'FAO'
        })
        demand_id += 1

pd.DataFrame(production_data).to_csv('production.csv', index=False)
pd.DataFrame(demand_data).to_csv('demaind_prediction.csv', index=False)

print(f"Generated {len(production_data)} highly realistic production records.")
print(f"Generated {len(demand_data)} highly realistic demand records.")
