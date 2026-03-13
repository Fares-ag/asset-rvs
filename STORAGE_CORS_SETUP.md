# Fix "Image failed to load" in admin web app

The browser blocks loading Firebase Storage image URLs from your web app until the bucket allows cross-origin requests (CORS). Apply CORS once using one of the options below.

---

## Option A: Node script (recommended, no gsutil needed)

### 1. Get a service account key

1. Open [Firebase Console](https://console.firebase.google.com) → your project **paeed-b35ef**.
2. Click the gear icon → **Project settings** → **Service accounts**.
3. Click **Generate new private key** → save the JSON file (e.g. as `storage-key.json` in the project root or in `scripts/set-storage-cors/`).

### 2. Run the CORS script

From the project root:

```bash
cd scripts/set-storage-cors
npm install
node set-storage-cors.js path/to/storage-key.json
```

Example if the key is in project root:

```bash
cd scripts/set-storage-cors
npm install
node set-storage-cors.js ../../storage-key.json
```

You should see: `CORS set successfully on gs://...`

### 3. Reload the admin app

Hard refresh the admin web app (Ctrl+F5) and open an asset that has an image.

---

## Option B: gsutil (if you have Google Cloud SDK)

1. Install [Google Cloud SDK](https://cloud.google.com/sdk/docs/install).
2. Run:
   ```bash
   gcloud auth login
   gcloud config set project paeed-b35ef
   gsutil cors set storage-cors.json gs://paeed-b35ef.appspot.com
   ```
   If the bucket is not found, try: `gs://paeed-b35ef.firebasestorage.app`

---

**What the config does:** CORS allows **GET** requests from any origin so the browser can load images. Upload/delete still use Firebase Auth and Security Rules.
