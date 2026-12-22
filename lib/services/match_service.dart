import '../models/item.dart';

class SuggestedMatch {
  final Item item;
  final int score;
  final List<String> reasons;
  const SuggestedMatch(this.item, this.score, this.reasons);
}

class MatchService {
  static Set<String> _words(String value) => value.toLowerCase()
    .split(RegExp(r'[^a-z0-9]+')).where((word) => word.length > 2 &&
      !{'the','and','was','with','item','lost','found','near','from','this','have','has'}.contains(word)).toSet();

  static List<SuggestedMatch> suggest(Item source, Iterable<Item> candidates) {
    if (source.recovered) return [];
    final sourceWords = _words('${source.title} ${source.description}');
    final locationWords = _words(source.location);
    final result = <SuggestedMatch>[];
    for (final item in candidates) {
      if (item.id == source.id || item.recovered || item.type == source.type ||
          item.ownerId == source.ownerId || item.category != source.category) continue;
      final overlap = sourceWords.intersection(_words('${item.title} ${item.description}'));
      final sameLocation = locationWords.intersection(_words(item.location)).isNotEmpty;
      // A category alone is too broad; a shared word or location is required.
      if (overlap.isEmpty && !sameLocation) continue;
      final reasons = ['Same category', if (sameLocation) 'Similar location',
        if (overlap.isNotEmpty) 'Shared item details'];
      result.add(SuggestedMatch(item, 2 + (sameLocation ? 3 : 0) + overlap.length.clamp(0, 5).toInt(), reasons));
    }
    result.sort((a,b) {
      final byScore = b.score.compareTo(a.score);
      return byScore != 0 ? byScore : b.item.createdAt.compareTo(a.item.createdAt);
    });
    return result.take(5).toList();
  }
}
