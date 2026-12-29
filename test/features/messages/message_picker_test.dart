import 'dart:math';

import 'package:angel_messages/features/messages/domain/message_picker.dart';
import 'package:flutter_test/flutter_test.dart';

ShownState state(String id, int count, {bool? everShown}) =>
    ShownState(id: id, count: count, everShown: everShown ?? count > 0);

void main() {
  test('returns null when there are no messages', () {
    expect(MessagePicker().pick([]), isNull);
  });

  test('repeats the only message there is', () {
    expect(MessagePicker().pick([state('a', 3)], previousId: 'a'), 'a');
  });

  test('shows every message once per cycle and never twice in a row', () {
    for (var seed = 0; seed < 50; seed++) {
      final picker = MessagePicker(Random(seed));
      final states = {for (final id in 'abcde'.split('')) id: state(id, 0)};
      final shown = <String>[];
      for (var i = 0; i < 20; i++) {
        final id = picker.pick(states.values, previousId: shown.lastOrNull)!;
        if (shown.isNotEmpty) expect(id, isNot(shown.last));
        states[id] = states[id]!.shownOnceMore;
        shown.add(id);
      }
      for (var cycle = 0; cycle < 4; cycle++) {
        expect(shown.skip(cycle * 5).take(5).toSet(), hasLength(5));
      }
    }
  });

  test('a new message goes before repeats when a cycle has just ended', () {
    for (var seed = 0; seed < 20; seed++) {
      final id = MessagePicker(
        Random(seed),
      ).pick([state('a', 1), state('b', 1), state('new', 1, everShown: false)]);
      expect(id, 'new');
    }
  });
}
