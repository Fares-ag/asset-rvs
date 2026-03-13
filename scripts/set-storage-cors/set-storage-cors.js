/**
 * Sets CORS on the Firebase Storage bucket so the admin web app can load images.
 * Run: node set-storage-cors.js [path-to-service-account-key.json]
 * Or set GOOGLE_APPLICATION_CREDENTIALS to the key path, then: node set-storage-cors.js
 */

const { Storage } = require('@google-cloud/storage');
const path = require('path');
const fs = require('fs');

const PROJECT_ID = 'paeed-b35ef';
const BUCKET_NAMES = ['paeed-b35ef.appspot.com', 'paeed-b35ef.firebasestorage.app'];

const CORS = [
  {
    origin: ['*'],
    method: ['GET'],
    responseHeader: ['Content-Type', 'Content-Length', 'Content-Disposition'],
    maxAgeSeconds: 3600,
  },
];

async function main() {
  const keyPath = process.argv[2] || process.env.GOOGLE_APPLICATION_CREDENTIALS;
  const options = { projectId: PROJECT_ID };
  if (keyPath && fs.existsSync(keyPath)) {
    options.keyFilename = path.resolve(keyPath);
  }
  // else use Application Default Credentials (e.g. from gcloud auth application-default login)

  const storage = new Storage(options);

  for (const bucketName of BUCKET_NAMES) {
    try {
      const bucket = storage.bucket(bucketName);
      await bucket.setCorsConfiguration(CORS);
      console.log('CORS set successfully on gs://' + bucketName);
      return;
    } catch (e) {
      if (e.code === 404 || e.message && e.message.includes('404')) {
        console.log('Bucket gs://' + bucketName + ' not found, trying next...');
      } else {
        console.error('Error setting CORS on gs://' + bucketName + ':', e.message);
      }
    }
  }

  console.error('Could not set CORS on any bucket. Check bucket name in Firebase Console → Storage.');
  process.exit(1);
}

main();
