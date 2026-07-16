import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ai_stylist/data/app_state.dart';
import 'package:ai_stylist/data/models.dart';
import 'package:ai_stylist/main.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('App boots to the onboarding taste swipe on first launch', (tester) async {
    final state = await AppState.load();
    await tester.pumpWidget(AiStylistApp(state: state));

    expect(find.textContaining('Do you vibe'), findsOneWidget);
    expect(find.text('skip'), findsOneWidget);
  });

  test('stylist engine builds an outfit once closet has all three categories', () async {
    final state = await AppState.load();
    state.addItem(name: 'navy tee', category: ItemCategory.top, tags: ['top', 'navy'], colorHex: '#1c2850');
    expect(state.canStyle, isFalse);
    state.addItem(name: 'beige cargo', category: ItemCategory.bottom, tags: ['bottom', 'beige'], colorHex: '#dccdaf');
    state.addItem(name: 'white sneaker', category: ItemCategory.shoes, tags: ['shoes', 'white'], colorHex: '#f5f5f5');

    expect(state.canStyle, isTrue);
    state.shuffle();
    expect(state.top, isNotNull);
    expect(state.matchPercent, inInclusiveRange(40, 99));
    expect(state.feedSuggestions(), isNotEmpty);
  });

  test('saved looks track wear counts on items', () async {
    final state = await AppState.load();
    state.addItem(name: 't', category: ItemCategory.top, tags: []);
    state.addItem(name: 'b', category: ItemCategory.bottom, tags: []);
    state.addItem(name: 's', category: ItemCategory.shoes, tags: []);
    state.shuffle();

    final look = state.saveCurrentLook('test fit')!;
    expect(look.worn, isFalse);
    state.wearLook(look);
    expect(look.wornCount, 1);
    expect(state.itemById(look.topId)!.wornCount, 1);
    expect(state.neverWornCount, 0);
  });
}
