import 'dart:io';
import 'package:image/image.dart' as img;

class ImagePreprocessor {
  /// Takes the original image, converts it to grayscale, boosts contrast,
  /// and saves a temporary file to feed into OCR.
  static Future<File> enhanceForOcr(String imagePath) async {
    // Read bytes
    final bytes = await File(imagePath).readAsBytes();
    final original = img.decodeImage(bytes);
    if (original == null) return File(imagePath);

    // 1. Convert to grayscale
    final gray = img.grayscale(original);

    // 2. Adjust contrast (value 150 = strong, tweak as needed)
    final contrasted = img.adjustColor(gray, contrast: 150);

    // 3. Save as temporary PNG
    final outPath = '${imagePath}_enhanced.png';
    final outBytes = img.encodePng(contrasted);
    final outFile = File(outPath)..writeAsBytesSync(outBytes);

    return outFile;
  }
}
