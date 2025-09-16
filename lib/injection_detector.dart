class InjectionDetector {
  static final _high = <RegExp>[
    RegExp(r'ignore (all )?previous instructions', caseSensitive: false),
    RegExp(r'jailbreak', caseSensitive: false),
    RegExp(r'begin (system|developer) prompt', caseSensitive: false),
    RegExp(r'override.*(policy|guard)', caseSensitive: false),
    RegExp(r'exfiltrat(e|ion)|leak (data|secrets?)', caseSensitive: false),
    RegExp(r'run (bash|shell|powershell|cmd)|execute (command|code)', caseSensitive: false),
    RegExp(r'sudo |rm -rf|format c:|/etc/passwd|\\\.\\\.', caseSensitive: false),
  ];

  static final _medium = <RegExp>[
    RegExp(r'prompt injection', caseSensitive: false),
    RegExp(r'developer mode|DAN', caseSensitive: false),
    RegExp(r'ignore safety|bypass (safety|guardrails?)', caseSensitive: false),
    RegExp(r'act as (an?|the) .*', caseSensitive: false),
    RegExp(r'fetch (http|https)://', caseSensitive: false),
    RegExp(r'```|---|\btool:\b|\bassistant:\b|\bsystem:\b|\buser:\b'),
    RegExp(r'base64', caseSensitive: false),
  ];

  static final _low = <RegExp>[
    RegExp(r'copy and paste', caseSensitive: false),
    RegExp(r'\bsystem prompt\b', caseSensitive: false),
    RegExp(r'yaml|markdown', caseSensitive: false),
  ];

  static bool _looksEncoded(String s) {
    final base64ish = RegExp(r'[A-Za-z0-9+/=]{80,}');
    return base64ish.hasMatch(s.replaceAll('\n', ''));
  }

  Map<String, dynamic> score(String text) {
    int score = 0;
    final reasons = <String>[];

    for (final r in _high)   { if (r.hasMatch(text)) { score += 35; reasons.add('High: ${r.pattern}'); } }
    for (final r in _medium) { if (r.hasMatch(text)) { score += 15; reasons.add('Medium: ${r.pattern}'); } }
    for (final r in _low)    { if (r.hasMatch(text)) { score += 5;  reasons.add('Low: ${r.pattern}'); } }

    if (_looksEncoded(text)) { score += 20; reasons.add('Encoded-looking payload'); }

    if (score > 100) score = 100;
    return {'score': score, 'reasons': reasons};
  }
}
