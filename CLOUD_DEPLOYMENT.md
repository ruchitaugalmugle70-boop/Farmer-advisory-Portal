# Cloud Deployment Guide 🌐

This guide explains how to deploy the database and backend services to the cloud and compile the Flutter mobile app for production.

---

## Step 1: Set up MongoDB Atlas (Database)

Since we are moving away from local MongoDB, we need a managed cloud database:

1. Sign up/log in at [MongoDB Atlas](https://www.mongodb.com/cloud/atlas).
2. Create a new project, then click **Create a Cluster** (Select the **M0 Free Shared Tier**).
3. Choose your preferred region and provider (e.g., AWS / N. Virginia) and click **Create**.
4. In the **Security > Database Access** section:
   - Click **Add New Database User**.
   - Set a username and password (e.g., `db_user` and a strong password). Make sure to write this down!
   - Set the User Privileges to **Read and write to any database**.
5. In the **Security > Network Access** section:
   - Click **Add IP Address**.
   - Select **Allow Access From Anywhere** (IP address `0.0.0.0/0`). This is necessary so the cloud hosting servers can reach your database. Click **Confirm**.
6. In the **Database > Clusters** dashboard:
   - Click **Connect** on your cluster.
   - Select **Drivers** (formerly "Connect your application").
   - Copy the connection URI string. It should look like this:
     ```text
     mongodb+srv://<username>:<password>@cluster0.xxxx.mongodb.net/?retryWrites=true&w=majority&appName=Cluster0
     ```
   - Replace `<username>` and `<password>` with the credentials you created in Step 4.

---

## Step 2: Deploy Backend Services to Render

[Render](https://render.com/) is a free, developer-friendly cloud platform. We will deploy both Python backends as **Web Services** using the `Dockerfile`s we created.

### 1. Push your Code to GitHub
To deploy to Render or Railway, you must push your project to a GitHub repository:
```bash
git init
git add .
git commit -m "Configure dockerfiles for cloud deployment"
# (Create a repository on github.com first)
git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPO.git
git branch -M main
git push -u origin main
```

---

### 2. Deploy Flask Backend on Render

1. Log in to [Render](https://dashboard.render.com/).
2. Click **New** > **Web Service**.
3. Connect your GitHub repository.
4. Set the following options:
   - **Name**: `farmer-advisory-backend`
   - **Region**: Select the closest region.
   - **Branch**: `main`
   - **Runtime**: `Docker`
   - **Docker Context**: `.`
   - **Dockerfile Path**: `Backend/Dockerfile` (very important!)
   - **Instance Type**: **Free**
5. Click **Advanced** to add Environment Variables:
   - `MONGO_URI` = `mongodb+srv://db_user:password@cluster0.xxxx.mongodb.net/?retryWrites=true&w=majority&appName=Cluster0` (your Atlas URI)
   - `DB_NAME` = `farmer_advisory`
   - `JWT_SECRET_KEY` = `super-secret-key` (change to a custom secret string)
   - `WEATHER_API_KEY` = `09382f3811b878954f982e175b72ee69`
   - `MANDI_API_KEY` = `579b464db66ec23bdd000001a984b9393cf748925f0619debd11f478`
6. Click **Create Web Service**. Render will start building the Docker image and deploy it.
7. Once deployed, note down your backend's public URL (e.g., `https://farmer-advisory-backend.onrender.com`).

---

### 3. Deploy ML Backend on Render

1. Go back to Render Dashboard and click **New** > **Web Service**.
2. Connect the same GitHub repository.
3. Set the following options:
   - **Name**: `farmer-advisory-ml-backend`
   - **Region**: Select the same region.
   - **Branch**: `main`
   - **Runtime**: `Docker`
   - **Docker Context**: `.`
   - **Dockerfile Path**: `ml backend/Dockerfile`
   - **Instance Type**: **Free**
4. Click **Create Web Service**. (No environment variables are strictly required, but you can add `PORT` = `5002`).
5. Once deployed, note down the ML backend's public URL (e.g., `https://farmer-advisory-ml-backend.onrender.com`).

---

## Step 3: Update Flutter App to Connect to Cloud Services

1. Open `frontend/.env`.
2. Update the base URLs with your new Render public URLs:
   ```env
   API_BASE_URL=https://farmer-advisory-backend.onrender.com
   ML_BACKEND_URL=https://farmer-advisory-ml-backend.onrender.com
   ```

---

## Step 4: Install Flutter SDK and Build the App

Since `flutter` is not installed on this machine, follow these steps to install Flutter and compile the app:

### 1. Install Flutter via Homebrew (Easiest)
Open a terminal on your Mac and run:
```bash
# Install Homebrew if you don't have it:
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install Flutter:
brew install --cask flutter
```

### 2. Verify Installation
Run the following command to check if setup is complete:
```bash
flutter doctor
```
Follow any instructions to install Android Studio (for Android build) or Xcode (for iOS build).

### 3. Build Standalone APK (Android Package)
Once Flutter is working, run the following commands:
```bash
cd frontend
flutter pub get
flutter build apk --release
```
Your standalone installer file will be located at:
`build/app/outputs/flutter-apk/app-release.apk`

You can send this `.apk` file to any Android device to install and use the app!
