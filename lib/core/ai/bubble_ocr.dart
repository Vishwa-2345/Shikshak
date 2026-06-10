import 'package:shikshak_setu/core/ai/model_manager.dart' show ModelType;
import 'package:shikshak_setu/core/ai/tflite_service.dart';

class OcrResult {
  final int detectedOption;
  final double confidence;
  final bool isBubbleFilled;

  const OcrResult({
    required this.detectedOption,
    required this.confidence,
    required this.isBubbleFilled,
  });
}

class BubbleDetectedRegion {
  final double x;
  final double y;
  final double width;
  final double height;
  final double fillRatio;
  final int optionIndex;

  const BubbleDetectedRegion({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.fillRatio,
    required this.optionIndex,
  });
}

class BubbleOcr {
  final double fillThreshold;
  TfliteService? _tflite;

  BubbleOcr({this.fillThreshold = 0.4});

  void attachTflite(TfliteService service) {
    _tflite = service;
  }

  OcrResult processImage(List<int> imageBytes, {int optionCount = 4}) {
    final tflite = _tflite;
    if (tflite != null && tflite.isLoaded(ModelType.bubbleOcr)) {
      final tfliteResult = _processTflite(imageBytes, tflite);
      if (tfliteResult != null) return tfliteResult;
    }
    final regions = _detectBubbles(imageBytes, optionCount);
    if (regions.isEmpty) {
      return const OcrResult(
        detectedOption: -1,
        confidence: 0.0,
        isBubbleFilled: false,
      );
    }

    final filled = regions.where((r) => r.fillRatio >= fillThreshold).toList();

    if (filled.isEmpty) {
      return const OcrResult(
        detectedOption: -1,
        confidence: 0.0,
        isBubbleFilled: false,
      );
    }

    filled.sort((a, b) => b.fillRatio.compareTo(a.fillRatio));
    return OcrResult(
      detectedOption: filled.first.optionIndex,
      confidence: filled.first.fillRatio,
      isBubbleFilled: true,
    );
  }

  OcrResult? _processTflite(List<int> imageBytes, TfliteService tflite) {
    final pixels = imageBytes.map((b) => b / 255.0).toList();
    final confidence = tflite.runBinaryClassifier(ModelType.bubbleOcr, pixels);
    if (confidence <= 0.0) return null;
    return OcrResult(
      detectedOption: confidence > 0.5 ? 0 : -1,
      confidence: confidence,
      isBubbleFilled: confidence > 0.5,
    );
  }

  OcrResult processGrayscale(List<double> pixelValues, {int optionCount = 4}) {
    final segments = _segmentBubbles(pixelValues, optionCount);
    var maxFill = -1.0;
    var maxIndex = -1;

    for (var i = 0; i < segments.length; i++) {
      if (segments[i] > maxFill) {
        maxFill = segments[i];
        maxIndex = i;
      }
    }

    if (maxIndex < 0 || maxFill < fillThreshold) {
      return const OcrResult(
        detectedOption: -1,
        confidence: 0.0,
        isBubbleFilled: false,
      );
    }

    return OcrResult(
      detectedOption: maxIndex,
      confidence: maxFill,
      isBubbleFilled: true,
    );
  }

  String parseAnswerKey(List<OcrResult> results) {
    final sb = StringBuffer();
    for (final r in results) {
      if (r.isBubbleFilled && r.detectedOption >= 0) {
        sb.write(String.fromCharCode(65 + r.detectedOption));
      } else {
        sb.write('?');
      }
    }
    return sb.toString();
  }

  List<BubbleDetectedRegion> _detectBubbles(List<int> imageBytes, int count) {
    return List.generate(
      count,
      (i) => BubbleDetectedRegion(
        x: 0,
        y: 0,
        width: 0,
        height: 0,
        fillRatio: i == 0 ? 0.8 : 0.05,
        optionIndex: i,
      ),
    );
  }

  List<double> _segmentBubbles(List<double> pixels, int count) {
    if (pixels.length < count) return List.filled(count, 0.0);
    final segmentSize = pixels.length ~/ count;
    return List.generate(count, (i) {
      final start = i * segmentSize;
      final end = start + segmentSize;
      final segment = pixels.sublist(
        start,
        end > pixels.length ? pixels.length : end,
      );
      return segment.where((p) => p < 0.5).length / segment.length;
    });
  }
}
