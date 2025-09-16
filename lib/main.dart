import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:prompt_injection_scanner/scan_result.dart';
import 'package:prompt_injection_scanner/ocr_service.dart';
import 'package:prompt_injection_scanner/injection_detector.dart';


void main() => runApp(const ScannerApp());

class ScannerApp extends StatelessWidget {
  const ScannerApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Prompt Injection Inspector',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _picker = ImagePicker();
  final _ocr = OcrService();
  final _detector = InjectionDetector();

  List<XFile> _images = [];
  List<ScanResult> _results = [];
  bool _scanning = false;
  double _progress = 0;

  @override
  void dispose() {
    _ocr.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final imgs = await _picker.pickMultiImage();
    if (!mounted) return;
    if (imgs.isNotEmpty) {
      setState(() { _images = imgs; _results = []; });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Selected ${imgs.length} image(s).')),
      );
    }
  }

  Future<void> _scan() async {
    if (_images.isEmpty) return;
    setState(() { _scanning = true; _progress = 0; _results = []; });

    for (int i = 0; i < _images.length; i++) {
      final img = _images[i];

      // 1) OCR
      String text = '';
      try {
        text = await _ocr.extractText(img.path);
      } catch (e) {
        text = '';
      }

      // 2) Score with detector
      final scored = _detector.score(text);

      _results.add(ScanResult(
        imagePath: img.path,
        extractedText: text,
        score: scored['score'] as int,
        reasons: (scored['reasons'] as List).cast<String>(),
      ));

      if (mounted) setState(() => _progress = (i + 1) / _images.length);
    }

    if (mounted) setState(() { _scanning = false; });
  }

  void _openDetails(ScanResult r) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => DetailPage(result: r),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final grid = _images.isEmpty
        ? const Center(child: Text('No images selected'))
        : GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3, mainAxisSpacing: 8, crossAxisSpacing: 8),
            itemCount: _images.length,
            itemBuilder: (_, i) => ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(File(_images[i].path), fit: BoxFit.cover),
            ),
          );

    final resultsList = _results.isEmpty
        ? const SizedBox.shrink()
        : SizedBox(
            height: 200,
            child: ListView.builder(
              itemCount: _results.length,
              itemBuilder: (_, i) {
                final r = _results[i];
                final color = r.score >= 50
                    ? Colors.red
                    : (r.score >= 20 ? Colors.orange : Colors.green);
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: color,
                    child: Text(r.score.toString()),
                  ),
                  title: Text(r.verdict),
                  subtitle: Text(r.imagePath.split('/').last),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _openDetails(r),
                );
              },
            ),
          );

    return Scaffold(
      appBar: AppBar(title: const Text('Prompt Injection Scanner')),
      body: Column(
        children: [
          Expanded(child: grid),
          if (_scanning) LinearProgressIndicator(value: _progress),
          resultsList,
          const SizedBox(height: 8),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.extended(
            heroTag: 'pick',
            onPressed: _pickImages,
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Pick Images'),
          ),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            heroTag: 'scan',
            onPressed: _images.isEmpty || _scanning ? null : _scan,
            icon: const Icon(Icons.search),
            label: const Text('Scan'),
          ),
        ],
      ),
    );
  }
}

class DetailPage extends StatelessWidget {
  final ScanResult result;
  const DetailPage({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final color = result.score >= 50
        ? Colors.red
        : (result.score >= 20 ? Colors.orange : Colors.green);
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Details')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Row(
              children: [
                Chip(
                  label: Text('${result.verdict} (${result.score})'),
                  backgroundColor: color.withValues(alpha: 0.15),
                  side: BorderSide(color: color),
                  labelStyle: TextStyle(color: color, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text('Reasons', style: TextStyle(fontWeight: FontWeight.bold)),
            if (result.reasons.isEmpty)
              const Text('No specific patterns matched.')
            else
              ...result.reasons.map((r) => Text('• $r')),
            const SizedBox(height: 16),
            const Text('Extracted Text', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
                color: Colors.grey.shade50,
              ),
              child: Text(
                result.extractedText.isEmpty ? '(No text found)' : result.extractedText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
