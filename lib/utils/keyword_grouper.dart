class KeywordGrouper {
  static const Set<String> _stopWords = {
    'this', 'that', 'with', 'from', 'have', 'just',
    'were', 'they', 'them', 'their', 'there', 'been',
    'your', 'more', 'some', 'will', 'what', 'when',
    'very', 'also', 'much', 'like', 'good', 'really',
  };

  static List<MapEntry<String, int>> group(List<String> comments) {
    final Map<String, int> freq = {};
    for (final comment in comments) {
      for (final raw in comment.toLowerCase().split(RegExp(r'\W+'))) {
        final token = raw.trim();
        if (token.length >= 4 && !_stopWords.contains(token)) {
          freq[token] = (freq[token] ?? 0) + 1;
        }
      }
    }
    final entries = freq.entries.toList()
      ..sort((a, b) {
        final cmp = b.value.compareTo(a.value);
        return cmp != 0 ? cmp : a.key.compareTo(b.key);
      });
    return entries.take(5).toList();
  }
}
