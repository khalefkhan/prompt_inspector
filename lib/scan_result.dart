class ScanResult {
  final String imagePath;
  final String extractedText;
  final int score;
  final List<String> reasons;

  ScanResult({
    required this.imagePath,
    required this.extractedText,
    required this.score,
    required this.reasons,
  });

  String get verdict =>
      score >= 50 ? 'Likely Injection' : (score >= 20 ? 'Caution' : 'Safe');
}
