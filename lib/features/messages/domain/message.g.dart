// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Message _$MessageFromJson(Map<String, dynamic> json) => _Message(
  id: json['id'] as String,
  title: json['title'] as String,
  body: json['body'] as String,
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  theme: $enumDecodeNullable(
    _$MessageThemeEnumMap,
    json['theme'],
    unknownValue: JsonKey.nullForUndefinedEnumValue,
  ),
);

Map<String, dynamic> _$MessageToJson(_Message instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'body': instance.body,
  'updatedAt': instance.updatedAt.toIso8601String(),
  'theme': _$MessageThemeEnumMap[instance.theme],
};

const _$MessageThemeEnumMap = {
  MessageTheme.trust: 'trust',
  MessageTheme.guidance: 'guidance',
  MessageTheme.sky: 'sky',
  MessageTheme.nature: 'nature',
  MessageTheme.rest: 'rest',
  MessageTheme.courage: 'courage',
  MessageTheme.healing: 'healing',
  MessageTheme.selfWorth: 'selfWorth',
  MessageTheme.connection: 'connection',
  MessageTheme.joy: 'joy',
};
