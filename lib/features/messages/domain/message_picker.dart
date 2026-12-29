import 'dart:math';

/// How often a message has been shown, or is already planned to be.
class ShownState {
  const ShownState({
    required this.id,
    required this.count,
    required this.everShown,
  });

  final String id;
  final int count;
  final bool everShown;

  ShownState get shownOnceMore =>
      ShownState(id: id, count: count + 1, everShown: true);
}

/// Chooses which message to show next.
///
/// Messages with the lowest count have not been shown in the current cycle.
/// Once every count is equal, all of them qualify again, which is the reset.
class MessagePicker {
  MessagePicker([Random? random]) : _random = random ?? Random();

  final Random _random;

  /// Returns the id of the next message, or null if there are none.
  /// [previousId] is only repeated when it is the only message.
  String? pick(Iterable<ShownState> messages, {String? previousId}) {
    var candidates = messages.where((m) => m.id != previousId).toList();
    if (candidates.isEmpty) candidates = messages.toList();
    if (candidates.isEmpty) return null;

    final lowest = candidates.map((m) => m.count).reduce(min);
    candidates.removeWhere((m) => m.count != lowest);

    // A message that arrives just as a cycle ends has the same count as the
    // ones already shown. It goes first, so nothing repeats before it.
    final neverShown = candidates.where((m) => !m.everShown).toList();
    if (neverShown.isNotEmpty) candidates = neverShown;

    return candidates[_random.nextInt(candidates.length)].id;
  }
}
