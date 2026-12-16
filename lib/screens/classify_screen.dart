import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

import '../ml/classifier.dart';
import '../ml/labels.dart';

/// Take or pick a photo, classify it on the phone. Given - it uses your code from Parts 1 and 2.
class ClassifyScreen extends StatefulWidget {
  const ClassifyScreen({super.key});

  @override
  State<ClassifyScreen> createState() => _ClassifyScreenState();
}

class _ClassifyScreenState extends State<ClassifyScreen> {
  FlowerClassifier? _classifier;
  File? _photo;
  List<(String, double)> _top = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    FlowerClassifier.load().then((c) => setState(() => _classifier = c),
        onError: (Object e) => setState(() => _error = 'Could not load the model: $e'));
  }

  @override
  void dispose() {
    _classifier?.close();
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    final file = await ImagePicker().pickImage(source: source);
    if (file == null) return;
    final decoded = img.decodeImage(await file.readAsBytes());
    if (decoded == null) return;
    final photo = img.bakeOrientation(decoded); // camera photos can be rotated by EXIF
    final probs = _classifier!.classify(photo);
    setState(() {
      _photo = File(file.path);
      _top = topK(probs, _classifier!.labels, 3);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = _classifier;
    return Scaffold(
      appBar: AppBar(title: const Text('Flower Camera')),
      body: _error != null
          ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!)))
          : c == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (_photo != null) Image.file(_photo!, height: 260, fit: BoxFit.contain),
                    if (_top.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(displayLabel(_top.first),
                          style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
                      Text('${c.lastMillis} ms on this device', textAlign: TextAlign.center),
                      for (final (label, p) in _top)
                        ListTile(
                          title: Text(label),
                          subtitle: LinearProgressIndicator(value: p),
                          trailing: Text('${(p * 100).toStringAsFixed(0)} %'),
                        ),
                    ],
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        FilledButton.icon(
                          onPressed: () => _pick(ImageSource.camera),
                          icon: const Icon(Icons.photo_camera),
                          label: const Text('Camera'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _pick(ImageSource.gallery),
                          icon: const Icon(Icons.photo),
                          label: const Text('Gallery'),
                        ),
                      ],
                    ),
                  ],
                ),
    );
  }
}
