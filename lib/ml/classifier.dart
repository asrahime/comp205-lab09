import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import 'labels.dart';
import 'preprocess.dart';

/// Runs the LiteRT (TensorFlow Lite) model on the phone. Given.
class FlowerClassifier {
  FlowerClassifier._(this._interpreter, this.labels);

  final Interpreter _interpreter;
  final List<String> labels;

  static Future<FlowerClassifier> load() async {
    final interpreter = await Interpreter.fromAsset('assets/model.tflite');
    final labels = parseLabels(await rootBundle.loadString('assets/labels.txt'));
    return FlowerClassifier._(interpreter, labels);
  }

  /// Probabilities for one photo, in the order of [labels].
  List<double> classify(img.Image photo) {
    final input = toInputTensor(photo).reshape([1, inputSize, inputSize, 3]);
    final output = [List<double>.filled(labels.length, 0)];
    final watch = Stopwatch()..start();
    _interpreter.run(input, output);
    lastMillis = watch.elapsedMilliseconds;
    return output[0];
  }

  /// How long the last inference took (ms) - shown on the screen.
  int lastMillis = 0;

  void close() => _interpreter.close();
}
