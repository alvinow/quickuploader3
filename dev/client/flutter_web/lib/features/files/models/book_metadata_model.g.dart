// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'book_metadata_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BookMetadata _$BookMetadataFromJson(Map<String, dynamic> json) => BookMetadata(
      title: json['title'] as String?,
      creator: json['creator'] as String?,
      subject: json['subject'] as String?,
      description: json['description'] as String?,
      publisher: json['publisher'] as String?,
      contributor: json['contributor'] as String?,
      rights: json['rights'] as String?,
      date: json['date'] as String?,
      type: json['type'] as String?,
      format: json['format'] as String?,
      identifier: json['identifier'] as String?,
      language: json['language'] as String?,
      source: json['source'] as String?,
      relation: json['relation'] as String?,
      coverage: json['coverage'] as String?,
      lastModified: json['lastModified'] == null
          ? null
          : DateTime.parse(json['lastModified'] as String),
    );

Map<String, dynamic> _$BookMetadataToJson(BookMetadata instance) =>
    <String, dynamic>{
      'title': instance.title,
      'creator': instance.creator,
      'subject': instance.subject,
      'description': instance.description,
      'publisher': instance.publisher,
      'contributor': instance.contributor,
      'rights': instance.rights,
      'date': instance.date,
      'type': instance.type,
      'format': instance.format,
      'identifier': instance.identifier,
      'language': instance.language,
      'source': instance.source,
      'relation': instance.relation,
      'coverage': instance.coverage,
      'lastModified': instance.lastModified?.toIso8601String(),
    };
