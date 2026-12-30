import 'package:freezed_annotation/freezed_annotation.dart';

import 'message_theme.dart';

part 'message.freezed.dart';
part 'message.g.dart';

/// A message as delivered by the API and the bundled starter file.
@freezed
abstract class Message with _$Message {
  const factory Message({
    required String id,
    required String title,
    required String body,
    required DateTime updatedAt,

    /// Null if the message has none, or one this version doesn't know yet.
    @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
    MessageTheme? theme,
  }) = _Message;

  factory Message.fromJson(Map<String, dynamic> json) =>
      _$MessageFromJson(json);
}

/// Parses a JSON list of messages. Throws if any entry is malformed, so a bad
/// response is rejected as a whole.
List<Message> parseMessages(Object? json) {
  if (json is! List) {
    throw const FormatException('Expected a list of messages');
  }
  return [
    for (final entry in json)
      if (entry is Map<String, dynamic>)
        Message.fromJson(entry)
      else
        throw const FormatException('Expected a message object'),
  ];
}
