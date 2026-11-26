import 'package:flutter_test/flutter_test.dart';
import 'package:covenant/features/discovery/presentation/discovery_screen.dart';

void main() {
  const rules = CovenantMatchRules();

  test('a match requires likes in both directions', () {
    expect(rules.isMutualMatch(
      currentUserId: 'a', otherUserId: 'b',
      currentUserLikes: {'b'}, otherUserLikes: {},
    ), isFalse);
    expect(rules.isMutualMatch(
      currentUserId: 'a', otherUserId: 'b',
      currentUserLikes: {'b'}, otherUserLikes: {'a'},
    ), isTrue);
  });

  test('a user cannot match with themselves', () {
    expect(rules.isMutualMatch(
      currentUserId: 'a', otherUserId: 'a',
      currentUserLikes: {'a'}, otherUserLikes: {'a'},
    ), isFalse);
  });

  test('faith overlap uses Jaccard similarity', () {
    expect(rules.faithCompatibility(
      currentValues: {'Prayer', 'Family'},
      otherValues: {'Prayer', 'Honesty'},
    ), closeTo(1 / 3, 0.0001));
    expect(rules.faithCompatibility(currentValues: {}, otherValues: {'Prayer'}), 0);
  });
}
