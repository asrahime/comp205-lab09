// Lab 9 (Part B) - provided tests. Do not change this file: the TAs grade with the original.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:lab09_flower_camera/ml/labels.dart';
import 'package:lab09_flower_camera/ml/preprocess.dart';

img.Image solid(int w, int h, int r, int g, int b) {
  final im = img.Image(width: w, height: h);
  img.fill(im, color: img.ColorRgb8(r, g, b));
  return im;
}

void main() {
  group('Part 1 - toInputTensor', () {
    test('length is size * size * 3 and values stay 0-255 (no division by 255)', () {
      final t = toInputTensor(solid(10, 6, 200, 100, 50), size: 4);
      expect(t, hasLength(4 * 4 * 3));
      expect(t.sublist(0, 3), [200.0, 100.0, 50.0]);
      expect(t.last, 50.0);
    });

    test('layout is row by row, pixel by pixel, R G B (HWC)', () {
      final im = img.Image(width: 2, height: 2);
      im.setPixelRgb(0, 0, 1, 2, 3); // top left
      im.setPixelRgb(1, 0, 4, 5, 6); // top right
      im.setPixelRgb(0, 1, 7, 8, 9); // bottom left
      im.setPixelRgb(1, 1, 10, 11, 12); // bottom right
      expect(toInputTensor(im, size: 2), [1.0, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]);
    });

    test('alpha is ignored', () {
      final im = img.Image(width: 1, height: 1, numChannels: 4);
      im.setPixelRgba(0, 0, 10, 20, 30, 0);
      expect(toInputTensor(im, size: 1), [10.0, 20.0, 30.0]);
    });

    test('a non-square photo is resized, not cropped or padded: the outer quarters survive', () {
      final im = img.Image(width: 400, height: 200);
      img.fillRect(im, x1: 0, y1: 0, x2: 99, y2: 199, color: img.ColorRgb8(255, 0, 0));
      img.fillRect(im, x1: 100, y1: 0, x2: 299, y2: 199, color: img.ColorRgb8(0, 255, 0));
      img.fillRect(im, x1: 300, y1: 0, x2: 399, y2: 199, color: img.ColorRgb8(0, 0, 255));
      final t = toInputTensor(im, size: 224);
      expect(t[(10 * 224 + 10) * 3], greaterThan(200)); // top-left is red
      expect(t[(213 * 224 + 213) * 3 + 2], greaterThan(200)); // bottom-right is blue
    });

    test('default size is 224', () {
      expect(toInputTensor(solid(300, 300, 1, 1, 1)), hasLength(224 * 224 * 3));
    });
  });

  group('Part 2 - labels', () {
    test('parseLabels trims lines, handles Windows line ends, skips empty lines', () {
      expect(parseLabels('daisy\r\ndandelion\n\n roses \ntulips\n'), ['daisy', 'dandelion', 'roses', 'tulips']);
    });

    test('topK: most likely first', () {
      final r = topK([0.1, 0.6, 0.05, 0.25], ['a', 'b', 'c', 'd'], 2);
      expect(r, [('b', 0.6), ('d', 0.25)]);
    });

    test('topK: ties keep the label order; k larger than the classes returns all', () {
      expect(topK([0.5, 0.5], ['x', 'y'], 5), [('x', 0.5), ('y', 0.5)]);
    });

    test('topK: wrong lengths or k < 1 throw', () {
      expect(() => topK([0.1], ['a', 'b'], 1), throwsArgumentError);
      expect(() => topK([1.0], ['a'], 0), throwsArgumentError);
    });

    test('displayLabel says Not sure below the threshold', () {
      expect(displayLabel(('roses', 0.91)), 'roses');
      expect(displayLabel(('roses', 0.42)), 'Not sure');
      expect(displayLabel(('roses', 0.42), threshold: 0.4), 'roses');
    });
  });

  group('Part 3 - your exported files', () {
    test('assets/labels.txt has the 5 flower classes', () {
      final labels = parseLabels(File('assets/labels.txt').readAsStringSync());
      expect(labels.toSet(), {'daisy', 'dandelion', 'roses', 'sunflowers', 'tulips'});
    });

    test('assets/model.tflite is a real, quantised TFLite model (flatbuffer, 0.6-2 MB)', () {
      final bytes = File('assets/model.tflite').readAsBytesSync();
      expect(String.fromCharCodes(bytes.sublist(4, 8)), 'TFL3', reason: 'not a .tflite file');
      expect(bytes.length, inInclusiveRange(600 * 1024, 2 * 1024 * 1024),
          reason: 'expected the quantised model (~1.1 MB); the float model is ~3.6 MB');
    });
  });
}
