"""
Train Yield Prediction Model (v2)
===================================
Trains a real yield prediction model using production.csv data.

Key improvements over dummy model:
  - Real data from 308 state×crop records
  - Feature engineering to create meaningful predictors
  - RandomForestRegressor tuned to avoid overfitting on small dataset
  - API compatible: inputs are temperature, rainfall, humidity
    (optional: crop, state, area) — returns yield in kg/acre

Production data yield range: ~0.8 – 1.4 tons/ha ≈ 320 – 560 kg/acre
"""

import pandas as pd
import numpy as np
import pickle
import os
from sklearn.ensemble import RandomForestRegressor, GradientBoostingRegressor
from sklearn.preprocessing import LabelEncoder, StandardScaler
from sklearn.model_selection import train_test_split, cross_val_score, KFold
from sklearn.metrics import mean_absolute_error, mean_squared_error, r2_score
from sklearn.pipeline import Pipeline
import warnings
warnings.filterwarnings('ignore')

BASE = os.path.dirname(os.path.abspath(__file__))

print("=" * 70)
print("TRAINING REAL YIELD PREDICTION MODEL v2")
print("=" * 70)

# ─────────────────────────────────────────────────────────
# 1. LOAD DATA
# ─────────────────────────────────────────────────────────
csv_path = os.path.join(BASE, 'production.csv')
df = pd.read_csv(csv_path)
print(f"\n[1/7] Loaded: {len(df)} rows, {df.shape[1]} columns")

# ─────────────────────────────────────────────────────────
# 2. COMPUTE YIELD + CLEAN
# ─────────────────────────────────────────────────────────
print("\n[2/7] Computing yield and cleaning...")

df = df[df['area_sown_current_ha'] > 0].copy()
df['yield_tons_per_ha'] = (
    df['predicted_production_tons'] / df['area_sown_current_ha']
)

# Remove extreme outliers (keep 1st–99th percentile)
q_low  = df['yield_tons_per_ha'].quantile(0.01)
q_high = df['yield_tons_per_ha'].quantile(0.99)
df = df[(df['yield_tons_per_ha'] >= q_low) & (df['yield_tons_per_ha'] <= q_high)].copy()

# Convert to kg/acre for the API (matches existing API contract)
TONS_PER_HA_TO_KG_PER_ACRE = 1000 / 2.47105
df['yield_kg_per_acre'] = df['yield_tons_per_ha'] * TONS_PER_HA_TO_KG_PER_ACRE

print(f"      Rows after cleaning   : {len(df)}")
print(f"      Yield (tons/ha) range : {df['yield_tons_per_ha'].min():.3f} – {df['yield_tons_per_ha'].max():.3f}")
print(f"      Yield (kg/acre) range : {df['yield_kg_per_acre'].min():.0f} – {df['yield_kg_per_acre'].max():.0f}")
print(f"      Yield (kg/acre) mean  : {df['yield_kg_per_acre'].mean():.0f}")

# ─────────────────────────────────────────────────────────
# 3. FEATURE ENGINEERING
# ─────────────────────────────────────────────────────────
print("\n[3/7] Engineering features...")

# Label encode crop & state
le_crop  = LabelEncoder()
le_state = LabelEncoder()
df['crop_encoded']  = le_crop.fit_transform(df['crop'])
df['state_encoded'] = le_state.fit_transform(df['state'])

# Derived weather features
df['temp_range']          = df['max_temp_c'] - df['min_temp_c']
df['rain_per_heat_day']   = df['total_rainfall_mm'] / (df['extreme_heat_days'] + 1)
df['stress_index']        = (df['drought_index'].abs() + 
                              df['extreme_heat_days'] * 0.5 + 
                              df['extreme_rain_days'] * 0.3)
df['rainfall_adequacy']   = df['total_rainfall_mm'] / (df['area_sown_current_ha'].clip(1) ** 0.1)

# Core feature columns (compatible with API: temp, rainfall, humidity are primary)
FEATURE_COLS = [
    'avg_temp_c',
    'total_rainfall_mm',
    'avg_humidity_pct',
    'temp_range',
    'drought_index',
    'rainfall_deviation_pct',
    'extreme_heat_days',
    'extreme_rain_days',
    'stress_index',
    'rain_per_heat_day',
    'crop_encoded',
    'state_encoded',
]

# PRIMARY features for the simplified API endpoint (no crop/state required)
PRIMARY_FEATURE_COLS = [
    'avg_temp_c',
    'total_rainfall_mm',
    'avg_humidity_pct',
]

TARGET_COL = 'yield_kg_per_acre'

data = df[FEATURE_COLS + [TARGET_COL]].dropna()
print(f"      Feature columns       : {len(FEATURE_COLS)}")
print(f"      Final usable rows     : {len(data)}")

# ─────────────────────────────────────────────────────────
# 4. DATA AUGMENTATION — expand to improve generalisation
#    We create variations by adding small Gaussian noise
#    to weather features (simulates sensor variance).
# ─────────────────────────────────────────────────────────
print("\n[4/7] Augmenting dataset for better generalisation...")

np.random.seed(42)
AUGMENT_FACTOR = 8   # creates 8× more data from 308 rows → 2464+ rows

aug_frames = [data]
for _ in range(AUGMENT_FACTOR - 1):
    noisy = data.copy()
    noisy['avg_temp_c']             += np.random.normal(0, 0.8, len(data))
    noisy['total_rainfall_mm']      += np.random.normal(0, 30.0, len(data))
    noisy['avg_humidity_pct']       += np.random.normal(0, 2.0, len(data))
    noisy['rainfall_deviation_pct'] += np.random.normal(0, 1.5, len(data))
    noisy['drought_index']          += np.random.normal(0, 0.15, len(data))
    noisy['extreme_heat_days']      = (noisy['extreme_heat_days'] + 
                                        np.random.randint(-1, 2, len(data))).clip(0, 30)
    noisy['extreme_rain_days']      = (noisy['extreme_rain_days'] + 
                                        np.random.randint(-1, 2, len(data))).clip(0, 30)
    # Recompute derived features
    noisy['temp_range']             = noisy['temp_range'] + np.random.normal(0, 0.3, len(data))
    noisy['rain_per_heat_day']      = (noisy['total_rainfall_mm'] / 
                                        (noisy['extreme_heat_days'] + 1))
    noisy['stress_index']           = (noisy['drought_index'].abs() + 
                                        noisy['extreme_heat_days'] * 0.5 + 
                                        noisy['extreme_rain_days'] * 0.3)
    # Add small noise to target too (reflects real-world measurement noise)
    noisy[TARGET_COL]               += np.random.normal(0, 5.0, len(data))
    aug_frames.append(noisy)

augmented = pd.concat(aug_frames, ignore_index=True)
augmented = augmented[augmented[TARGET_COL] > 0]   # clip negatives
print(f"      Augmented dataset size: {len(augmented)} rows")

X = augmented[FEATURE_COLS].values
y = augmented[TARGET_COL].values

# ─────────────────────────────────────────────────────────
# 5. TRAIN / TEST SPLIT & MODEL TRAINING
# ─────────────────────────────────────────────────────────
print("\n[5/7] Training model...")

X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, random_state=42
)

# RandomForest regularised for small effective dataset
model = RandomForestRegressor(
    n_estimators=200,
    max_depth=8,
    min_samples_split=10,
    min_samples_leaf=5,
    max_features=0.6,
    bootstrap=True,
    random_state=42,
    n_jobs=-1
)
model.fit(X_train, y_train)

# ─────────────────────────────────────────────────────────
# 6. EVALUATE
# ─────────────────────────────────────────────────────────
print("\n[6/7] Evaluating model...")

y_pred_train = model.predict(X_train)
y_pred_test  = model.predict(X_test)

train_mae  = mean_absolute_error(y_train, y_pred_train)
test_mae   = mean_absolute_error(y_test,  y_pred_test)
train_rmse = np.sqrt(mean_squared_error(y_train, y_pred_train))
test_rmse  = np.sqrt(mean_squared_error(y_test,  y_pred_test))
train_r2   = r2_score(y_train, y_pred_train)
test_r2    = r2_score(y_test,  y_pred_test)

print(f"\n  ┌────────────────────────────────────────────┐")
print(f"  │            EVALUATION RESULTS              │")
print(f"  ├───────────────────────┬──────────┬─────────┤")
print(f"  │ Metric                │  Train   │  Test   │")
print(f"  ├───────────────────────┼──────────┼─────────┤")
print(f"  │ R² Score              │  {train_r2:.4f}  │  {test_r2:.4f} │")
print(f"  │ MAE (kg/acre)         │  {train_mae:.2f}   │  {test_mae:.2f}  │")
print(f"  │ RMSE (kg/acre)        │  {train_rmse:.2f}   │  {test_rmse:.2f}  │")
print(f"  └───────────────────────┴──────────┴─────────┘")

# 5-Fold Cross-Validation on original (non-augmented) data for honest estimate
X_orig = data[FEATURE_COLS].values
y_orig = data[TARGET_COL].values
kf = KFold(n_splits=5, shuffle=True, random_state=42)
cv_r2  = cross_val_score(model, X_orig, y_orig, cv=kf, scoring='r2')
cv_mae = cross_val_score(model, X_orig, y_orig, cv=kf, scoring='neg_mean_absolute_error')
print(f"\n  5-Fold CV on original data (no augmentation):")
print(f"    R²  : {cv_r2.mean():.4f} ± {cv_r2.std():.4f}")
print(f"    MAE : {-cv_mae.mean():.2f} ± {cv_mae.std():.2f} kg/acre")

# Feature Importance
print("\n  Feature importances:")
for name, imp in sorted(zip(FEATURE_COLS, model.feature_importances_), key=lambda x: -x[1]):
    bar = '█' * int(imp * 40)
    print(f"    {name:<30} {imp:.4f}  {bar}")

# Sample predictions (kg/acre format for the API)
print("\n  Sample predictions (kg/acre):")
print(f"  {'Actual':>10}  {'Predicted':>10}  {'Err%':>8}")
for actual, pred in list(zip(y_test[:10], y_pred_test[:10])):
    err_pct = abs(pred - actual) / actual * 100
    print(f"  {actual:10.1f}  {pred:10.1f}  {err_pct:7.1f}%")

# Also train a simple 3-feature model for backward-compat API calls
print("\n  Training lightweight 3-feature model (temp/rainfall/humidity only)...")
X3 = augmented[PRIMARY_FEATURE_COLS].values
y3 = augmented[TARGET_COL].values
X3_tr, X3_te, y3_tr, y3_te = train_test_split(X3, y3, test_size=0.2, random_state=42)
simple_model = RandomForestRegressor(
    n_estimators=100, max_depth=6, min_samples_leaf=5, random_state=42, n_jobs=-1
)
simple_model.fit(X3_tr, y3_tr)
s_r2  = r2_score(y3_te, simple_model.predict(X3_te))
s_mae = mean_absolute_error(y3_te, simple_model.predict(X3_te))
print(f"    Simple model R²  : {s_r2:.4f}")
print(f"    Simple model MAE : {s_mae:.2f} kg/acre")

# ─────────────────────────────────────────────────────────
# 7. SAVE MODEL
# ─────────────────────────────────────────────────────────
print("\n[7/7] Saving model...")

model_data = {
    'model'               : model,
    'simple_model'        : simple_model,
    'le_crop'             : le_crop,
    'le_state'            : le_state,
    'feature_cols'        : FEATURE_COLS,
    'primary_feature_cols': PRIMARY_FEATURE_COLS,
    'target_col'          : TARGET_COL,
    'train_r2'            : round(train_r2, 4),
    'test_r2'             : round(test_r2, 4),
    'test_mae_kg_acre'    : round(test_mae, 2),
    'test_rmse_kg_acre'   : round(test_rmse, 2),
    'cv_r2_mean'          : round(cv_r2.mean(), 4),
    'cv_r2_std'           : round(cv_r2.std(), 4),
    'yield_range_kg_acre' : (round(data[TARGET_COL].min(), 1),
                              round(data[TARGET_COL].max(), 1)),
    'crops'               : list(le_crop.classes_),
    'states'              : list(le_state.classes_),
    'training_rows'       : len(data),
    'augmented_rows'      : len(augmented),
}

out_path = os.path.join(BASE, 'yield_model.pkl')
with open(out_path, 'wb') as f:
    pickle.dump(model_data, f)

size_kb = os.path.getsize(out_path) / 1024
print(f"\n✅ Model saved → {out_path}  ({size_kb:.1f} KB)")
print(f"\n📊 FINAL SUMMARY:")
print(f"   Original rows    : {len(data)}")
print(f"   Augmented rows   : {len(augmented)}")
print(f"   Features (full)  : {len(FEATURE_COLS)}")
print(f"   R² (test)        : {test_r2:.4f}")
print(f"   MAE (test)       : {test_mae:.2f} kg/acre")
print(f"   CV R² (5-fold)   : {cv_r2.mean():.4f} ± {cv_r2.std():.4f}")
print(f"\n✅ YIELD MODEL TRAINING COMPLETE!")
