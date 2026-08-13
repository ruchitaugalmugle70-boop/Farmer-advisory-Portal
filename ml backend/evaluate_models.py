import pandas as pd
import numpy as np
import pickle
import os
from sklearn.model_selection import train_test_split, cross_validate
from sklearn.preprocessing import LabelEncoder
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import accuracy_score, precision_recall_fscore_support, classification_report
import warnings
warnings.filterwarnings('ignore')

BASE = os.path.dirname(os.path.abspath(__file__))

def evaluate_crop_recommendation():
    print("=" * 80)
    print("EVALUATING CROP RECOMMENDATION MODEL (crop_model.pkl)")
    print("=" * 80)
    
    csv_path = os.path.join(BASE, "Crop_recommendation.csv")
    if not os.path.exists(csv_path):
        print(f"❌ Error: {csv_path} not found.")
        return
        
    df = pd.read_csv(csv_path)
    print(f"Dataset Shape: {df.shape}")
    print(f"Unique crops to recommend ({df['label'].nunique()}): {', '.join(df['label'].unique()[:10])}...")
    
    X = df[["N", "P", "K", "temperature", "humidity", "ph", "rainfall"]]
    y = df["label"]
    
    # 1. Train-test split evaluation (80/20)
    X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42, stratify=y)
    
    model = RandomForestClassifier(n_estimators=100, random_state=42)
    model.fit(X_train, y_train)
    
    y_pred = model.predict(X_test)
    accuracy = accuracy_score(y_test, y_pred)
    precision, recall, f1, _ = precision_recall_fscore_support(y_test, y_pred, average='weighted')
    
    print("\n--- Test Set Split Evaluation (20% Test Set) ---")
    print(f"Accuracy:  {accuracy:.4f} ({accuracy:.2%})")
    print(f"Precision: {precision:.4f} ({precision:.2%})")
    print(f"Recall:    {recall:.4f} ({recall:.2%})")
    print(f"F1-Score:  {f1:.4f} ({f1:.2%})")
    
    # 2. K-Fold Cross Validation
    print("\n--- 5-Fold Cross-Validation ---")
    cv_model = RandomForestClassifier(n_estimators=100, random_state=42)
    cv_results = cross_validate(cv_model, X, y, cv=5, scoring=['accuracy', 'precision_macro', 'recall_macro', 'f1_macro'])
    print(f"Mean CV Accuracy:  {cv_results['test_accuracy'].mean():.4f} ± {cv_results['test_accuracy'].std():.4f}")
    print(f"Mean CV Precision (Macro): {cv_results['test_precision_macro'].mean():.4f}")
    print(f"Mean CV Recall (Macro):    {cv_results['test_recall_macro'].mean():.4f}")
    print(f"Mean CV F1-Score (Macro):  {cv_results['test_f1_macro'].mean():.4f}")
    
    # 3. Check existing saved model
    model_pkl_path = os.path.join(BASE, "crop_model.pkl")
    if os.path.exists(model_pkl_path):
        with open(model_pkl_path, 'rb') as f:
            saved_model = pickle.load(f)
        
        # Test saved model on the test split we held out
        saved_y_pred = saved_model.predict(X_test)
        saved_accuracy = accuracy_score(y_test, saved_y_pred)
        print(f"\nSaved model accuracy on test split: {saved_accuracy:.2%}")
        # Note: since the saved model was trained on 100% of Crop_recommendation.csv (including this test split),
        # its high performance here is expected, but verifies it works correctly.
    else:
        print("\n⚠️ crop_model.pkl not found for direct validation.")

def evaluate_national_suggestions():
    print("\n" + "=" * 80)
    print("EVALUATING NATIONAL CROP SUGGESTION MODEL (national_crop_suggestions_model.pkl)")
    print("=" * 80)
    
    prod_path = os.path.join(BASE, 'production.csv')
    dem_path = os.path.join(BASE, 'demaind_prediction.csv')
    
    if not os.path.exists(prod_path) or not os.path.exists(dem_path):
        print("❌ Error: production.csv or demaind_prediction.csv missing.")
        return
        
    prod_df = pd.read_csv(prod_path)
    dem_df = pd.read_csv(dem_path)
    
    SEASONS = ['Kharif', 'Rabi', 'Summer']
    MILLETS = prod_df['crop'].unique()
    STATES = prod_df['state'].unique()
    
    risk_data = []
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
    
    # Generate training data (matching train_national_suggestions.py)
    training_data = []
    for state in STATES:
        for season in SEASONS:
            subset = risk_df[(risk_df['state'] == state) & (risk_df['season'] == season)]
            if subset.empty: continue
            
            high_risk = subset[subset['risk'] == 'HIGH']
            low_med = subset[subset['risk'].isin(['LOW', 'MEDIUM'])]
            
            sources = high_risk
            if sources.empty:
                sources = subset[subset['risk'] == 'MEDIUM']
                low_med = subset[subset['risk'] == 'LOW']
                if low_med.empty:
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
    print(f"Generated Training Dataset: {train_df.shape[0]} rows, {train_df.shape[1]} columns")
    
    if train_df.empty:
        print("❌ Generated suggestion training dataset is empty!")
        return
        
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
    
    # 1. Train-test split evaluation (80/20)
    X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)
    
    model = RandomForestClassifier(n_estimators=100, random_state=42, max_depth=15)
    model.fit(X_train, y_train)
    
    y_pred = model.predict(X_test)
    accuracy = accuracy_score(y_test, y_pred)
    precision, recall, f1, _ = precision_recall_fscore_support(y_test, y_pred, average='weighted')
    
    print("\n--- Test Set Split Evaluation (20% Test Set) ---")
    print(f"Accuracy:  {accuracy:.4f} ({accuracy:.2%})")
    print(f"Precision: {precision:.4f} ({precision:.2%})")
    print(f"Recall:    {recall:.4f} ({recall:.2%})")
    print(f"F1-Score:  {f1:.4f} ({f1:.2%})")
    
    # 2. K-Fold Cross Validation
    print("\n--- 5-Fold Cross-Validation ---")
    cv_model = RandomForestClassifier(n_estimators=100, random_state=42, max_depth=15)
    cv_results = cross_validate(cv_model, X, y, cv=5, scoring=['accuracy', 'precision_macro', 'recall_macro', 'f1_macro'])
    print(f"Mean CV Accuracy:  {cv_results['test_accuracy'].mean():.4f} ± {cv_results['test_accuracy'].std():.4f}")
    print(f"Mean CV Precision (Macro): {cv_results['test_precision_macro'].mean():.4f}")
    print(f"Mean CV Recall (Macro):    {cv_results['test_recall_macro'].mean():.4f}")
    print(f"Mean CV F1-Score (Macro):  {cv_results['test_f1_macro'].mean():.4f}")
    
    # 3. Check existing saved model
    model_pkl_path = os.path.join(BASE, "national_crop_suggestions_model.pkl")
    if os.path.exists(model_pkl_path):
        with open(model_pkl_path, 'rb') as f:
            saved_model_data = pickle.load(f)
        saved_model = saved_model_data['model']
        
        # Test saved model on test split
        # We need to map inputs from X_test using the labels matching saved_model_data encoders if they differ,
        # but since we generated it exactly the same way, let's verify if the encoders are identical.
        saved_le_state = saved_model_data['le_state']
        saved_le_season = saved_model_data['le_season']
        saved_le_current = saved_model_data['le_current']
        
        X_test_saved = X_test.copy()
        # Decode and re-encode using saved encoders just to be robust
        states_decoded = le_state.inverse_transform(X_test['state_encoded'])
        seasons_decoded = le_season.inverse_transform(X_test['season_encoded'])
        currents_decoded = le_current.inverse_transform(X_test['current_encoded'])
        
        X_test_saved['state_encoded'] = saved_le_state.transform(states_decoded)
        X_test_saved['season_encoded'] = saved_le_season.transform(seasons_decoded)
        X_test_saved['current_encoded'] = saved_le_current.transform(currents_decoded)
        
        saved_y_pred = saved_model.predict(X_test_saved)
        # Check against target encoded using saved_le_suggested
        saved_le_suggested = saved_model_data['le_suggested']
        targets_decoded = le_suggest.inverse_transform(y_test)
        y_test_saved = saved_le_suggested.transform(targets_decoded)
        
        saved_accuracy = accuracy_score(y_test_saved, saved_y_pred)
        print(f"\nSaved model accuracy on test split: {saved_accuracy:.2%}")
    else:
        print("\n⚠️ national_crop_suggestions_model.pkl not found for direct validation.")

def evaluate_crop_suggestions_v3():
    print("\n" + "=" * 80)
    print("EVALUATING CROP SUGGESTION MODEL V3 (crop_suggestions_model_v3.pkl)")
    print("=" * 80)
    
    prod_path = os.path.join(BASE, 'production.csv')
    dem_path = os.path.join(BASE, 'demaind_prediction.csv')
    
    if not os.path.exists(prod_path) or not os.path.exists(dem_path):
        print("❌ Error: production.csv or demaind_prediction.csv missing.")
        return
        
    production_df = pd.read_csv(prod_path)
    demand_df = pd.read_csv(dem_path)
    
    # Define millets
    MAJOR_MILLETS = [
        ('Bajra', 'Bajra (Pearl Millet)'),
        ('Jowar', 'Jowar (Sorghum)'),
        ('Ragi', 'Ragi (Finger Millet)'),
        ('Kodo', 'Kodo Millet'),
        ('Kutki', 'Kutki (Little Millet)'),
        ('Barnyard', 'Barnyard Millet'),
        ('Browntop', 'Browntop Millet'),
    ]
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
    
    # Generate synthetic production data for minor millets
    new_production_rows = []
    np.random.seed(42)  # For reproducibility during evaluation
    for state in ALL_STATES:
        major_data = production_df[
            (production_df['state'] == state) & 
            (production_df['crop'].isin([m[1] for m in MAJOR_MILLETS]))
        ]
        if not major_data.empty:
            avg_production = major_data['predicted_production_tons'].mean()
            for commodity, crop_name in MINOR_MILLETS:
                row = major_data.iloc[0].copy()
                row['crop'] = crop_name
                scale_factor = np.random.uniform(0.3, 0.7)
                row['predicted_production_tons'] = avg_production * scale_factor
                new_production_rows.append(row)
                
    if new_production_rows:
        new_prod_df = pd.DataFrame(new_production_rows)
        production_df = pd.concat([production_df, new_prod_df], ignore_index=True)
        
    # Generate synthetic demand data for minor millets
    new_demand_rows = []
    for state in ALL_STATES:
        major_demand = demand_df[
            (demand_df['state'] == state) & 
            (demand_df['commodity'].isin([m[0] for m in MAJOR_MILLETS]))
        ]
        if not major_demand.empty:
            avg_demand = major_demand['predicted_demand_tons'].mean()
            for commodity, crop_name in MINOR_MILLETS:
                for season in SEASONS:
                    row = major_demand.iloc[0].copy()
                    row['commodity'] = commodity
                    row['season'] = season
                    scale_factor = np.random.uniform(0.2, 0.6)
                    row['predicted_demand_tons'] = avg_demand * scale_factor
                    new_demand_rows.append(row)
                    
    if new_demand_rows:
        new_dem_df = pd.DataFrame(new_demand_rows)
        demand_df = pd.concat([demand_df, new_dem_df], ignore_index=True)
        
    risk_data = []
    for state in ALL_STATES:
        for commodity, crop_name in ALL_MILLETS:
            prod = production_df[
                (production_df['state'] == state) & 
                (production_df['crop'] == crop_name)
            ]
            if prod.empty: continue
            production_tons = float(prod.iloc[0]['predicted_production_tons'])
            
            dem = demand_df[
                (demand_df['state'] == state) & 
                (demand_df['commodity'] == commodity)
            ]
            if dem.empty: continue
            
            for season in SEASONS:
                season_dem = dem[dem['season'] == season]
                if season_dem.empty:
                    demand_tons = production_tons * np.random.uniform(0.5, 1.5)
                else:
                    demand_tons = float(season_dem.iloc[0]['predicted_demand_tons'])
                    
                ratio = production_tons / max(demand_tons, 0.1)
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
    
    # Generate training data
    training_data = []
    high_risk_records = risk_df[risk_df['risk_level'] == 'HIGH']
    for _, high_risk_row in high_risk_records.iterrows():
        state = high_risk_row['state']
        season = high_risk_row['season']
        high_risk_commodity = high_risk_row['commodity']
        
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
    print(f"Generated v3 Suggestion Training Dataset: {training_df.shape[0]} rows")
    
    if training_df.empty:
        print("❌ Generated v3 training dataset is empty!")
        return
        
    le_state = LabelEncoder().fit(ALL_STATES)
    le_season = LabelEncoder().fit(SEASONS)
    le_current = LabelEncoder().fit(ALL_COMMODITIES)
    le_suggested = LabelEncoder().fit(ALL_COMMODITIES)
    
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
    
    # 1. Train-test split evaluation (80/20)
    X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)
    
    model = RandomForestClassifier(n_estimators=150, max_depth=15, random_state=42)
    model.fit(X_train, y_train)
    
    y_pred = model.predict(X_test)
    accuracy = accuracy_score(y_test, y_pred)
    precision, recall, f1, _ = precision_recall_fscore_support(y_test, y_pred, average='weighted')
    
    print("\n--- Test Set Split Evaluation (20% Test Set) ---")
    print(f"Accuracy:  {accuracy:.4f} ({accuracy:.2%})")
    print(f"Precision: {precision:.4f} ({precision:.2%})")
    print(f"Recall:    {recall:.4f} ({recall:.2%})")
    print(f"F1-Score:  {f1:.4f} ({f1:.2%})")
    
    # 2. K-Fold Cross Validation
    print("\n--- 5-Fold Cross-Validation ---")
    cv_model = RandomForestClassifier(n_estimators=150, max_depth=15, random_state=42)
    cv_results = cross_validate(cv_model, X, y, cv=5, scoring=['accuracy', 'precision_macro', 'recall_macro', 'f1_macro'])
    print(f"Mean CV Accuracy:  {cv_results['test_accuracy'].mean():.4f} ± {cv_results['test_accuracy'].std():.4f}")
    
    # 3. Check existing saved model
    model_pkl_path = os.path.join(BASE, "crop_suggestions_model_v3.pkl")
    if os.path.exists(model_pkl_path):
        with open(model_pkl_path, 'rb') as f:
            saved_model_data = pickle.load(f)
        saved_model = saved_model_data['model']
        
        # Test saved model on test split
        saved_le_state = saved_model_data['le_state']
        saved_le_season = saved_model_data['le_season']
        saved_le_current = saved_model_data['le_current']
        saved_le_suggested = saved_model_data['le_suggested']
        
        X_test_saved = []
        for row in X_test:
            state_decoded = le_state.inverse_transform([row[0]])[0]
            season_decoded = le_season.inverse_transform([row[1]])[0]
            current_decoded = le_current.inverse_transform([row[2]])[0]
            
            state_enc = saved_le_state.transform([state_decoded])[0]
            season_enc = saved_le_season.transform([season_decoded])[0]
            current_enc = saved_le_current.transform([current_decoded])[0]
            X_test_saved.append([state_enc, season_enc, current_enc])
            
        X_test_saved = np.array(X_test_saved)
        saved_y_pred = saved_model.predict(X_test_saved)
        
        targets_decoded = le_suggested.inverse_transform(y_test)
        y_test_saved = saved_le_suggested.transform(targets_decoded)
        
        saved_accuracy = accuracy_score(y_test_saved, saved_y_pred)
        print(f"\nSaved model accuracy on test split: {saved_accuracy:.2%}")
    else:
        print("\n⚠️ crop_suggestions_model_v3.pkl not found for direct validation.")

if __name__ == "__main__":
    evaluate_crop_recommendation()
    evaluate_national_suggestions()
    evaluate_crop_suggestions_v3()
