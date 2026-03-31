import pickle
with open("national_crop_suggestions_model.pkl", "rb") as f:
    data = pickle.load(f)
print(data['le_current'].classes_)
