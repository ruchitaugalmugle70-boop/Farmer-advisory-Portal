import pandas as pd
from sklearn.ensemble import RandomForestClassifier
import pickle

# Load dataset
df = pd.read_csv("Crop_recommendation.csv")

print("Dataset loaded successfully")
print(df.head())

# ✅ Use ALL 7 features
X = df[["N", "P", "K", "temperature", "humidity", "ph", "rainfall"]]

# Target
y = df["label"]

# Train model
model = RandomForestClassifier(n_estimators=100, random_state=42)
model.fit(X, y)

# Save model
with open("crop_model.pkl", "wb") as f:
    pickle.dump(model, f)

print("✅ 7-feature model trained and saved!")