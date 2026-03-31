import pandas as pd
import numpy as np
import pickle
import os
from sklearn.preprocessing import LabelEncoder
from sklearn.ensemble import RandomForestClassifier
import warnings
warnings.filterwarnings('ignore')

BASE = os.path.dirname(os.path.abspath(__file__))

print("============================================================")
print("TRAINING NATIONAL CROP SUGGESTION MODEL (WITH WEATHER)")
print("============================================================")

prod_df = pd.read_csv(os.path.join(BASE, 'production.csv'))
dem_df = pd.read_csv(os.path.join(BASE, 'demaind_prediction.csv'))

SEASONS = ['Kharif', 'Rabi', 'Summer']
MILLETS = prod_df['crop'].unique()
STATES = prod_df['state'].unique()

print(f"Loaded {len(STATES)} States and {len(MILLETS)} Millets.")

risk_data = []

# Map names for joining
short_name_map = {
    'Bajra (Pearl Millet)': 'Bajra',
    'Jowar (Sorghum)': 'Jowar',
    'Ragi (Finger Millet)': 'Ragi',
    'Kodo Millet': 'Kodo',
    'Kutki (Little Millet)': 'Kutki',
    'Barnyard Millet': 'Barnyard',
    'Browntop Millet': 'Browntop',
    'Proso Millet': 'Proso',
    'Foxtail Millet': 'Foxtail'
}

for state in STATES:
    for crop in MILLETS:
        p_row = prod_df[(prod_df['state'] == state) & (prod_df['crop'] == crop)]
        if p_row.empty: continue
        
        short_name = short_name_map.get(crop, crop.split()[0])
        d_row = dem_df[(dem_df['state'] == state) & (dem_df['commodity'] == short_name)]
        if d_row.empty: continue
        
        prod_tons = float(p_row.iloc[0]['predicted_production_tons'])
        dem_tons = float(d_row.iloc[0]['predicted_demand_tons'])
        
        temp = float(p_row.iloc[0]['avg_temp_c'])
        rain = float(p_row.iloc[0]['total_rainfall_mm'])
        humid = float(p_row.iloc[0]['avg_humidity_pct'])
        
        ratio = prod_tons / dem_tons if dem_tons > 0 else 0
        if ratio < 0.8: risk = 'LOW'
        elif ratio < 1.2: risk = 'MEDIUM'
        else: risk = 'HIGH'
        
        for season in SEASONS:
            risk_data.append({
                'state': state,
                'season': season,
                'commodity': short_name,
                'temp': temp,
                'rain': rain,
                'humid': humid,
                'production': prod_tons,
                'demand': dem_tons,
                'ratio': ratio,
                'risk': risk
            })

risk_df = pd.DataFrame(risk_data)
print(f"Generated {len(risk_df)} risk records.")

# Prepare training data (HIGH risk -> LOW/MED risk suggestions)
training_data = []

for state in STATES:
    for season in SEASONS:
        subset = risk_df[(risk_df['state'] == state) & (risk_df['season'] == season)]
        if subset.empty: continue
        
        high_risk = subset[subset['risk'] == 'HIGH']
        low_med = subset[subset['risk'].isin(['LOW', 'MEDIUM'])]
        
        # If no HIGH risk crops, treat MEDIUM risk crops as candidates for improvement
        sources = high_risk
        if sources.empty:
            sources = subset[subset['risk'] == 'MEDIUM']
            low_med = subset[subset['risk'] == 'LOW']
            if low_med.empty:
                # Fallback: if only MEDIUM exists, suggest other MEDIUMs
                low_med = subset[subset['risk'] == 'MEDIUM']
            
        for _, h_row in sources.iterrows():
            for _, lm_row in low_med.iterrows():
                if h_row['commodity'] != lm_row['commodity']:
                    training_data.append({
                        'state': state,
                        'season': season,
                        'current_commodity': h_row['commodity'],
                        'temperature': h_row['temp'],
                        'rainfall': h_row['rain'],
                        'humidity': h_row['humid'],
                        'suggested_commodity': lm_row['commodity']
                    })

train_df = pd.DataFrame(training_data)
print(f"Created {len(train_df)} training samples.")

le_state = LabelEncoder()
le_season = LabelEncoder()
le_current = LabelEncoder()
le_suggest = LabelEncoder()

train_df['state_encoded'] = le_state.fit_transform(train_df['state'])
train_df['season_encoded'] = le_season.fit_transform(train_df['season'])
train_df['current_encoded'] = le_current.fit_transform(train_df['current_commodity'])
train_df['suggest_encoded'] = le_suggest.fit_transform(train_df['suggested_commodity'])

X = train_df[['state_encoded', 'season_encoded', 'current_encoded', 'temperature', 'rainfall', 'humidity']]
y = train_df['suggest_encoded']

model = RandomForestClassifier(n_estimators=100, random_state=42, max_depth=15)
model.fit(X, y)

model_data = {
    'model': model,
    'le_state': le_state,
    'le_season': le_season,
    'le_current': le_current,
    'le_suggested': le_suggest,
    'risk_df': risk_df
}

model_path = os.path.join(BASE, 'national_crop_suggestions_model.pkl')
with open(model_path, 'wb') as f:
    pickle.dump(model_data, f)

print(f"✅ Model trained and saved to {model_path}")
