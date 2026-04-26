# POS Offline - Deployment Guide

Complete instructions for building and deploying POS Offline to iOS and Android platforms.

## Prerequisites

### Required Tools
- Flutter SDK 3.11 or later
- Dart SDK 3.11 or later
- Xcode 14+ (for iOS)
- Android Studio 2023.1+ or Android SDK Tools
- CocoaPods (for iOS dependencies)

### System Requirements
- macOS 12+, Linux, or Windows 10+
- 8GB RAM minimum
- 10GB free disk space

## General Setup

### 1. Environment Configuration
```bash
# Verify Flutter installation
flutter --version

# Get all dependencies
flutter pub get

# Generate necessary files
flutter pub run build_runner build
```

### 2. Build Configuration
```bash
# Analyze code for issues
flutter analyze

# Run tests before deployment
flutter test

# Check formatting
dart format lib/ --line-length=100
```

## Android Deployment

### 1. Prerequisites
- Android SDK 21+ (API level)
- Android Gradle Plugin 7.0+
- Gradle 7.0+

### 2. App Signing Configuration

#### Generate Signing Key
```bash
keytool -genkey -v -keystore ~/key.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias pos-app-key

# When prompted, enter details:
# Keystore password: [create secure password]
# Key password: [same or different password]
# Store in secure location
```

#### Configure Gradle Signing
Create or edit `android/key.properties`:
```properties
storeFile=/path/to/key.jks
storePassword=your_keystore_password
keyPassword=your_key_password
keyAlias=pos-app-key
```

Edit `android/app/build.gradle`:
```gradle
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

android {
    ...
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile file(keystoreProperties['storeFile'])
            storePassword keystoreProperties['storePassword']
        }
    }
    buildTypes {
        release {
            signingConfig signingConfigs.release
        }
    }
}
```

### 3. Build Android APK
```bash
# Build release APK
flutter build apk --release

# Output location: build/app/outputs/apk/release/app-release.apk

# For split APKs (if needed):
flutter build apk --release --split-per-abi
```

### 4. Build Android App Bundle (for Play Store)
```bash
# Build App Bundle for Google Play
flutter build appbundle --release

# Output location: build/app/outputs/bundle/release/app-release.aab
```

### 5. Google Play Store Deployment

#### Setup
1. Create Google Play Developer account (one-time $25 fee)
2. Create application on Google Play Console
3. Complete merchant and business information
4. Set up app pricing and distribution

#### Upload Steps
1. Go to Google Play Console
2. Select your app
3. Navigate to Release → Production
4. Click "Create new release"
5. Upload `app-release.aab` file
6. Fill in release notes (minimum 500 characters)
7. Review and confirm
8. Submit for review (typically 2-4 hours)

#### Store Listing
- Add app title and description
- Upload screenshots (minimum 2)
- Add feature graphic (1024x500px)
- Set category and content rating
- Fill required information
- Publish

### 6. Android Testing Devices
```bash
# List connected devices
flutter devices

# Build and run on specific device
flutter install -d <device_id>

# Run tests on device
flutter test -d <device_id>
```

## iOS Deployment

### 1. Prerequisites
- Xcode 14+
- iOS 11.0+ minimum deployment target
- Apple Developer Program membership

### 2. Apple Developer Setup

#### Certificates and Identifiers
1. Go to [Apple Developer Account](https://developer.apple.com)
2. Sign in to Developer Account
3. Navigate to Certificates, Identifiers & Profiles
4. Create App ID (Bundle ID format: `com.yourdomain.posapp`)
5. Create provisioning profiles (Development and Distribution)
6. Download and install certificates

#### Local Setup
```bash
# Open iOS folder
cd ios

# Update Flutter pods
pod install --repo-update

# Return to project root
cd ..
```

### 3. Xcode Configuration

#### Open iOS Project
```bash
# Open Xcode
open ios/Runner.xcworkspace

# Important: Use .xcworkspace, not .xcodeproj
```

#### Configure Signing
1. Select "Runner" project
2. Select "Runner" target
3. Go to Signing & Capabilities
4. Select your Team
5. Set Bundle Identifier: `com.yourdomain.posapp`
6. Verify provisioning profile

### 4. Build iOS App

#### Development Build
```bash
flutter build ios --debug
```

#### Release Build
```bash
# Build for physical device
flutter build ios --release

# Output: build/ios/iphoneos/Runner.app
```

### 5. Create IPA for Distribution

#### Using Flutter
```bash
flutter build ipa --release
# Output: build/ios/ipa/pos_app.ipa
```

#### Using Xcode (Alternative)
1. Open `ios/Runner.xcworkspace` in Xcode
2. Select "Runner" target
3. Set Build Configuration to "Release"
4. Product → Scheme → Edit Scheme
5. Set Run configuration to Release
6. Product → Archive
7. Distribute App
8. Choose distribution method (App Store, TestFlight, etc.)

### 6. App Store Deployment

#### App Store Connect Setup
1. Go to [App Store Connect](https://appstoreconnect.apple.com)
2. Create new app
3. Fill required information:
   - Name
   - Bundle ID
   - SKU
   - User access

#### Upload to TestFlight
```bash
# Requires Xcode and valid App Store credentials
# The .ipa file is automatically uploaded
```

#### Prepare for App Store Review
1. Complete app information in App Store Connect
2. Add screenshots for all device sizes
3. Write compelling description
4. Set keywords and category
5. Add privacy policy URL
6. Configure pricing and availability
7. Fill app review information
8. Add release notes
9. Submit for review

#### Review Process
- Initial review: 24-48 hours
- Standard review: 1-7 days
- Complex apps: may take longer
- Apple provides detailed feedback if rejected

### 7. iOS Versioning
```bash
# Update version in pubspec.yaml
version: 1.0.0+1

# Then build:
flutter build ios --release
```

## TestFlight (iOS Beta Testing)

### 1. Setup
1. Add testers in App Store Connect
2. Create build numbers (increment +1 for each build)
3. Upload to TestFlight

### 2. Testing
```bash
# Testers receive TestFlight invite
# Download via TestFlight app
# Provide feedback in App Store Connect
```

## Post-Deployment

### 1. Monitoring
- Monitor app crashes in Google Play Console / App Store Connect
- Review user ratings and reviews
- Check analytics for usage patterns
- Monitor performance metrics

### 2. Updates
```bash
# For bug fixes or updates:
1. Increment version in pubspec.yaml
2. Build new APK/IPA
3. Submit to respective stores
4. Provide release notes
5. Follow same approval process
```

### 3. Maintenance
- Monitor error logs
- Fix reported issues quickly
- Maintain 4.5+ star rating
- Respond to user reviews
- Keep dependencies updated

## CI/CD Pipeline (Optional)

### GitHub Actions Example
```yaml
name: Deploy to Google Play

on:
  push:
    tags:
      - 'v*'

jobs:
  build:
    runs-on: ubuntu-latest
    
    steps:
      - uses: actions/checkout@v3
      
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.11.0'
      
      - run: flutter pub get
      - run: flutter test
      
      - name: Build APK
        run: flutter build apk --release
      
      - name: Build App Bundle
        run: flutter build appbundle --release
      
      - name: Upload to Google Play
        uses: r0adkll/upload-google-play@v1
        with:
          serviceAccountJsonPlainText: ${{ secrets.PLAY_STORE_KEY }}
          packageName: com.yourdomain.posapp
          releaseFiles: 'build/app/outputs/bundle/release/app-release.aab'
          track: production
```

## Troubleshooting

### Android Issues
- **Gradle sync failed**: Run `flutter clean && flutter pub get`
- **Build fails with signing error**: Verify `key.properties` configuration
- **APK too large**: Enable ProGuard: `minifyEnabled true` in build.gradle

### iOS Issues
- **CocoaPods errors**: Run `cd ios && pod deintegrate && pod install --repo-update && cd ..`
- **Certificate errors**: Verify Apple Developer certificates are current
- **Build fails**: Try `flutter clean` and rebuild

### General Issues
- **Dependency version conflicts**: Run `flutter pub upgrade`
- **Platform-specific issues**: Check Flutter and platform SDK versions
- **Test failures**: Run `flutter test` and fix failing tests

## Release Checklist

- [ ] Increment version in `pubspec.yaml`
- [ ] Update CHANGELOG.md with new features/fixes
- [ ] Run `flutter analyze` - no errors
- [ ] Run `flutter test` - all tests pass
- [ ] Test on physical devices
- [ ] Build APK/IPA successfully
- [ ] Verify app functionality on test device
- [ ] Prepare release notes
- [ ] Submit to respective stores
- [ ] Monitor for crashes/issues in first 24 hours
- [ ] Respond to user reviews

## Security Considerations

### Before Release
- Rotate signing keys if compromised
- Verify no sensitive data in code
- Check database encryption
- Test backup/restore functionality
- Verify app permissions are justified

### Ongoing
- Monitor for security advisories
- Update dependencies regularly
- Fix security vulnerabilities immediately
- Monitor user data handling
