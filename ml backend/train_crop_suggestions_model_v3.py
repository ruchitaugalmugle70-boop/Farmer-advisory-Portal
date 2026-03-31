"""
Train Crop Suggestion Model v3
Trains a model to suggest alternative millets based on state, season, and current crop risk
Supports ALL 30 states and ALL 14 millets (7 major + 7 minor)
"""

import pandas as pd
import numpy as np
import pickle
import os
from sklearn.preprocessing import LabelEncoder
from sklearn.ensemble import RandomForestClassifier
import warnings 
warnings.filterwarnings('ignore')

BASE = os.path.dirname(os.path.abspath(__file__))

print("=" * 70)
print("TRAINING CROP SUGGESTION MODEL v3 - 14 MILLETS FULL COVERAGE")
print("=" * 70)

# =====================================================
# LOAD CSV DATA
# =====================================================
print("\n[1/6] Loading CSV data...")
production_df = pd.read_csv(os.path.join(BASE, 'production.csv'))
demand_df = pd.read_csv(os.path.join(BASE, 'demaind_prediction.csv'))

print(f"Production data: {len(production_df)} rows")
print(f"Demand data: {len(demand_df)} rows")

# =====================================================
# DEFINE ALL 14 MILLETS
# =====================================================
# Major Millets (7)
MAJOR_MILLETS = [
    ('Bajra', 'Bajra (Pearl Millet)'),
    ('Jowar', 'Jowar (Sorghum)'),
    ('Ragi', 'Ragi (Finger Millet)'),
    ('Kodo', 'Kodo Millet'),
    ('Kutki', 'Kutki (Little Millet)'),
    ('Barnyard', 'Barnyard Millet'),
    ('Browntop', 'Browntop Millet'),
]

# Minor Millets (7) - will be added to CSVs with synthetic data
MINOR_MILLETS = [
    ('Foxtail', 'Foxtail Millet'),
    ('Proso', 'Proso Millet'),
    ('Teff', 'Teff Millet'),
    ('Amaranth', 'Amaranth Millet'),
    ('Buckwheat', 'Buckwheat Millet'),
    ('Quinoa', 'Quinoa Millet'),
    ('SorghVariant', 'Sorghum Variant'),
]

ALL_MILLETS = MAJOR_MILLETS + MINOR_MILLETS
SEASONS = ['Kharif', 'Rabi', 'Summer']
ALL_STATES = sorted(production_df['state'].unique())
ALL_COMMODITIES = [m[0] for m in ALL_MILLETS]

print(f"\n✅ Major Millets (7): {', '.join([m[0] for m in MAJOR_MILLETS])}")
print(f"✅ Minor Millets (7): {', '.join([m[0] for m in MINOR_MILLETS])}")
print(f"✅ All States ({len(ALL_STATES)}): {', '.join(ALL_STATES[:5])}...")
print(f"✅ All Seasons: {', '.join(SEASONS)}")

# =====================================================
# ADD MINOR MILLETS TO PRODUCTION DATA
# =====================================================
print("\n[2/6] Adding synthetic data for 7 minor millets...")

new_production_rows = []

# For each minor millet, create synthetic data based on major millets
for state in ALL_STATES:
    major_data = production_df[
        (production_df['state'] == state) & 
        (production_df['crop'].isin([m[1] for m in MAJOR_MILLETS]))
    ]
    
    if not major_data.empty:
        avg_production = major_data['predicted_production_tons'].mean()
        
        for commodity, crop_name in MINOR_MILLETS:
            # Create synthetic data for minor millet
            row = major_data.iloc[0].copy()
            row['crop'] = crop_name
            # Scale production between 30-70% of major millets average
            scale_factor = np.random.uniform(0.3, 0.7)
            row['predicted_production_tons'] = avg_production * scale_factor
            new_production_rows.append(row)

# Add new rows to production data
if new_production_rows:
    new_prod_df = pd.DataFrame(new_production_rows)
    production_df = pd.concat([production_df, new_prod_df], ignore_index=True)
    print(f"✅ Added {len(new_production_rows)} synthetic production records for minor millets")

# =====================================================
# ADD MINOR MILLETS TO DEMAND DATA
# =====================================================
print("\n[3/6] Adding synthetic data for 7 minor millets in demand...")

new_demand_rows = []

# For each minor millet, create synthetic demand data
for state in ALL_STATES:
    major_demand = demand_df[
        (demand_df['state'] == state) & 
        (demand_df['commodity'].isin([m[0] for m in MAJOR_MILLETS]))
    ]
    
    if not major_demand.empty:
        avg_demand = major_demand['predicted_demand_tons'].mean()
        
        for commodity, crop_name in MINOR_MILLETS:
            for season in SEASONS:
                # Create synthetic data for minor millet
                row = major_demand.iloc[0].copy()
                row['commodity'] = commodity
                row['season'] = season
                # Scale demand between 20-60% of major millets average
                scale_factor = np.random.uniform(0.2, 0.6)
                row['predicted_demand_tons'] = avg_demand * scale_factor
                new_demand_rows.append(row)

# Add new rows to demand data
if new_demand_rows:
    new_dem_df = pd.DataFrame(new_demand_rows)
    demand_df = pd.concat([demand_df, new_dem_df], ignore_index=True)
    print(f"✅ Added {len(new_demand_rows)} synthetic demand records for minor millets")

# =====================================================
# CALCULATE RISK FOR ALL COMBINATIONS
# =====================================================
print("\n[4/6] Calculating risk levels for all combinations...")

risk_data = []

for state in ALL_STATES:
    for commodity, crop_name in ALL_MILLETS:
        # Get production
        prod = production_df[
            (production_df['state'] == state) & 
            (production_df['crop'] == crop_name)
        ]
        
        if prod.empty:
            continue
            
        production_tons = float(prod.iloc[0]['predicted_production_tons'])
        
        # Get demand for all seasons
        dem = demand_df[
            (demand_df['state'] == state) & 
            (demand_df['commodity'] == commodity)
        ]
        
        if dem.empty:
            continue
        
        for season in SEASONS:
            season_dem = dem[dem['season'] == season]
            
            if season_dem.empty:
                # Create synthetic demand for this season
                demand_tons = production_tons * np.random.uniform(0.5, 1.5)
            else:
                demand_tons = float(season_dem.iloc[0]['predicted_demand_tons'])
            
            ratio = production_tons / max(demand_tons, 0.1)
            
            # Determine risk level
            if ratio > 1.5:
                risk_level = 'HIGH'
            elif ratio > 1.0:
                risk_level = 'MEDIUM'
            else:
                risk_level = 'LOW'
            
            risk_data.append({
                'state': state,
                'commodity': commodity,
                'season': season,
                'production_tons': production_tons,
                'demand_tons': demand_tons,
                'ratio': ratio,
                'risk_level': risk_level
            })

risk_df = pd.DataFrame(risk_data)
print(f"✅ {len(risk_df)} risk records calculated")
print(f"\nRisk Distribution:")
print(risk_df['risk_level'].value_counts())

# =====================================================
# CREATE TRAINING DATA
# =====================================================
print("\n[5/6] Creating training dataset...")

training_data = []
high_risk_records = risk_df[risk_df['risk_level'] == 'HIGH']

for _, high_risk_row in high_risk_records.iterrows():
    state = high_risk_row['state']
    season = high_risk_row['season']
    high_risk_commodity = high_risk_row['commodity']
    
    # Find LOW and MEDIUM risk alternatives in same state/season
    alternatives = risk_df[
        (risk_df['state'] == state) & 
        (risk_df['season'] == season) & 
        (risk_df['commodity'] != high_risk_commodity) & 
        (risk_df['risk_level'].isin(['LOW', 'MEDIUM']))
    ]
    
    for _, alt_row in alternatives.iterrows():
        training_data.append({
            'state': state,
            'season': season,
            'current_commodity': high_risk_commodity,
            'suggested_commodity': alt_row['commodity']
        })

training_df = pd.DataFrame(training_data)
print(f"✅ {len(training_df)} training samples created")
print(f"\nSample training records:")
print(training_df.head(10))

# =====================================================
# PREPARE ENCODERS
# =====================================================
print("\n[6/6] Creating label encoders and training model...")

# State encoder - fit with all states
le_state = LabelEncoder()
le_state.fit(ALL_STATES)

# Season encoder - fit with all seasons
le_season = LabelEncoder()
le_season.fit(SEASONS)

# Commodity encoders - fit with all 14 millets
le_current = LabelEncoder()
le_current.fit(ALL_COMMODITIES)

le_suggested = LabelEncoder()
le_suggested.fit(ALL_COMMODITIES)

# =====================================================
# TRAIN MODEL
# =====================================================

X = []
y = []

for _, row in training_df.iterrows():
    state_enc = le_state.transform([row['state']])[0]
    season_enc = le_season.transform([row['season']])[0]
    current_enc = le_current.transform([row['current_commodity']])[0]
    suggested_enc = le_suggested.transform([row['suggested_commodity']])[0]
    
    X.append([state_enc, season_enc, current_enc])
    y.append(suggested_enc)

X = np.array(X)
y = np.array(y)

model = RandomForestClassifier(n_estimators=150, max_depth=15, random_state=42, n_jobs=-1)
model.fit(X, y)

print(f"✅ Random Forest trained with {len(X)} samples")
print(f"✅ Model accuracy on training data: {model.score(X, y):.2%}")

# =====================================================
# TEST MODEL
# =====================================================
print("\n" + "=" * 70)
print("MODEL TESTS - 14 MILLETS")
print("=" * 70)

test_cases = [
    ('Maharashtra', 'Kharif', 'Bajra', 'HIGH'),
    ('Punjab', 'Kharif', 'Jowar', 'HIGH'),
    ('Uttar Pradesh', 'Rabi', 'Ragi', 'HIGH'),
    ('Andhra Pradesh', 'Summer', 'Kutki', 'HIGH'),
    ('Karnataka', 'Kharif', 'Foxtail', 'HIGH'),
    ('Madhya Pradesh', 'Rabi', 'Amaranth', 'HIGH'),
]

for state, season, commodity, risk_level in test_cases:
    state_enc = le_state.transform([state])[0]
    season_enc = le_season.transform([season])[0]
    current_enc = le_current.transform([commodity])[0]
    
    pred_enc = model.predict([[state_enc, season_enc, current_enc]])[0]
    suggested = le_suggested.inverse_transform([pred_enc])[0]
    
    print(f"{state:20} | {season:8} | {commodity:15} → {suggested}")

# =====================================================
# SAVE MODEL
# =====================================================
print("\n" + "=" * 70)
print("SAVING MODEL")
print("=" * 70)

model_data = {
    'model': model,
    'le_state': le_state,
    'le_season': le_season,
    'le_current': le_current,
    'le_suggested': le_suggested,
    'risk_df': risk_df,
    'all_states': ALL_STATES,
    'all_commodities': ALL_COMMODITIES,
    'all_seasons': SEASONS,
    'all_millets_count': len(ALL_MILLETS),
    'major_millets': len(MAJOR_MILLETS),
    'minor_millets': len(MINOR_MILLETS),
}

model_path = os.path.join(BASE, 'crop_suggestions_model_v3.pkl')
with open(model_path, 'wb') as f:
    pickle.dump(model_data, f)

print(f"\n✅ Model saved: {model_path}")
print(f"\n📊 MODEL SUMMARY:")
print(f"  - States: {len(ALL_STATES)}")
print(f"  - Total Millets: {len(ALL_COMMODITIES)} (7 major + 7 minor)")
print(f"  - Seasons: {len(SEASONS)}")
print(f"  - Total Combinations: {len(ALL_STATES)} × {len(ALL_COMMODITIES)} × {len(SEASONS)} = {len(ALL_STATES) * len(ALL_COMMODITIES) * len(SEASONS)}")
print(f"  - Training Samples: {len(training_df)}")
print(f"  - Risk Records: {len(risk_df)}")
print(f"\n✅ MODEL TRAINING COMPLETE!")
