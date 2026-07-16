import 'dart:math' as math;

import '../data/models.dart';

/// Heuristic outfit "AI": scores top/bottom/shoes combinations using color
/// harmony, taste-profile overlap, and re-wear nudges.
class StylistEngine {
  const StylistEngine();

  /// 0–100 match score for a full outfit against the user's taste vibes.
  int scoreOutfit(ClosetItem top, ClosetItem bottom, ClosetItem shoes, Set<String> vibes) {
    var score = 55.0;
    score += _pairHarmony(top, bottom) * 18;
    score += _pairHarmony(bottom, shoes) * 10;
    score += _pairHarmony(top, shoes) * 7;

    // Taste overlap: tags that match the user's vibes.
    final tags = {...top.tags, ...bottom.tags, ...shoes.tags};
    score += tags.intersection(vibes).length * 4;

    // Small freshness nudge for pieces that haven't been out lately.
    for (final item in [top, bottom, shoes]) {
      final days = item.daysSinceWorn;
      if (item.neverWorn || (days != null && days > 21)) score += 2;
    }
    return score.clamp(40, 99).round();
  }

  /// How well an [alternative] slots into the current outfit, 0–100.
  int scoreSwap(ClosetItem alternative, List<ClosetItem> keptPieces, Set<String> vibes) {
    var score = 58.0;
    for (final kept in keptPieces) {
      score += _pairHarmony(alternative, kept) * 14;
    }
    score += alternative.tags.toSet().intersection(vibes).length * 5;
    if (alternative.neverWorn) score += 3;
    return score.clamp(40, 99).round();
  }

  /// Best outfit from the closet; [locked] pins slots, [seed] varies shuffles.
  ({ClosetItem top, ClosetItem bottom, ClosetItem shoes, int score})? buildOutfit(
    List<ClosetItem> closet,
    Set<String> vibes, {
    ClosetItem? lockedTop,
    ClosetItem? lockedBottom,
    ClosetItem? lockedShoes,
    int seed = 0,
  }) {
    final tops = closet.where((i) => i.category == ItemCategory.top).toList();
    final bottoms = closet.where((i) => i.category == ItemCategory.bottom).toList();
    final shoes = closet.where((i) => i.category == ItemCategory.shoes).toList();
    if (tops.isEmpty || bottoms.isEmpty || shoes.isEmpty) return null;

    final rng = math.Random(seed);
    final candidates = <({ClosetItem top, ClosetItem bottom, ClosetItem shoes, int score})>[];
    for (final t in lockedTop != null ? [lockedTop] : tops) {
      for (final b in lockedBottom != null ? [lockedBottom] : bottoms) {
        for (final s in lockedShoes != null ? [lockedShoes] : shoes) {
          candidates.add((top: t, bottom: b, shoes: s, score: scoreOutfit(t, b, s, vibes)));
        }
      }
    }
    candidates.sort((a, b) => b.score.compareTo(a.score));
    // Pick among the strongest few so shuffle feels alive, not repetitive.
    final pool = candidates.take(math.max(1, math.min(5, candidates.length))).toList();
    return pool[rng.nextInt(pool.length)];
  }

  /// Why-this-works copy for the feed.
  String explain(ClosetItem top, ClosetItem bottom, ClosetItem shoes, Set<String> vibes) {
    final harmony = _pairHarmony(top, bottom);
    final tags = {...top.tags, ...bottom.tags, ...shoes.tags};
    final vibe = tags.intersection(vibes).firstOrNull;
    final stale = [top, bottom, shoes]
        .where((i) => i.neverWorn || (i.daysSinceWorn ?? 0) > 21)
        .firstOrNull;
    if (stale != null) {
      return stale.neverWorn
          ? 'why: your ${stale.name} is still waiting for its first outing'
          : 'why: your ${stale.name} hasn’t been out in ${stale.daysSinceWorn} days';
    }
    if (harmony > .7) {
      return 'why: ${_colorWord(top)} + ${_colorWord(bottom)} is a pairing that works';
    }
    if (vibe != null) return 'why: $vibe is in your taste profile — this leans into it';
    return 'why: balanced silhouette — relaxed up top, clean below';
  }

  double _pairHarmony(ClosetItem a, ClosetItem b) {
    final ca = _rgb(a.colorHex), cb = _rgb(b.colorHex);
    if (ca == null || cb == null) return .5;
    final (r1, g1, b1) = ca;
    final (r2, g2, b2) = cb;
    final dist = math.sqrt(math.pow(r1 - r2, 2) + math.pow(g1 - g2, 2) + math.pow(b1 - b2, 2));
    // Sweet spots: tonal (close) or strong contrast (far). Muddy middle scores low.
    if (dist < 90) return .9;
    if (dist > 260) return .8;
    return .45;
  }

  String _colorWord(ClosetItem i) {
    for (final t in i.tags) {
      if (_colorWords.contains(t)) return t;
    }
    return i.name.split(' ').first;
  }

  (int, int, int)? _rgb(String? hex) {
    if (hex == null || hex.length != 7) return null;
    return (
      int.parse(hex.substring(1, 3), radix: 16),
      int.parse(hex.substring(3, 5), radix: 16),
      int.parse(hex.substring(5, 7), radix: 16),
    );
  }

  static const _colorWords = {
    'black', 'white', 'grey', 'navy', 'blue', 'denim', 'red', 'burgundy', 'pink', 'rose',
    'orange', 'rust', 'yellow', 'mustard', 'green', 'olive', 'sage', 'brown', 'tan',
    'beige', 'cream', 'purple', 'lavender',
  };
}

extension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
