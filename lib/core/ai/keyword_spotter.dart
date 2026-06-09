class KeywordMatchResult {
  final String spokenText;
  final List<String> matchedKeywords;
  final List<String> missedKeywords;
  final double matchRatio;
  final bool isCorrect;

  const KeywordMatchResult({
    required this.spokenText,
    required this.matchedKeywords,
    required this.missedKeywords,
    required this.matchRatio,
    required this.isCorrect,
  });
}

class KeywordSpotter {
  final double defaultThreshold;

  const KeywordSpotter({this.defaultThreshold = 0.6});

  KeywordMatchResult match({
    required String spokenText,
    required List<String> expectedKeywords,
    double? threshold,
  }) {
    final thresh = threshold ?? defaultThreshold;
    final lowerSpoken = spokenText.toLowerCase();
    final spokenWords = lowerSpoken.split(RegExp(r'\s+'));

    final matched = <String>[];
    final missed = <String>[];

    for (final keyword in expectedKeywords) {
      final lowerKeyword = keyword.toLowerCase();
      if (lowerSpoken.contains(lowerKeyword) ||
          spokenWords.any((w) => _similar(w, lowerKeyword) >= 0.8)) {
        matched.add(keyword);
      } else {
        missed.add(keyword);
      }
    }

    final total = expectedKeywords.length;
    final matchRatio = total > 0 ? matched.length / total : 0.0;

    return KeywordMatchResult(
      spokenText: spokenText,
      matchedKeywords: matched,
      missedKeywords: missed,
      matchRatio: matchRatio,
      isCorrect: matchRatio >= thresh,
    );
  }

  List<String> extractKeyPhrases(String spokenText) {
    final stopWords = {
      'the',
      'a',
      'an',
      'is',
      'are',
      'was',
      'were',
      'it',
      'this',
      'that',
      'in',
      'on',
      'at',
      'to',
      'for',
      'of',
      'and',
      'or',
      'म्हणजे',
      'आहे',
      'हा',
      'ही',
      'हे',
      'ते',
      'एक',
      'आणि',
    };
    return spokenText
        .split(RegExp(r'\s+|[,.\!?;:]'))
        .map((w) => w.trim().toLowerCase())
        .where((w) => w.length > 1 && !stopWords.contains(w))
        .toSet()
        .toList();
  }

  double _similar(String a, String b) {
    if (a == b) return 1.0;
    if (a.length < 2 || b.length < 2) return 0.0;

    final pairsA = _wordPairs(a);
    final pairsB = _wordPairs(b);
    if (pairsA.isEmpty || pairsB.isEmpty) return 0.0;

    var intersection = 0;
    for (final pair in pairsA) {
      if (pairsB.contains(pair)) intersection++;
    }

    final union = pairsA.length + pairsB.length - intersection;
    return union > 0
        ? 2.0 * intersection / (pairsA.length + pairsB.length)
        : 0.0;
  }

  Set<String> _wordPairs(String s) {
    final pairs = <String>{};
    for (var i = 0; i < s.length - 1; i++) {
      pairs.add(s.substring(i, i + 2));
    }
    return pairs;
  }
}
