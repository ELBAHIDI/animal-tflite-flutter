# Animal TFLite Flutter

A Flutter application that leverages TensorFlow Lite to perform real-time animal detection and classification on mobile devices.

## Project Description

**Animal TFLite Flutter** is a mobile application built with Flutter that integrates TensorFlow Lite (TFLite) models for detecting and classifying various animal species in real-time. The application uses device camera input to identify animals and provide instant feedback without requiring internet connectivity.

### Key Features

- **Real-time Animal Detection**: Process camera feed for live animal detection
- **Multi-species Classification**: Identify multiple animal species with high accuracy
- **Offline Inference**: Run predictions entirely on-device using TFLite models
- **Cross-platform**: Works on both iOS and Android platforms
- **Efficient Performance**: Optimized for mobile hardware with minimal latency
- **User-friendly Interface**: Intuitive UI for easy interaction and result visualization

## Setup Instructions

### Prerequisites

- Flutter SDK (version 3.0 or higher)
- Dart SDK (version 2.19 or higher)
- Android Studio / Xcode for platform-specific development
- Android NDK (for Android development)
- iOS Deployment Target: 12.0 or higher
- Android Minimum SDK: API level 21 or higher

### Installation Steps

#### 1. Clone the Repository

```bash
git clone https://github.com/ELBAHIDI/animal-tflite-flutter.git
cd animal-tflite-flutter
```

#### 2. Install Dependencies

```bash
flutter pub get
```

#### 3. Configure Platform-Specific Requirements

**For Android:**

Ensure your `android/app/build.gradle` includes:

```gradle
android {
    compileSdkVersion 33
    
    defaultConfig {
        minSdkVersion 21
        targetSdkVersion 33
    }
}

dependencies {
    implementation 'org.tensorflow:tensorflow-lite:2.13.0'
    implementation 'org.tensorflow:tensorflow-lite-gpu:2.13.0'
    implementation 'org.tensorflow:tensorflow-lite-support:0.4.4'
}
```

**For iOS:**

Update `ios/Podfile`:

```ruby
post_install do |installer|
  installer.pods_project.targets.each do |target|
    flutter_additional_ios_build_settings(target)
    target.build_configurations.each do |config|
      config.build_settings['GCC_PREPROCESSOR_DEFINITIONS'] ||= [
        '$(inherited)',
        'TENSORFLOW_LITE_METAL=1',
      ]
    end
  end
end
```

#### 4. Run the Application

```bash
# Run on connected device or emulator
flutter run

# Run on specific device
flutter run -d <device_id>

# Build release version
flutter build apk --release
flutter build ios --release
```

## Model Integration Guide

### TFLite Model Overview

This project uses TensorFlow Lite models optimized for mobile inference. The models are trained to detect and classify various animal species.

### Model Files

Models should be placed in the `assets/models/` directory:

```
assets/
├── models/
│   ├── animal_detection.tflite      # Detection model
│   └── animal_classification.tflite  # Classification model
└── labels/
    └── animal_labels.txt             # Class labels (one per line)
```

### Adding Your TFLite Model

#### 1. Prepare the Model

Ensure your TFLite model:
- Is quantized for optimal mobile performance
- Contains appropriate input/output specifications
- Is tested for accuracy on target devices

#### 2. Update pubspec.yaml

Add model files to assets:

```yaml
flutter:
  assets:
    - assets/models/animal_detection.tflite
    - assets/models/animal_classification.tflite
    - assets/labels/animal_labels.txt
```

#### 3. Load Model in Code

```dart
import 'package:tflite_flutter/tflite_flutter.dart';

class AnimalDetector {
  late Interpreter _interpreter;
  
  Future<void> loadModel() async {
    try {
      _interpreter = await Interpreter.fromAsset('assets/models/animal_detection.tflite');
      print('Model loaded successfully');
    } catch (e) {
      print('Error loading model: $e');
    }
  }
  
  Future<List<dynamic>> detectAnimal(List<dynamic> input) async {
    final output = List<dynamic>.filled(1, null);
    _interpreter.run(input, output);
    return output;
  }
  
  void dispose() {
    _interpreter.close();
  }
}
```

#### 4. Run Inference

```dart
Future<void> runInference(Uint8List imageData) async {
  // Preprocess image data
  List<dynamic> input = preprocessImage(imageData);
  
  // Run inference
  List<dynamic> output = await detector.detectAnimal(input);
  
  // Process results
  List<String> predictions = postprocessResults(output);
  
  // Display results to user
  updateUI(predictions);
}
```

### Model Input/Output Specifications

#### Input
- **Shape**: [1, 224, 224, 3] (batch_size, height, width, channels)
- **Type**: float32 (values normalized to 0-1 range)
- **Format**: RGB image data

#### Output
- **Confidence Scores**: Array of class probabilities
- **Class Index**: Index of the highest confidence prediction
- **Bounding Boxes** (if detection model): [x, y, width, height] coordinates

### Preprocessing Images

```dart
Uint8List preprocessImage(Uint8List rawImage) {
  // Convert image to RGB format
  // Resize to model input dimensions (224x224)
  // Normalize pixel values to 0-1 range
  // Convert to Float32List
  
  return processedImageData;
}
```

### Post-processing Results

```dart
List<String> postprocessResults(List<dynamic> output) {
  List<String> predictions = [];
  
  // Parse output tensor
  List<double> scores = output[0].cast<double>();
  
  // Find top predictions
  List<MapEntry<int, double>> sorted = scores
      .asMap()
      .entries
      .toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  
  // Get labels and confidence scores
  for (int i = 0; i < 3; i++) {
    int classIndex = sorted[i].key;
    double confidence = sorted[i].value;
    String label = animalLabels[classIndex];
    predictions.add('$label: ${(confidence * 100).toStringAsFixed(2)}%');
  }
  
  return predictions;
}
```

### GPU Acceleration (Optional)

For faster inference, enable GPU delegate:

```dart
var gpuDelegateV2 = GpuDelegateV2(options: GpuDelegateOptionsV2());

_interpreter = await Interpreter.fromAsset(
  'assets/models/animal_detection.tflite',
  options: InterpreterOptions()..addDelegate(gpuDelegateV2)
);
```

### Model Optimization Tips

1. **Quantization**: Use INT8 quantization to reduce model size
2. **Pruning**: Remove unnecessary weights to decrease memory footprint
3. **Model Selection**: Choose appropriate model size for target devices
4. **Batch Processing**: Optimize for typical image resolution
5. **Hardware Acceleration**: Leverage NNAPI on Android and Metal on iOS

## Dependencies

Add these to `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  tflite_flutter: ^0.10.4
  image: ^4.0.0
  camera: ^0.10.0
  image_picker: ^0.8.0
  permission_handler: ^11.4.0
```

## Usage Example

```dart
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Animal TFLite',
      home: AnimalDetectionScreen(),
    );
  }
}
```

## Troubleshooting

### Common Issues

**Issue**: Model fails to load
- **Solution**: Verify model file is in correct path and `pubspec.yaml` is updated

**Issue**: Inference is slow
- **Solution**: Enable GPU acceleration or reduce input image size

**Issue**: Permission errors on Android/iOS
- **Solution**: Check AndroidManifest.xml and Info.plist permissions

**Issue**: Model predictions are inaccurate
- **Solution**: Verify input preprocessing matches model training specs

## Performance Metrics

- **Average Inference Time**: ~100-200ms (depends on device)
- **Model Size**: 15-50MB (depending on complexity)
- **Memory Usage**: 50-150MB (runtime)
- **Accuracy**: 85-95% (varies by animal species)

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/improvement`)
3. Commit your changes (`git commit -am 'Add improvement'`)
4. Push to the branch (`git push origin feature/improvement`)
5. Submit a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For issues, questions, or suggestions, please open an issue on the GitHub repository.

## Acknowledgments

- TensorFlow Lite team for the excellent mobile ML framework
- Flutter community for great documentation and packages
- Contributors and testers who helped improve this project

---

**Last Updated**: December 19, 2025
