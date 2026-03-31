"""
Train Crop Suggestion Model v2
Trains a model to suggest alternative millets based on state, season, and current crop risk
Supports ALL states and ALL millets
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
print("TRAINING CROP SUGGESTION MODEL v2 - FULL COVERAGE")
print("=" * 70)

# =====================================================
# LOAD CSV DATA
# =====================================================
print("\n[1/5] Loading CSV data...")
production_df = pd.read_csv(os.path.join(BASE, 'production.csv'))
demand_df = pd.read_csv(os.path.join(BASE, 'demaind_prediction.csv'))

print(f"Production data: {len(production_df)} rows")
print(f"Demand data: {len(demand_df)} rows")

# =====================================================
# DEFINE MILLETS AND GET ALL STATES
# =====================================================
MILLETS = [
    ('Bajra', 'Bajra (Pearl Millet)'),
    ('Jowar', 'Jowar (Sorghum)'),
    ('Ragi', 'Ragi (Finger Millet)'),
    ('Kodo', 'Kodo Millet'),
    ('Kutki', 'Kutki (Little Millet)'),
    ('Barnyard', 'Barnyard Millet'),
    ('Browntop', 'Browntop Millet'),
]

SEASONS = ['Kharif', 'Rabi', 'Summer']
ALL_STATES = sorted(production_df['state'].unique())
ALL_COMMODITIES = [m[0] for m in MILLETS]

print(f"\n✅ All States ({len(ALL_STATES)}): {', '.join(ALL_STATES[:5])}...")
print(f"✅ All Millets ({len(ALL_COMMODITIES)}): {', '.join(ALL_COMMODITIES)}")
print(f"✅ All Seasons: {', '.join(SEASONS)}")

# =====================================================
# CALCULATE RISK FOR ALL COMBINATIONS
# =====================================================
print("\n[2/5] Calculating risk levels for all combinations...")

risk_data = []

for state in ALL_STATES:
    for commodity, crop_name in MILLETS:
        # Get production
        prod = production_df[
            (production_df['state'] == state) & 
            (production_df['crop'] == crop_name)
        ]
        
        if prod.empty:
            continue
            
        production_tons = float(prod.iloc[0]['predicted_production_tons'])
        
        # Get demand
        dem = demand_df[
            (demand_df['state'] == state) & 
            (demand_df['commodity'] == commodity)
        ]
        
        if dem.empty:
            continue
            
        demand_tons = float(dem.iloc[0]['predicted_demand_tons'])
        
        # Calculate risk
        if demand_tons > 0:
            ratio = production_tons / demand_tons
            if ratio < 0.8:
                risk = 'LOW'
            elif ratio < 1.2:
                risk = 'MEDIUM'
            else:
                risk = 'HIGH'
        else:
            risk = 'UNKNOWN'
        
        # Add for each season
        for season in SEASONS:
            risk_data.append({
                'state': state,
                'commodity': commodity,
                'season': season,
                'production': production_tons,
                'demand': demand_tons,
                'ratio': ratio if demand_tons > 0 else 0,
                'risk': risk
            })

risk_df = pd.DataFrame(risk_data)
print(f"✅ Generated {len(risk_df)} risk records")

if len(risk_df) == 0:
    print("❌ ERROR: No risk data generated!")
    exit(1)

# =====================================================
# CREATE TRAINING DATA WITH ALL STATE-SEASON COMBINATIONS
# =====================================================
print("\n[3/5] Creating training dataset...")

training_data = []

for state in ALL_STATES:
    for season in SEASONS:
        state_season_data = risk_df[
            (risk_df['state'] == state) & 
            (risk_df['season'] == season)
        ]
        
        if state_season_data.empty:
            continue
        
        # Find HIGH risk millets
        high_risk = state_season_data[state_season_data['risk'] == 'HIGH']
        low_med_risk = state_season_data[state_season_data['risk'].isin(['LOW', 'MEDIUM'])]
        
        # If no LOW/MEDIUM alternatives, use the one with lowest risk/ratio
        if low_med_risk.empty:
            low_med_risk = state_season_data.nsmallest(1, 'ratio')
        
        # For each HIGH risk commodity, suggest LOW/MEDIUM alternatives
        for _, high_row in high_risk.iterrows():
            current_commodity = high_row['commodity']
            
            for _, alt_row in low_med_risk.iterrows():
                alt_commodity = alt_row['commodity']
                
                if current_commodity != alt_commodity:
                    training_data.append({
                        'state': state,
                        'season': season,
                        'current_commodity': current_commodity,
                        'suggested_commodity': alt_commodity
                    })

train_df = pd.DataFrame(training_data)
print(f"✅ Created {len(train_df)} training samples")

if len(train_df) == 0:
    print("❌ ERROR: No training samples generated!")
    exit(1)

# =====================================================
# CREATE LABEL ENCODERS FOR ALL POSSIBLE VALUES
# =====================================================
print("\n[4/5] Creating label encoders...")

# Use all possible values, not just those in training data
le_state = LabelEncoder()
le_season = LabelEncoder()
le_current = LabelEncoder()
le_suggested = LabelEncoder()

# Fit with all possible values
le_state.fit(ALL_STATES)
le_season.fit(SEASONS)
le_current.fit(ALL_COMMODITIES)
le_suggested.fit(ALL_COMMODITIES)

print(f"✅ State encoder: {len(le_state.classes_)} classes")
print(f"✅ Season encoder: {len(le_season.classes_)} classes")
print(f"✅ Commodity encoder: {len(le_current.classes_)} classes")

# Encode training data
train_df['state_encoded'] = le_state.transform(train_df['state'])
train_df['season_encoded'] = le_season.transform(train_df['season'])
train_df['current_encoded'] = le_current.transform(train_df['current_commodity'])
train_df['suggested_encoded'] = le_suggested.transform(train_df['suggested_commodity'])

# =====================================================
# TRAIN RANDOM FOREST MODEL
# =====================================================
print("\n[5/5] Training Random Forest model...")

X = train_df[['state_encoded', 'season_encoded', 'current_encoded']]
y = train_df['suggested_encoded']

model = RandomForestClassifier(
    n_estimators=100,
    max_depth=10,
    random_state=42,
    n_jobs=-1
)

model.fit(X, y)

print(f"✅ Model trained successfully!")
print(f"   Estimators: {model.n_estimators}")
print(f"   Max depth: {model.max_depth}")

# =====================================================
# SAVE MODEL AND ENCODERS
# =====================================================
print("\n[6/6] Saving model and encoders...")

model_data = {
    'model': model,
    'le_state': le_state,
    'le_season': le_season,
    'le_current': le_current,
    'le_suggested': le_suggested,
    'risk_df': risk_df,
    'all_states': ALL_STATES,
    'all_commodities': ALL_COMMODITIES,
    'all_seasons': SEASONS
}

with open(os.path.join(BASE, 'crop_suggestions_model.pkl'), 'wb') as f:
    pickle.dump(model_data, f)

print(f"✅ Saved: crop_suggestions_model.pkl ({os.path.getsize(os.path.join(BASE, 'crop_suggestions_model.pkl')) / 1024:.1f} KB)")

# =====================================================
# TEST MODEL
# =====================================================
print("\n" + "=" * 70)
print("MODEL TEST")
print("=" * 70)

test_cases = [
    ('Maharashtra', 'Kharif', 'Bajra'),
    ('Punjab', 'Kharif', 'Jowar'),
    ('Uttar Pradesh', 'Rabi', 'Ragi'),
    ('Andhra Pradesh', 'Summer', 'Kutki'),
]

for state, season, commodity in test_cases:
    try:
        if state in le_state.classes_ and commodity in le_current.classes_ and season in le_season.classes_:
            state_enc = le_state.transform([state])[0]
            season_enc = le_season.transform([season])[0]
            commodity_enc = le_current.transform([commodity])[0]
            
            X_test = np.array([[state_enc, season_enc, commodity_enc]])
            pred_enc = model.predict(X_test)[0]
            pred_commodity = le_suggested.inverse_transform([pred_enc])[0]
            
            print(f"✅ {state} | {season} | {commodity} → {pred_commodity}")
        else:
            print(f"⚠️ {state} | {season} | {commodity} → Skipped (missing in encoder)")
    except Exception as e:
        print(f"❌ {state} | {season} | {commodity} → Error: {e}")

print("\n" + "=" * 70)
print("✅ TRAINING COMPLETE - FULL COVERAGE ENABLED!")
print("=" * 70)
print(f"\n📊 Summary:")
print(f"  States: {len(ALL_STATES)} (all supported)")
print(f"  Millets: {len(ALL_COMMODITIES)} (all supported)")
print(f"  Seasons: {len(SEASONS)} (all supported)")
print(f"  Training samples: {len(train_df)}")
print(f"  Risk records: {len(risk_df)}")
print(f"\nReady for production!")
