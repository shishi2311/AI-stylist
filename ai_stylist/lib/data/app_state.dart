import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../services/stylist_engine.dart';
import 'models.dart';

const _uuid = Uuid();

class AppState extends ChangeNotifier {
  AppState._(this._prefs);

  static Future<AppState> load() async {
    final prefs = await SharedPreferences.getInstance();
    final state = AppState._(prefs);
    state._restore();
    return state;
  }

  final SharedPreferences _prefs;
  final engine = const StylistEngine();

  final List<ClosetItem> items = [];
  final List<SavedLook> looks = [];
  final Set<String> vibes = {};
  bool onboarded = false;
  String userName = 'You';

  // ---- Current "Style me" outfit ----
  ClosetItem? top;
  ClosetItem? bottom;
  ClosetItem? shoes;
  bool topLocked = false, bottomLocked = false, shoesLocked = false;
  int matchPercent = 0;
  int _shuffleSeed = 0;

  // ---------- persistence ----------

  void _restore() {
    onboarded = _prefs.getBool('onboarded') ?? false;
    userName = _prefs.getString('userName') ?? 'You';
    vibes.addAll(_prefs.getStringList('vibes') ?? const []);
    for (final raw in _prefs.getStringList('items') ?? const <String>[]) {
      items.add(ClosetItem.fromJson(jsonDecode(raw) as Map<String, dynamic>));
    }
    for (final raw in _prefs.getStringList('looks') ?? const <String>[]) {
      looks.add(SavedLook.fromJson(jsonDecode(raw) as Map<String, dynamic>));
    }
    _rebuildOutfit();
  }

  Future<void> _persist() async {
    await _prefs.setBool('onboarded', onboarded);
    await _prefs.setString('userName', userName);
    await _prefs.setStringList('vibes', vibes.toList());
    await _prefs.setStringList('items', [for (final i in items) jsonEncode(i.toJson())]);
    await _prefs.setStringList('looks', [for (final l in looks) jsonEncode(l.toJson())]);
  }

  // ---------- onboarding ----------

  void completeOnboarding(Set<String> likedVibes) {
    vibes..clear()..addAll(likedVibes);
    onboarded = true;
    _persist();
    _rebuildOutfit();
    notifyListeners();
  }

  // ---------- closet ----------

  List<ClosetItem> byCategory(ItemCategory c) =>
      items.where((i) => i.category == c).toList();

  int get neverWornCount => items.where((i) => i.neverWorn).length;

  ClosetItem addItem({
    required String name,
    required ItemCategory category,
    required List<String> tags,
    String? colorHex,
    String? imageB64,
  }) {
    final item = ClosetItem(
      id: _uuid.v4(),
      name: name,
      category: category,
      tags: tags,
      colorHex: colorHex,
      imageB64: imageB64,
    );
    items.add(item);
    _rebuildOutfit();
    _persist();
    notifyListeners();
    return item;
  }

  void updateItem(ClosetItem item) {
    _persist();
    notifyListeners();
  }

  void deleteItem(ClosetItem item) {
    items.remove(item);
    looks.removeWhere((l) => l.itemIds.contains(item.id));
    if (top == item || bottom == item || shoes == item) _rebuildOutfit(force: true);
    _persist();
    notifyListeners();
  }

  ClosetItem? itemById(String id) {
    for (final i in items) {
      if (i.id == id) return i;
    }
    return null;
  }

  // ---------- style me ----------

  bool get canStyle =>
      byCategory(ItemCategory.top).isNotEmpty &&
      byCategory(ItemCategory.bottom).isNotEmpty &&
      byCategory(ItemCategory.shoes).isNotEmpty;

  void _rebuildOutfit({bool force = false}) {
    if (!canStyle) {
      top = bottom = shoes = null;
      matchPercent = 0;
      return;
    }
    if (!force && top != null && items.contains(top)) return;
    final fit = engine.buildOutfit(items, vibes, seed: _shuffleSeed);
    if (fit == null) return;
    top = fit.top; bottom = fit.bottom; shoes = fit.shoes;
    matchPercent = fit.score;
  }

  void shuffle() {
    if (!canStyle) return;
    _shuffleSeed++;
    final fit = engine.buildOutfit(
      items,
      vibes,
      lockedTop: topLocked ? top : null,
      lockedBottom: bottomLocked ? bottom : null,
      lockedShoes: shoesLocked ? shoes : null,
      seed: _shuffleSeed,
    );
    if (fit == null) return;
    top = fit.top; bottom = fit.bottom; shoes = fit.shoes;
    matchPercent = fit.score;
    notifyListeners();
  }

  void toggleLock(ItemCategory c) {
    switch (c) {
      case ItemCategory.top: topLocked = !topLocked;
      case ItemCategory.bottom: bottomLocked = !bottomLocked;
      case ItemCategory.shoes: shoesLocked = !shoesLocked;
    }
    notifyListeners();
  }

  ClosetItem? slotItem(ItemCategory c) => switch (c) {
        ItemCategory.top => top,
        ItemCategory.bottom => bottom,
        ItemCategory.shoes => shoes,
      };

  bool slotLocked(ItemCategory c) => switch (c) {
        ItemCategory.top => topLocked,
        ItemCategory.bottom => bottomLocked,
        ItemCategory.shoes => shoesLocked,
      };

  void swapSlot(ItemCategory c, ClosetItem item) {
    switch (c) {
      case ItemCategory.top: top = item;
      case ItemCategory.bottom: bottom = item;
      case ItemCategory.shoes: shoes = item;
    }
    if (top != null && bottom != null && shoes != null) {
      matchPercent = engine.scoreOutfit(top!, bottom!, shoes!, vibes);
    }
    notifyListeners();
  }

  /// Puts [item] into its slot and rebuilds the rest of the outfit around it.
  void buildAround(ClosetItem item) {
    final fit = engine.buildOutfit(
      items,
      vibes,
      lockedTop: item.category == ItemCategory.top ? item : null,
      lockedBottom: item.category == ItemCategory.bottom ? item : null,
      lockedShoes: item.category == ItemCategory.shoes ? item : null,
      seed: ++_shuffleSeed,
    );
    if (fit == null) {
      swapSlot(item.category, item);
      return;
    }
    top = fit.top; bottom = fit.bottom; shoes = fit.shoes;
    matchPercent = fit.score;
    notifyListeners();
  }

  /// Ranked alternatives for one slot, best match first.
  List<({ClosetItem item, int score})> swapCandidates(ItemCategory c) {
    final current = slotItem(c);
    final kept = [
      for (final cat in ItemCategory.values)
        if (cat != c && slotItem(cat) != null) slotItem(cat)!,
    ];
    final ranked = [
      for (final i in byCategory(c))
        if (i != current) (item: i, score: engine.scoreSwap(i, kept, vibes)),
    ]..sort((a, b) => b.score.compareTo(a.score));
    return ranked;
  }

  // ---------- looks ----------

  SavedLook? saveCurrentLook(String name) {
    if (top == null || bottom == null || shoes == null) return null;
    final look = SavedLook(
      id: _uuid.v4(),
      name: name,
      topId: top!.id,
      bottomId: bottom!.id,
      shoesId: shoes!.id,
    );
    looks.insert(0, look);
    _persist();
    notifyListeners();
    return look;
  }

  void deleteLook(SavedLook look) {
    looks.remove(look);
    _persist();
    notifyListeners();
  }

  /// Marks a look (and its pieces) as worn today.
  void wearLook(SavedLook look) {
    look.wornCount++;
    for (final id in look.itemIds) {
      final item = itemById(id);
      if (item != null) {
        item.wornCount++;
        item.lastWorn = DateTime.now();
      }
    }
    _persist();
    notifyListeners();
  }

  List<SavedLook> looksFeaturing(ClosetItem item) =>
      looks.where((l) => l.itemIds.contains(item.id)).toList();

  // ---------- feed ----------

  /// Daily suggestions: distinct outfits with explanations.
  List<({ClosetItem top, ClosetItem bottom, ClosetItem shoes, int score, String title, String why})>
      feedSuggestions({int count = 3}) {
    if (!canStyle) return const [];
    final out = <({ClosetItem top, ClosetItem bottom, ClosetItem shoes, int score, String title, String why})>[];
    final seen = <String>{};
    final day = DateTime.now().difference(DateTime(2026)).inDays;
    for (var seed = 0; seed < count * 4 && out.length < count; seed++) {
      final fit = engine.buildOutfit(items, vibes, seed: day * 31 + seed);
      if (fit == null) break;
      final key = '${fit.top.id}/${fit.bottom.id}/${fit.shoes.id}';
      if (!seen.add(key)) continue;
      out.add((
        top: fit.top,
        bottom: fit.bottom,
        shoes: fit.shoes,
        score: fit.score,
        title: _feedTitle(out.length, fit.score),
        why: engine.explain(fit.top, fit.bottom, fit.shoes, vibes),
      ));
    }
    return out;
  }

  String _feedTitle(int i, int score) => switch (i) {
        0 => score >= 85 ? 'Today’s strongest match' : 'Monochrome + one pop',
        1 => 'Off-duty layers',
        _ => 'Something new to try',
      };

  /// Loads the current outfit into Style me from a feed pick or saved look.
  void tryOn(ClosetItem newTop, ClosetItem newBottom, ClosetItem newShoes) {
    top = newTop; bottom = newBottom; shoes = newShoes;
    matchPercent = engine.scoreOutfit(newTop, newBottom, newShoes, vibes);
    notifyListeners();
  }
}
