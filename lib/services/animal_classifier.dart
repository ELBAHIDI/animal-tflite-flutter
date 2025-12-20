import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'dart:typed_data';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:tflite_flutter_helper/tflite_flutter_helper.dart';

class AnimalClassifierResult {
  final String label;
  final double confidence;
  final int confidence_percentage;

  AnimalClassifierResult({
    required this.label,
    required this.confidence,
    required this.confidence_percentage,
  });

  @override
  String toString() {
    return 'AnimalClassifierResult(label: $label, confidence: $confidence, percentage: $confidence_percentage%)';
  }
}

class AnimalClassifier {
  static const String _modelPath = 'assets/models/animal_model.tflite';
  static const String _labelPath = 'assets/labels/labels.txt';
  
  late Interpreter _interpreter;
  late List<String> _labels;
  
  late TensorImage _inputImage;
  bool _isInitialized = false;

  // Model input/output configurations
  static const int _inputImageWidth = 224;
  static const int _inputImageHeight = 224;
  static const int _imageChannels = 3;
  static const double _inputMean = 127.5;
  static const double _inputStd = 127.5;

  /// Initialize the classifier by loading the model and labels
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Load the TensorFlow Lite model
      _interpreter = await Interpreter.fromAsset(_modelPath);
      
      // Load the labels
      _labels = await _loadLabels();
      
      // Initialize input image
      _inputImage = TensorImage.fromList(
        [1, _inputImageHeight, _inputImageWidth, _imageChannels],
        TensorType.uint8,
      );
      
      _isInitialized = true;
      print('AnimalClassifier initialized successfully');
    } catch (e) {
      print('Error initializing AnimalClassifier: $e');
      rethrow;
    }
  }

  /// Load labels from assets
  Future<List<String>> _loadLabels() async {
    try {
      final labelsData = await rootBundle.loadString(_labelPath);
      return labelsData.split('\n').where((label) => label.isNotEmpty).toList();
    } catch (e) {
      print('Error loading labels: $e');
      return [];
    }
  }

  /// Process an image and return classification results
  Future<List<AnimalClassifierResult>> classifyImage(Uint8List imageBytes) async {
    if (!_isInitialized) {
      throw Exception('AnimalClassifier is not initialized. Call initialize() first.');
    }

    try {
      // Decode the image
      final image = img.decodeImage(imageBytes);
      if (image == null) {
        throw Exception('Failed to decode image');
      }

      // Preprocess the image
      final processedImage = _preprocessImage(image);

      // Run inference
      final output = await _runInference(processedImage);

      // Process and sort results
      final results = _processOutput(output);

      return results;
    } catch (e) {
      print('Error classifying image: $e');
      rethrow;
    }
  }

  /// Preprocess the image for model input
  Uint8List _preprocessImage(img.Image image) {
    // Resize image to model input size
    final resizedImage = img.copyResize(
      image,
      width: _inputImageWidth,
      height: _inputImageHeight,
    );

    // Convert to bytes and normalize
    final imageData = Uint8List(_inputImageWidth * _inputImageHeight * _imageChannels);
    int pixelIndex = 0;

    for (int y = 0; y < _inputImageHeight; y++) {
      for (int x = 0; x < _inputImageWidth; x++) {
        final pixel = resizedImage.getPixelSafe(x, y);
        
        // Extract RGB channels
        final r = img.getRed(pixel).toInt();
        final g = img.getGreen(pixel).toInt();
        final b = img.getBlue(pixel).toInt();

        // Normalize pixel values: (value - mean) / std
        imageData[pixelIndex++] = ((r - _inputMean) / _inputStd).toInt().clamp(0, 255);
        imageData[pixelIndex++] = ((g - _inputMean) / _inputStd).toInt().clamp(0, 255);
        imageData[pixelIndex++] = ((b - _inputMean) / _inputStd).toInt().clamp(0, 255);
      }
    }

    return imageData;
  }

  /// Run model inference
  Future<List<dynamic>> _runInference(Uint8List imageData) async {
    try {
      // Load image data into tensor
      _inputImage.loadUint8List(imageData);

      // Prepare input and output
      final input = [_inputImage.buffer];
      final output = {0: List(_labels.length).cast<double>()};

      // Run the interpreter
      _interpreter.run(input, output);

      return output[0]!;
    } catch (e) {
      print('Error running inference: $e');
      rethrow;
    }
  }

  /// Process model output and return sorted results
  List<AnimalClassifierResult> _processOutput(List<dynamic> output) {
    final results = <AnimalClassifierResult>[];

    for (int i = 0; i < output.length && i < _labels.length; i++) {
      final confidence = output[i] as double;
      
      // Apply softmax if needed (usually already applied by model)
      final normalizedConfidence = _applySoftmax(output)[i];

      results.add(
        AnimalClassifierResult(
          label: _labels[i],
          confidence: normalizedConfidence,
          confidence_percentage: (normalizedConfidence * 100).toInt(),
        ),
      );
    }

    // Sort by confidence in descending order
    results.sort((a, b) => b.confidence.compareTo(a.confidence));

    return results;
  }

  /// Apply softmax to raw output scores
  List<double> _applySoftmax(List<dynamic> scores) {
    final doubleScores = scores.cast<double>();
    final maxScore = doubleScores.reduce((a, b) => a > b ? a : b);
    
    final expScores = doubleScores.map((score) => (score - maxScore).exp()).toList();
    final sumExp = expScores.reduce((a, b) => a + b);
    
    return expScores.map((exp) => exp / sumExp).toList();
  }

  /// Get the top classification result
  Future<AnimalClassifierResult?> classifyImageGetTop(Uint8List imageBytes) async {
    final results = await classifyImage(imageBytes);
    return results.isNotEmpty ? results.first : null;
  }

  /// Get top N classification results
  Future<List<AnimalClassifierResult>> classifyImageGetTopN(
    Uint8List imageBytes,
    int n,
  ) async {
    final results = await classifyImage(imageBytes);
    return results.take(n).toList();
  }

  /// Check if classifier is initialized
  bool get isInitialized => _isInitialized;

  /// Get model input size
  Map<String, int> get modelInputSize {
    return {
      'width': _inputImageWidth,
      'height': _inputImageHeight,
      'channels': _imageChannels,
    };
  }

  /// Get number of labels
  int get labelCount => _labels.length;

  /// Get all labels
  List<String> get labels => List.unmodifiable(_labels);

  /// Dispose resources
  void dispose() {
    if (_isInitialized) {
      _interpreter.delete();
      _isInitialized = false;
      print('AnimalClassifier disposed');
    }
  }
}
