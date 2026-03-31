"""
Train Crop Suggestion Model
Trains a model to suggest alternative millets based on state, season, and current crop risk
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

print("=" * 60)
print("TRAINING CROP SUGGESTION MODEL")
print("=" * 60)

# =====================================================
# LOAD CSV DATA
# =====================================================
print("\n[1/4] Loading CSV data...")
production_df = pd.read_csv(os.path.join(BASE, 'production.csv'))
demand_df = pd.read_csv(os.path.join(BASE, 'demaind_prediction.csv'))

print(f"Production data: {len(production_df)} rows")
print(f"Demand data: {len(demand_df)} rows")

# =====================================================
# DEFINE MILLETS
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

# =====================================================
# CALCULATE RISK FOR EACH MILLET IN EACH STATE
# =====================================================
print("\n[2/4] Calculating risk levels for all millet-state combinations...")

risk_data = []
states = sorted(production_df['state'].unique())

print(f"✅ Training for {len(states)} states")
print(f"✅ Training for {len(MILLETS)} millets")
print(f"✅ States: {', '.join(states[:10])}{'...' if len(states) > 10 else ''}")

for state in states:
    for commodity, crop_name in MILLETS:
        # Get production
        prod = production_df[
            (production_df['state'] == state) & 
            (production_df['crop'] == crop_name)  # Exact match
        ]
        
        if prod.empty:
            continue
            
        production_tons = float(prod.iloc[0]['predicted_production_tons'])
        
        # Get demand
        dem = demand_df[
            (demand_df['state'] == state) & 
            (demand_df['commodity'] == commodity)  # Exact match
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
        
        # Add for each season (simplified: same risk across seasons)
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
print(f"Generated {len(risk_df)} risk records")

if len(risk_df) == 0:
    print("⚠️ WARNING: No risk data generated!")
    print("Checking data alignment...")
    print(f"Sample production crops: {production_df['crop'].head(10).tolist()}")
    print(f"Sample demand commodities: {demand_df['commodity'].head(10).tolist()}")

# =====================================================
# CREATE TRAINING DATA
# =====================================================
print("\n[3/4] Creating training dataset...")

# Training data: given state + season + HIGH risk commodity, 
# what are better alternatives (LOW/MEDIUM risk)?
training_data = []

for state in states:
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
        
        # If no LOW/MEDIUM alternatives, use any other millet as alternative
        if low_med_risk.empty:
            low_med_risk = state_season_data[state_season_data['risk'] != 'HIGH']
        
        # For each HIGH risk commodity, create training samples
        for _, high_row in high_risk.iterrows():
            current_commodity = high_row['commodity']
            
            # Alternative suggestions (LOW or MEDIUM risk, or any other)
            for _, alt_row in low_med_risk.iterrows():
                alt_commodity = alt_row['commodity']
                
                if current_commodity != alt_commodity:
                    training_data.append({
                        'state': state,
                        'season': season,
                        'current_commodity': current_commodity,
                        'current_risk': high_row['risk'],
                        'suggested_commodity': alt_commodity,
                        'suggested_risk': alt_row['risk'],
                        'suggested_ratio': alt_row['ratio']
                    })

train_df = pd.DataFrame(training_data)
print(f"Created {len(train_df)} training samples")

if len(train_df) == 0:
    print("⚠️ WARNING: No training data generated! Falling back to simple rule-based system.")
    
    # Fallback: create a JSON mapping
    fallback_suggestions = {}
    
    for state in states:
        fallback_suggestions[state] = {}
        for season in SEASONS:
            state_season = risk_df[
                (risk_df['state'] == state) & 
                (risk_df['season'] == season)
            ]
            
            low_med = state_season[
                state_season['risk'].isin(['LOW', 'MEDIUM'])
            ]['commodity'].unique().tolist()
            
            fallback_suggestions[state][season] = low_med
    
    # Save fallback
    with open(os.path.join(BASE, 'crop_suggestions_fallback.pkl'), 'wb') as f:
        pickle.dump(fallback_suggestions, f)
    print("✅ Saved fallback suggestion mapping")

else:
    # =====================================================
    # TRAIN MODEL
    # =====================================================
    print("\n[4/4] Training Random Forest model...")
    
    # Encode features
    le_state = LabelEncoder()
    le_season = LabelEncoder()
    le_current = LabelEncoder()
    le_suggested = LabelEncoder()
    
    train_df['state_encoded'] = le_state.fit_transform(train_df['state'])
    train_df['season_encoded'] = le_season.fit_transform(train_df['season'])
    train_df['current_encoded'] = le_current.fit_transform(train_df['current_commodity'])
    train_df['suggested_encoded'] = le_suggested.fit_transform(train_df['suggested_commodity'])
    
    # Features and target
    X = train_df[['state_encoded', 'season_encoded', 'current_encoded']]
    y = train_df['suggested_encoded']
    
    # Train model
    model = RandomForestClassifier(n_estimators=100, random_state=42, max_depth=10)
    model.fit(X, y)
    
    # =====================================================
    # SAVE MODEL AND ENCODERS
    # =====================================================
    model_data = {
        'model': model,
        'le_state': le_state,
        'le_season': le_season,
        'le_current': le_current,
        'le_suggested': le_suggested,
        'commodities': le_suggested.classes_,
        'risk_df': risk_df
    }
    
    with open(os.path.join(BASE, 'crop_suggestions_model.pkl'), 'wb') as f:
        pickle.dump(model_data, f)
    
    print("✅ Model trained and saved successfully!")
    
    # =====================================================
    # TEST MODEL
    # =====================================================
    print("\n" + "=" * 60)
    print("MODEL TEST RESULTS")
    print("=" * 60)
    
    # Get a valid state from training data
    valid_states = train_df['state'].unique()
    test_state = valid_states[0] if len(valid_states) > 0 else 'Maharashtra'
    test_season = 'Kharif'
    test_commodity = 'Bajra'
    
    print(f"\n🌾 Testing: {test_state} | Season: {test_season} | Current: {test_commodity}")
    print(f"\nAlternative suggestions:")
    
    try:
        state_encoded = le_state.transform([test_state])[0]
        season_encoded = le_season.transform([test_season])[0]
        current_encoded = le_current.transform([test_commodity])[0]
        
        X_test = np.array([[state_encoded, season_encoded, current_encoded]])
        
        # Get predictions
        suggestions_encoded = model.predict(X_test)
        suggestions = le_suggested.inverse_transform(suggestions_encoded)
        
        for suggestion in suggestions[:5]:  # Top 5 suggestions
            sugg_risk = risk_df[
                (risk_df['state'] == test_state) & 
                (risk_df['season'] == test_season) & 
                (risk_df['commodity'] == suggestion)
            ]['risk'].values
            
            if len(sugg_risk) > 0:
                print(f"  ✓ {suggestion} (Risk: {sugg_risk[0]})")
    except Exception as e:
        print(f"  Note: Could not generate suggestions ({str(e)})")
    
    print("\n" + "=" * 60)
    print("✅ TRAINING COMPLETE")
    print("=" * 60)

print("\nModel files saved:")
print(f"  - crop_suggestions_model.pkl")
print(f"  - crop_suggestions_fallback.pkl")
print("\nReady to use in Flask backend!")
