import 'package:json_annotation/json_annotation.dart';

part 'digital_library_metadata_model.g.dart';

@JsonSerializable()
class DigitalLibraryMetadata {
  final String? identifier;
  final String? title;
  final String? subtitle;
  final List<String>? authors;
  final List<String>? creators;
  final String? publisher;
  final String? publicationDate;
  final String? edition;
  final List<String>? languages;
  final List<String>? subjects;
  final List<String>? keywords;
  final String? description;
  final String? abstract;
  final String? format;
  final String? technicalSpecs;
  final String? rights;
  final String? license;
  final String? coverage;
  final String? geographicCoverage;
  final String? temporalCoverage;
  final List<String>? contributors;
  final List<String>? tableOfContents;
  final String? physicalDescription;
  final int? pageCount;
  final bool? hasIllustrations;
  final String? isbn;
  final String? doi;
  final String? issn;
  final List<String>? categories;
  final String? deweyDecimal;
  final String? libraryOfCongressClass;
  final String? acquisitionDate;
  final String? digitizationDate;
  final DateTime? lastModified;
  final String? notes;
  final String? condition;
  final String? source;
  final String? accessRestrictions;
  final String? targetAudience;
  final List<String>? relatedResources;

  const DigitalLibraryMetadata({
    this.identifier,
    this.title,
    this.subtitle,
    this.authors,
    this.creators,
    this.publisher,
    this.publicationDate,
    this.edition,
    this.languages,
    this.subjects,
    this.keywords,
    this.description,
    this.abstract,
    this.format,
    this.technicalSpecs,
    this.rights,
    this.license,
    this.coverage,
    this.geographicCoverage,
    this.temporalCoverage,
    this.contributors,
    this.tableOfContents,
    this.physicalDescription,
    this.pageCount,
    this.hasIllustrations,
    this.isbn,
    this.doi,
    this.issn,
    this.categories,
    this.deweyDecimal,
    this.libraryOfCongressClass,
    this.acquisitionDate,
    this.digitizationDate,
    this.lastModified,
    this.notes,
    this.condition,
    this.source,
    this.accessRestrictions,
    this.targetAudience,
    this.relatedResources,
  });

  factory DigitalLibraryMetadata.fromJson(Map<String, dynamic> json) =>
      _$DigitalLibraryMetadataFromJson(json);

  Map<String, dynamic> toJson() => _$DigitalLibraryMetadataToJson(this);

  DigitalLibraryMetadata copyWith({
    String? identifier,
    String? title,
    String? subtitle,
    List<String>? authors,
    List<String>? creators,
    String? publisher,
    String? publicationDate,
    String? edition,
    List<String>? languages,
    List<String>? subjects,
    List<String>? keywords,
    String? description,
    String? abstract,
    String? format,
    String? technicalSpecs,
    String? rights,
    String? license,
    String? coverage,
    String? geographicCoverage,
    String? temporalCoverage,
    List<String>? contributors,
    List<String>? tableOfContents,
    String? physicalDescription,
    int? pageCount,
    bool? hasIllustrations,
    String? isbn,
    String? doi,
    String? issn,
    List<String>? categories,
    String? deweyDecimal,
    String? libraryOfCongressClass,
    String? acquisitionDate,
    String? digitizationDate,
    DateTime? lastModified,
    String? notes,
    String? condition,
    String? source,
    String? accessRestrictions,
    String? targetAudience,
    List<String>? relatedResources,
  }) {
    return DigitalLibraryMetadata(
      identifier: identifier ?? this.identifier,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      authors: authors ?? this.authors,
      creators: creators ?? this.creators,
      publisher: publisher ?? this.publisher,
      publicationDate: publicationDate ?? this.publicationDate,
      edition: edition ?? this.edition,
      languages: languages ?? this.languages,
      subjects: subjects ?? this.subjects,
      keywords: keywords ?? this.keywords,
      description: description ?? this.description,
      abstract: abstract ?? this.abstract,
      format: format ?? this.format,
      technicalSpecs: technicalSpecs ?? this.technicalSpecs,
      rights: rights ?? this.rights,
      license: license ?? this.license,
      coverage: coverage ?? this.coverage,
      geographicCoverage: geographicCoverage ?? this.geographicCoverage,
      temporalCoverage: temporalCoverage ?? this.temporalCoverage,
      contributors: contributors ?? this.contributors,
      tableOfContents: tableOfContents ?? this.tableOfContents,
      physicalDescription: physicalDescription ?? this.physicalDescription,
      pageCount: pageCount ?? this.pageCount,
      hasIllustrations: hasIllustrations ?? this.hasIllustrations,
      isbn: isbn ?? this.isbn,
      doi: doi ?? this.doi,
      issn: issn ?? this.issn,
      categories: categories ?? this.categories,
      deweyDecimal: deweyDecimal ?? this.deweyDecimal,
      libraryOfCongressClass: libraryOfCongressClass ?? this.libraryOfCongressClass,
      acquisitionDate: acquisitionDate ?? this.acquisitionDate,
      digitizationDate: digitizationDate ?? this.digitizationDate,
      lastModified: lastModified ?? this.lastModified,
      notes: notes ?? this.notes,
      condition: condition ?? this.condition,
      source: source ?? this.source,
      accessRestrictions: accessRestrictions ?? this.accessRestrictions,
      targetAudience: targetAudience ?? this.targetAudience,
      relatedResources: relatedResources ?? this.relatedResources,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DigitalLibraryMetadata &&
          runtimeType == other.runtimeType &&
          identifier == other.identifier &&
          title == other.title &&
          subtitle == other.subtitle;

  @override
  int get hashCode => Object.hash(identifier, title, subtitle);
}