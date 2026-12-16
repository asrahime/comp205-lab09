import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Part 1: turn a photo into the model's input - the same steps as the notebook
/// (bilinear resize, no crop, 0-255).
///
/// The notebook loaded images with image_dataset_from_directory(image_size=(224, 224)):
/// a plain resize (no crop), RGB, values 0-255. The Keras MobileNetV3 model rescales
/// the values itself (include_preprocessing=True), so we must NOT divide by 255 here.

const inputSize = 224;

/// Resizes [image] to [size] x [size] (bilinear, no crop) and returns the pixels as a
/// Float32List of length size * size * 3 in the order row by row, pixel by pixel, R G B
/// (the "HWC" layout the model expects). Alpha is ignored. Values stay in 0-255.
///
/// Hints: img.copyResize(image, width: size, height: size, interpolation: img.Interpolation.linear);
/// image.getPixel(x, y) gives a Pixel with .r, .g, .b (num). Loop y (rows) outside, x inside.
Float32List toInputTensor(img.Image image, {int size = inputSize}) {
  final resized = img.copyResize(
    image,
    width: size,
    height: size,
    interpolation: img.Interpolation.linear,
  );

  final tensor = Float32List(size * size * 3);

  int index = 0;

  for (int y = 0; y < size; y++) {
    for (int x = 0; x < size; x++) {
      final pixel = resized.getPixel(x, y);

      tensor[index++] = pixel.r.toDouble();
      tensor[index++] = pixel.g.toDouble();
      tensor[index++] = pixel.b.toDouble();
    }
  }

  return tensor;
}