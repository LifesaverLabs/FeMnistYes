# Google Play Service Account Setup Guide

## Step-by-Step Instructions

### 1. Create Service Account in Google Cloud Console

1. Go to [Google Cloud Console](https://console.cloud.google.com)
2. Select your project (or create one if needed)
3. Navigate to **IAM & Admin** → **Service Accounts**
4. Click **"+ CREATE SERVICE ACCOUNT"**
5. Fill in:
   - Service account name: `google-play-deploy`
   - Service account ID: (auto-generated)
   - Description: "Service account for Google Play deployments"
6. Click **"Create and Continue"**
7. Skip the optional permissions (click **"Continue"**)
8. Click **"Done"**

### 2. Create and Download JSON Key

1. Find your new service account in the list
2. Click the **three dots** (⋮) → **"Manage keys"**
3. Click **"ADD KEY"** → **"Create new key"**
4. Choose **JSON** format
5. Click **"Create"**
6. The JSON file will download automatically - **SAVE THIS SECURELY!**

### 3. Grant Access in Google Play Console

1. Go back to [Google Play Console](https://play.google.com/console)
2. Navigate to **"Users and permissions"** → **"Invite new users"**
3. Enter the service account email (found in your JSON file)
4. Set permissions:
   - **App permissions**: Select your app
   - **Account permissions**: 
     - ✅ View app information and download bulk reports (read-only)
     - ✅ Release apps to testing tracks
     - ✅ Release apps to production, exclude devices, and use Play App Signing
     - ✅ Manage store presence
5. Click **"Invite user"**
6. Click **"Send invite"**

### 4. Wait for Activation

⚠️ **IMPORTANT**: It can take up to 24 hours for the service account to become active!

### 5. JSON File Structure

Your downloaded JSON file should look like this:

```json
{
  "type": "service_account",
  "project_id": "your-project-id",
  "private_key_id": "key-id",
  "private_key": "-----BEGIN PRIVATE KEY-----\n...\n-----END PRIVATE KEY-----\n",
  "client_email": "google-play-deploy@your-project.iam.gserviceaccount.com",
  "client_id": "1234567890",
  "auth_uri": "https://accounts.google.com/o/oauth2/auth",
  "token_uri": "https://oauth2.googleapis.com/token",
  "auth_provider_x509_cert_url": "https://www.googleapis.com/oauth2/v1/certs",
  "client_x509_cert_url": "https://www.googleapis.com/robot/v1/metadata/x509/..."
}
```

## For GitHub Actions

1. Base64 encode the JSON file:
   ```bash
   base64 -i path/to/your-service-account.json | pbcopy
   ```

2. Add as GitHub secret:
   - Name: `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON`
   - Value: (paste the base64 encoded content)

## Security Best Practices

- **Never commit** this JSON file to your repository
- Store it in a password manager
- Rotate the key periodically
- Use least-privilege permissions
- Monitor usage in Google Cloud Console

## Troubleshooting

### "The current user has insufficient permissions"
- Wait 24 hours after creating the service account
- Verify permissions in Play Console
- Check that you invited the correct email

### "Package not found"
- Ensure your app is already published (at least internal testing)
- Check the package name matches exactly
- Verify the service account has app-level permissions

### Finding Existing Service Accounts
1. Google Cloud Console → IAM & Admin → Service Accounts
2. Look for accounts with names like:
   - `google-play-*`
   - `play-store-*`
   - `deployment-*`
3. Check the email matches what's in Play Console permissions