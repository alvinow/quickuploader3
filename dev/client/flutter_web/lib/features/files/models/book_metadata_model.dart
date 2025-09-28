import 'package:json_annotation/json_annotation.dart';

part 'book_metadata_model.g.dart';

@JsonSerializable()
class BookMetadata {
  final String? title;
  final String? creator;
  final String? subject;
  final String? description;
  final String? publisher;
  final String? contributor;
  final String? rights;
  final String? date;
  final String? type;
  final String? format;
  final String? identifier;
  final String? language;
  final String? source;
  final String? relation;
  final String? coverage;
  final DateTime? lastModified;

  const BookMetadata({
    this.title,
    this.creator,
    this.subject,
    this.description,
    this.publisher,
    this.contributor,
    this.rights,
    this.date,
    this.type,
    this.format,
    this.identifier,
    this.language,
    this.source,
    this.relation,
    this.coverage,
    this.lastModified,
  });

  factory BookMetadata.fromJson(Map<String, dynamic> json) =>
      _$BookMetadataFromJson(json);

  Map<String, dynamic> toJson() => _$BookMetadataToJson(this);

  BookMetadata copyWith({
    String? title,
    String? creator,
    String? subject,
    String? description,
    String? publisher,
    String? contributor,
    String? rights,
    String? date,
    String? type,
    String? format,
    String? identifier,
    String? language,
    String? source,
    String? relation,
    String? coverage,
    DateTime? lastModified,
  }) {
    return BookMetadata(
      title: title ?? this.title,
      creator: creator ?? this.creator,
      subject: subject ?? this.subject,
      description: description ?? this.description,
      publisher: publisher ?? this.publisher,
      contributor: contributor ?? this.contributor,
      rights: rights ?? this.rights,
      date: date ?? this.date,
      type: type ?? this.type,
      format: format ?? this.format,
      identifier: identifier ?? this.identifier,
      language: language ?? this.language,
      source: source ?? this.source,
      relation: relation ?? this.relation,
      coverage: coverage ?? this.coverage,
      lastModified: lastModified ?? this.lastModified,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookMetadata &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          creator == other.creator &&
          identifier == other.identifier;

  @override
  int get hashCode => Object.hash(title, creator, identifier);
}