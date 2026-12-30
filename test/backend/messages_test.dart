import 'dart:convert';
import 'dart:io';

import 'package:angel_messages/features/messages/data/message_repository.dart';
import 'package:angel_messages/features/messages/domain/message.dart';
import 'package:flutter_test/flutter_test.dart';

const _maxTitleLength = 60;
const _maxBodyLength = 300;

/// Checks the content of `backend/messages.json`. Throws if the app could not
/// read it, and otherwise returns a description of each problem.
List<String> _findProblems(String source, {required Set<String> starterIds}) {
  final seen = <String>{};
  return [
    for (final (index, message) in parseMessages(jsonDecode(source)).indexed)
      for (final problem in [
        if (message.id.trim().isEmpty) 'blank id',
        if (message.id != message.id.trim()) 'space around id',
        if (message.title.trim().isEmpty) 'blank title',
        if (message.body.trim().isEmpty) 'blank body',
        if (message.title.runes.length > _maxTitleLength) 'title too long',
        if (message.body.runes.length > _maxBodyLength) 'body too long',
        if (!seen.add(message.id)) 'duplicate id',
        if (message.id.startsWith('starter-') &&
            !starterIds.contains(message.id))
          'unknown starter id',
        if (message.theme == null) 'missing or unknown theme',
      ])
        'Message ${index + 1} (${message.id}): $problem',
  ];
}

void main() {
  final starterIds = {
    for (final message in parseMessages(
      jsonDecode(File(MessageRepository.seedAsset).readAsStringSync()),
    ))
      message.id,
  };

  List<String> check(String source) =>
      _findProblems(source, starterIds: starterIds);

  Map<String, Object?> entry([Map<String, Object?> changes = const {}]) => {
    'id': 'new-moon',
    'title': 'A title',
    'body': 'A body.',
    'updatedAt': '2026-12-30T00:00:00Z',
    'theme': 'sky',
    ...changes,
  };

  List<String> checkEntry(Map<String, Object?> changes) =>
      check(jsonEncode([entry(changes)]));

  test('backend/messages.json is valid', () {
    expect(check(File('backend/messages.json').readAsStringSync()), isEmpty);
  });

  test('accepts an empty list and valid messages', () {
    expect(check('[]'), isEmpty);
    expect(checkEntry({'title': 'a' * 60, 'body': 'b' * 300}), isEmpty);
  });

  test('rejects invalid JSON and anything but a list of objects', () {
    for (final source in ['', '[', '[{},]', '{}', '["text"]']) {
      expect(() => check(source), throwsA(anything), reason: source);
    }
  });

  test('rejects missing and blank fields', () {
    for (final field in ['id', 'title', 'body', 'updatedAt']) {
      final missing = jsonEncode([entry()..remove(field)]);
      expect(() => check(missing), throwsA(anything), reason: field);
    }
    for (final field in ['id', 'title', 'body']) {
      expect(checkEntry({field: ' '}), contains(endsWith('blank $field')));
    }
    expect(() => checkEntry({'updatedAt': ' '}), throwsFormatException);
  });

  test('rejects a missing or unknown theme', () {
    for (final theme in [null, 'moon']) {
      expect(checkEntry({'theme': theme}), [
        endsWith('missing or unknown theme'),
      ]);
    }
  });

  test('rejects duplicate IDs', () {
    expect(check(jsonEncode([entry(), entry()])), [endsWith('duplicate id')]);
    expect(checkEntry({'id': 'new-moon '}), [endsWith('space around id')]);
  });

  test('rejects text over the length limits', () {
    expect(checkEntry({'title': 'a' * 61}), [endsWith('title too long')]);
    expect(checkEntry({'body': 'b' * 301}), [endsWith('body too long')]);
  });

  test('accepts a starter ID only to correct a starter message', () {
    expect(checkEntry({'id': starterIds.first}), isEmpty);
    expect(checkEntry({'id': 'starter-99'}), [endsWith('unknown starter id')]);
  });
}
