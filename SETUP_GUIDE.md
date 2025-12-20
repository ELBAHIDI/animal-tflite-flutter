# Animal TFLite Flutter - Setup Guide

Welcome to the Animal TFLite Flutter project! This guide will walk you through the complete setup process to get the app running on your development environment.

## Table of Contents

- [Prerequisites](#prerequisites)
- [Project Setup](#project-setup)
- [Adding the TFLite Model](#adding-the-tflite-model)
- [Installing Dependencies](#installing-dependencies)
- [Platform-Specific Setup](#platform-specific-setup)
  - [Android Setup](#android-setup)
  - [iOS Setup](#ios-setup)
- [Adding Permissions](#adding-permissions)
- [Running the App](#running-the-app)
- [Integrating the Model](#integrating-the-model)
- [Troubleshooting](#troubleshooting)

## Prerequisites

Before you begin, ensure you have the following installed:

- **Flutter SDK** (v2.5 or higher)
  - Download from: https://flutter.dev/docs/get-started/install
  
- **Dart SDK** (included with Flutter)

- **Android Setup:**
  - Android Studio or Android SDK
  - Minimum SDK Version: 21
  - Target SDK Version: 33+
  - Java Development Kit (JDK) 8 or higher

- **iOS Setup:**
  - Xcode 13.0 or higher
  - CocoaPods
  - iOS Deployment Target: 12.0 or higher

- **Git** for version control

- **A code editor** (VS Code, Android Studio, or IntelliJ IDEA)

Verify your setup by running:
```bash
flutter doctor
```

All items should show a checkmark (✓). If any items are missing, follow the prompts to install them.

## Project Setup

1. **Clone the repository:**
```bash
git clone https://github.com/ELBAHIDI/animal-tflite-flutter.git
cd animal-tflite-flutter
```

2. **Get the Flutter packages:**
```bash
flutter pub get
```

3. **Create necessary directories (if not already present):**
```bash
mkdir -p assets/models
mkdir -p assets/labels
```

## Adding the TFLite Model

### Step 1: Prepare Your Model

Ensure you have:
- A TensorFlow Lite model file (`.tflite` format)
- A labels file (`.txt` format) - one label per line

Example labels file content:
```
cat
dog
bird
rabbit
elephant
```

### Step 2: Add Model to Project

1. **Copy your model file:**
```bash
cp your-model.tflite assets/models/
cp your-labels.txt assets/labels/
```

2. **Update `pubspec.yaml`:**

Add your model and labels files to the assets section:

```yaml
flutter:
  assets:
    - assets/models/your-model.tflite
    - assets/labels/your-labels.txt
```

### Step 3: Verify Asset Configuration

Run:
```bash
flutter pub get
```

## Installing Dependencies

### 1. TFLite Plugin

Add the TFLite Dart package to your `pubspec.yaml`:

```yaml
dependencies:
  tflite: ^1.1.2
  image_picker: ^0.8.5+1
  camera: ^0.10.0
  permission_handler: ^11.4.0
  flutter:
    sdk: flutter
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Update Your Code

In your `main.dart` or initialization file:

```dart
import 'package:tflite/tflite.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Tflite.loadModel(
    model: 'assets/models/your-model.tflite',
    labels: 'assets/labels/your-labels.txt',
  );
  runApp(const MyApp());
}
```

## Platform-Specific Setup

### Android Setup

#### Step 1: Update Android Configuration

Edit `android/app/build.gradle`:

```gradle
android {
    compileSdkVersion 33
    
    defaultConfig {
        applicationId "com.example.animal_tflite_flutter"
        minSdkVersion 21
        targetSdkVersion 33
        versionCode 1
        versionName "1.0.0"
    }
    
    buildTypes {
        release {
            signingConfig signingConfigs.debug
        }
    }
}
```

#### Step 2: Update Gradle Dependencies

In the same file, ensure you have:

```gradle
dependencies {
    implementation 'org.tensorflow:tensorflow-lite:2.11.0'
    implementation 'org.tensorflow:tensorflow-lite-gpu:2.11.0'
    implementation 'org.tensorflow:tensorflow-lite-support:0.4.4'
}
```

#### Step 3: Configure Java Version

Add to `android/app/build.gradle`:

```gradle
compileOptions {
    sourceCompatibility JavaVersion.VERSION_11
    targetCompatibility JavaVersion.VERSION_11
}
```

#### Step 4: Verify Android Configuration

```bash
cd android
./gradlew clean
cd ..
```

### iOS Setup

#### Step 1: Update Podfile

Edit `ios/Podfile`:

1. Uncomment the platform line and set minimum version:
```ruby
platform :ios, '12.0'
```

2. Add TensorFlow Lite pod:
```ruby
post_install do |installer|
  installer.pods_project.targets.each do |target|
    flutter_additional_ios_build_settings(target)
    target.build_configurations.each do |config|
      config.build_settings['GCC_PREPROCESSOR_DEFINITIONS'] ||= [
        '$(inherited)',
        'TENSORFLOW_LITE_ALLOW_STATICALLY_LINKED_INIT_ALL=1',
      ]
    end
  end
end
```

#### Step 2: Install CocoaPods Dependencies

```bash
cd ios
pod deintegrate
pod install
cd ..
```

#### Step 3: Update Info.plist

Add camera and photo library permissions (see [Adding Permissions](#adding-permissions) section).

## Adding Permissions

### Android Permissions

Edit `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.example.animal_tflite_flutter">

    <!-- Camera Permission -->
    <uses-permission android:name="android.permission.CAMERA" />
    
    <!-- Storage Permissions -->
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
    <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
    
    <!-- Internet Permission -->
    <uses-permission android:name="android.permission.INTERNET" />

    <application>
        <!-- Your application configuration -->
    </application>
</manifest>
```

### iOS Permissions

Edit `ios/Runner/Info.plist`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <!-- Camera Permission -->
    <key>NSCameraUsageDescription</key>
    <string>This app needs camera access to identify animals.</string>
    
    <!-- Photo Library Permission -->
    <key>NSPhotoLibraryUsageDescription</key>
    <string>This app needs photo library access to select images for animal identification.</string>
    
    <!-- Photo Library Add-Only Permission -->
    <key>NSPhotoLibraryAddOnlyUsageDescription</key>
    <string>This app needs access to save photos.</string>
    
    <!-- Your other configurations -->
</dict>
</plist>
```

### Runtime Permission Handling (Dart)

Add to your main widget or initialization:

```dart
import 'package:permission_handler/permission_handler.dart';

Future<void> requestPermissions() async {
  final cameraStatus = await Permission.camera.request();
  final storageStatus = await Permission.storage.request();

  if (cameraStatus.isDenied || storageStatus.isDenied) {
    print('Permissions denied');
  } else if (cameraStatus.isPermanentlyDenied || storageStatus.isPermanentlyDenied) {
    openAppSettings();
  }
}
```

## Running the App

### Option 1: Run on Connected Device/Emulator

1. **Check connected devices:**
```bash
flutter devices
```

2. **Run the app:**
```bash
flutter run
```

3. **Run with specific device:**
```bash
flutter run -d <device_id>
```

### Option 2: Run on Android Emulator

1. **List available emulators:**
```bash
emulator -list-avds
```

2. **Start an emulator:**
```bash
emulator -avd <emulator_name>
```

3. **Run the app:**
```bash
flutter run
```

### Option 3: Run on iOS Simulator

1. **Start iOS Simulator:**
```bash
open -a Simulator
```

2. **Run the app:**
```bash
flutter run
```

### Option 4: Release Build

**Android:**
```bash
flutter build apk --release
```

**iOS:**
```bash
flutter build ios --release
```

## Integrating the Model

### Step 1: Load the Model

Create a service class for TFLite operations:

```dart
import 'package:tflite/tflite.dart';

class TFLiteService {
  static Future<void> loadModel() async {
    try {
      String result = await Tflite.loadModel(
        model: 'assets/models/your-model.tflite',
        labels: 'assets/labels/your-labels.txt',
      );
      print('Model loaded: $result');
    } catch (e) {
      print('Error loading model: $e');
    }
  }

  static Future<void> unloadModel() async {
    await Tflite.close();
  }
}
```

### Step 2: Run Inference

```dart
Future<List<dynamic>> classifyImage(String imagePath) async {
  try {
    var recognitions = await Tflite.runModelOnImage(
      path: imagePath,
      numResults: 5,
      threshold: 0.1,
      imageMean: 127.5,
      imageStd: 127.5,
    );
    return recognitions ?? [];
  } catch (e) {
    print('Error running inference: $e');
    return [];
  }
}
```

### Step 3: Display Results

```dart
Widget buildResultsList(List<dynamic> recognitions) {
  return ListView.builder(
    itemCount: recognitions.length,
    itemBuilder: (context, index) {
      return ListTile(
        title: Text('${recognitions[index]['label']}'),
        subtitle: Text(
          'Confidence: ${(recognitions[index]['confidence'] * 100).toStringAsFixed(2)}%',
        ),
      );
    },
  );
}
```

### Step 4: Handle Camera/Image Input

```dart
import 'package:image_picker/image_picker.dart';

Future<void> pickAndClassifyImage() async {
  final picker = ImagePicker();
  final pickedFile = await picker.pickImage(source: ImageSource.gallery);

  if (pickedFile != null) {
    var recognitions = await classifyImage(pickedFile.path);
    setState(() {
      results = recognitions;
    });
  }
}
```

## Troubleshooting

### Common Issues and Solutions

#### 1. Model Not Loading

**Problem:** `Error loading model`

**Solutions:**
- Verify the model path is correct in `pubspec.yaml`
- Ensure the model file is in the correct directory (`assets/models/`)
- Check that `flutter pub get` was executed after modifying `pubspec.yaml`
- Run `flutter clean` and rebuild:
  ```bash
  flutter clean
  flutter pub get
  flutter run
  ```

#### 2. Permission Denied Errors

**Problem:** Camera or storage access denied

**Solutions:**
- Verify permissions are added to `AndroidManifest.xml` (Android)
- Check `Info.plist` has proper permission descriptions (iOS)
- Request runtime permissions in code
- On Android, go to Settings > App > Permissions and manually enable

#### 3. Gradle Build Failures

**Problem:** `Gradle build failed`

**Solutions:**
- Clean build:
  ```bash
  cd android
  ./gradlew clean
  cd ..
  flutter clean
  flutter pub get
  ```
- Ensure Gradle version compatibility (use Gradle 7.0+)
- Update Java to version 11+
- Check `build.gradle` has correct SDK versions

#### 4. CocoaPods Errors on iOS

**Problem:** `Pod install failed` or `Framework not found TensorFlowLite`

**Solutions:**
- Deintegrate and reinstall pods:
  ```bash
  cd ios
  rm Podfile.lock
  pod deintegrate
  pod install
  cd ..
  ```
- Update CocoaPods:
  ```bash
  sudo gem install cocoapods
  ```
- Clear Xcode build cache:
  ```bash
  rm -rf ~/Library/Developer/Xcode/DerivedData/*
  ```

#### 5. Image Classification Not Working

**Problem:** Model returns empty results or very low confidence

**Solutions:**
- Ensure image format is compatible (JPEG, PNG)
- Check image dimensions match model input requirements
- Verify labels file is properly formatted (one label per line)
- Ensure preprocessing parameters (imageMean, imageStd) are correct
- Check if model file is corrupted - re-download if necessary

#### 6. App Crashes on Startup

**Problem:** App crashes immediately after launch

**Solutions:**
- Check logcat (Android):
  ```bash
  flutter logs
  ```
- Check Xcode console (iOS) for detailed errors
- Ensure all permissions are properly declared
- Verify TFLite package is compatible with your Flutter version
- Try `flutter pub upgrade` to get compatible versions

#### 7. Low Inference Performance

**Problem:** Inference is very slow

**Solutions:**
- Use GPU delegate:
  ```dart
  await Tflite.loadModel(
    model: 'assets/models/your-model.tflite',
    labels: 'assets/labels/your-labels.txt',
    useGpuDelegate: true,  // Android only
  );
  ```
- Run inference on a background thread:
  ```dart
  await compute(classifyImage, imagePath);
  ```
- Use a smaller model
- Reduce input image resolution
- Lower the `numResults` parameter

#### 8. Dependency Version Conflicts

**Problem:** Pub get fails with version conflicts

**Solutions:**
- Check `pubspec.lock` for conflicts
- Update all packages:
  ```bash
  flutter pub upgrade
  ```
- Use compatible versions:
  ```yaml
  dependencies:
    tflite: ^1.1.2
    image_picker: ^0.8.5+1
    camera: ^0.10.0
    permission_handler: ^11.4.0
  ```

### Getting Help

If you encounter issues not listed above:

1. Check the official TensorFlow Lite documentation: https://www.tensorflow.org/lite
2. Review TFLite Flutter package issues: https://pub.dev/packages/tflite
3. Search Stack Overflow with relevant tags
4. Open an issue on this repository with:
   - Error logs and stack traces
   - Device/OS information
   - Steps to reproduce
   - Your `pubspec.yaml` file

### Debugging Tips

**Enable verbose logging:**
```bash
flutter run -v
```

**Check device logs in real-time:**
```bash
flutter logs
```

**Hot reload during development:**
```
Press 'r' in the terminal to hot reload
Press 'R' to hot restart
```

**Run tests:**
```bash
flutter test
```

---

## Next Steps

Once the app is running successfully:

1. Customize the UI to match your design
2. Fine-tune the model parameters for better accuracy
3. Add additional features (image filters, history, etc.)
4. Test on real devices before distribution
5. Consider model optimization for production

## Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [TensorFlow Lite Guide](https://www.tensorflow.org/lite)
- [TFLite Dart Package](https://pub.dev/packages/tflite)
- [Flutter Permissions](https://pub.dev/packages/permission_handler)
- [Image Picker Package](https://pub.dev/packages/image_picker)

---

**Last Updated:** December 20, 2025

If you found this guide helpful, please consider starring the repository!
