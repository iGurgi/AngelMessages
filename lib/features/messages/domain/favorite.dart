import 'package:flutter/foundation.dart';

import 'message.dart';

/// A message the user saved.
@immutable
class Favorite {
  const Favorite({required this.message, required this.savedAt});

  final Message message;
  final DateTime savedAt;

  /// Sorts by time. The ID decides between equal times, so the order is stable.
  static int newestFirst(Favorite a, Favorite b) {
    final byTime = b.savedAt.compareTo(a.savedAt);
    return byTime != 0 ? byTime : a.message.id.compareTo(b.message.id);
  }
}
