# Google Maps API Setup Guide

## 🔑 Getting Your Google Maps API Key

### Step 1: Create a Google Cloud Project

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Click on the project dropdown at the top
3. Click "New Project"
4. Enter project name (e.g., "LuckyDeep Rides")
5. Click "Create"

### Step 2: Enable Required APIs

Navigate to **APIs & Services > Library** and enable these APIs:

1. ✅ **Maps SDK for Android**
2. ✅ **Maps SDK for iOS** 
3. ✅ **Places API** (Required for autocomplete)
4. ✅ **Geocoding API** (Required for address conversion)
5. ✅ **Directions API** (Required for route display)
6. ✅ **Geolocation API** (Optional but recommended)

### Step 3: Create API Credentials

1. Go to **APIs & Services > Credentials**
2. Click **"+ CREATE CREDENTIALS"**
3. Select **"API Key"**
4. Copy the generated API key
5. Click **"Restrict Key"** (Recommended for security)

### Step 4: Configure API Key Restrictions (Recommended)

#### Application Restrictions:
- **For Development**: Select "None" 
- **For Production**: 
  - Android: Select "Android apps" and add your package name and SHA-1
  - iOS: Select "iOS apps" and add your bundle identifier

#### API Restrictions:
- Select "Restrict key"
- Choose these APIs:
  - Maps SDK for Android
  - Maps SDK for iOS
  - Places API
  - Geocoding API
  - Directions API

### Step 5: Add API Key to Your App

1. Open `lib/config/app_config.dart`
2. Replace `'YOUR_GOOGLE_MAPS_API_KEY'` with your actual API key:

```dart
static const String googleMapsApiKey = 'AIzaSyXXXXXXXXXXXXXXXXXXXXXXXXXXXXX';
```

### Step 6: Add API Key to Platform Configurations

#### Android Configuration:

Edit `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest>
    <application>
        <!-- Add this inside <application> tag -->
        <meta-data
            android:name="com.google.android.geo.API_KEY"
            android:value="YOUR_GOOGLE_MAPS_API_KEY"/>
    </application>
</manifest>
```

#### iOS Configuration:

Edit `ios/Runner/AppDelegate.swift`:

```swift
import UIKit
import Flutter
import GoogleMaps  // Add this import

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GMSServices.provideAPIKey("YOUR_GOOGLE_MAPS_API_KEY")  // Add this line
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

## 💰 Pricing (As of 2025)

Google Maps Platform offers **$200 free credit per month**.

### Free Tier Usage Limits:
- **Maps SDK**: 28,000 map loads/month free
- **Places API Autocomplete**: 1,000 requests/month free
- **Geocoding API**: 40,000 requests/month free
- **Directions API**: 40,000 requests/month free

### Cost After Free Tier:
- Places Autocomplete: $2.83 per 1,000 requests
- Geocoding: $5.00 per 1,000 requests
- Directions: $5.00 per 1,000 requests

## 🔒 Security Best Practices

1. **Never commit API keys to Git**
   - Add `lib/config/app_config.dart` to `.gitignore` if using real keys
   
2. **Use API key restrictions**
   - Restrict by package name (Android)
   - Restrict by bundle ID (iOS)
   - Restrict by API types
   
3. **Monitor usage**
   - Set up budget alerts in Google Cloud Console
   - Check usage regularly
   
4. **Use environment variables for production**
   - Store keys in CI/CD secrets
   - Use different keys for dev/staging/production

## 🧪 Testing

### Test Without Real API Key:
The app will work with basic functionality but autocomplete won't show real results. You'll see:
- Map displays correctly
- Current location works
- Manual location selection works
- But autocomplete search won't return results

### Test With Real API Key:
- Type in pickup/drop fields
- See real-time address suggestions
- Select from autocomplete results
- Locations automatically pinned on map

## 📚 Additional Resources

- [Google Maps Platform Documentation](https://developers.google.com/maps)
- [Places API Documentation](https://developers.google.com/maps/documentation/places/web-service)
- [API Key Best Practices](https://developers.google.com/maps/api-security-best-practices)
- [Pricing Calculator](https://mapsplatformtransition.withgoogle.com/calculator)

## ❗ Common Issues

### "API key not valid" error:
- Check if Places API is enabled
- Check API key restrictions
- Wait 5 minutes after creating key (propagation time)

### No autocomplete suggestions:
- Verify Places API is enabled
- Check API key in `app_config.dart`
- Check internet connection
- Verify API key restrictions allow your app

### "Request denied" error:
- Enable Billing in Google Cloud Console (required even for free tier)
- Check API restrictions
- Verify package name/bundle ID matches restrictions

---

**Need Help?** Check [Stack Overflow](https://stackoverflow.com/questions/tagged/google-maps) or [Google Maps Platform Support](https://developers.google.com/maps/support)

