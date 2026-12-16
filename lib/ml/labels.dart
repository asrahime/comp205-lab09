// Part 2: from the model's output (one probability per class) to something to show.

/// One line per class in labels.txt. Trims every line (also Windows '\r') and skips empty lines.
List<String> parseLabels(String text) {
  return text
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList();
}

/// The [k] most likely classes, most likely first, as (label, probability) records.
/// Equal probabilities keep the order of [labels]. k larger than the number of classes
/// returns all of them. Throws an ArgumentError if probs and labels differ in length or k < 1.
/// Hint: sort a list of indices 0..n-1 by probability (descending), then take(k).
List<(String, double)> topK(List<double> probs, List<String> labels, int k) {
  if (probs.length != labels.length || k < 1) {
    throw ArgumentError('Invalid lengths or k value');
  }

  final indices = List.generate(probs.length, (i) => i);

  indices.sort((a, b) {
    final comparison = probs[b].compareTo(probs[a]);

    if (comparison == 0) {
      return a.compareTo(b);
    }

    return comparison;
  });

  return indices
      .take(k)
      .map((i) => (labels[i], probs[i]))
      .toList();
}

/// What the screen shows for the best guess: the label, or 'Not sure' if its probability is
/// below [threshold] (a model always answers - even for a photo of a cat).
String displayLabel((String, double) best, {double threshold = 0.5}) {
  if (best.$2 < threshold) {
    return 'Not sure';
  }

  return best.$1;
}