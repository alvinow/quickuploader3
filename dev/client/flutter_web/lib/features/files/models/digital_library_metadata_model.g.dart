// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'digital_library_metadata_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DigitalLibraryMetadata _$DigitalLibraryMetadataFromJson(
        Map<String, dynamic> json) =>
    DigitalLibraryMetadata(
      identifier: json['identifier'] as String?,
      title: json['title'] as String?,
      subtitle: json['subtitle'] as String?,
      authors:
          (json['authors'] as List<dynamic>?)?.map((e) => e as String).toList(),
      creators: (json['creators'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      publisher: json['publisher'] as String?,
      publicationDate: json['publicationDate'] as String?,
      edition: json['edition'] as String?,
      languages: (json['languages'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      subjects: (json['subjects'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      keywords: (json['keywords'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      description: json['description'] as String?,
      abstract: json['abstract'] as String?,
      format: json['format'] as String?,
      technicalSpecs: json['technicalSpecs'] as String?,
      rights: json['rights'] as String?,
      license: json['license'] as String?,
      coverage: json['coverage'] as String?,
      geographicCoverage: json['geographicCoverage'] as String?,
      temporalCoverage: json['temporalCoverage'] as String?,
      contributors: (json['contributors'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      tableOfContents: (json['tableOfContents'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      physicalDescription: json['physicalDescription'] as String?,
      pageCount: (json['pageCount'] as num?)?.toInt(),
      hasIllustrations: json['hasIllustrations'] as bool?,
      isbn: json['isbn'] as String?,
      doi: json['doi'] as String?,
      issn: json['issn'] as String?,
      categories: (json['categories'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      deweyDecimal: json['deweyDecimal'] as String?,
      libraryOfCongressClass: json['libraryOfCongressClass'] as String?,
      acquisitionDate: json['acquisitionDate'] as String?,
      digitizationDate: json['digitizationDate'] as String?,
      lastModified: json['lastModified'] == null
          ? null
          : DateTime.parse(json['lastModified'] as String),
      notes: json['notes'] as String?,
      condition: json['condition'] as String?,
      source: json['source'] as String?,
      accessRestrictions: json['accessRestrictions'] as String?,
      targetAudience: json['targetAudience'] as String?,
      relatedResources: (json['relatedResources'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$DigitalLibraryMetadataToJson(
        DigitalLibraryMetadata instance) =>
    <String, dynamic>{
      'identifier': instance.identifier,
      'title': instance.title,
      'subtitle': instance.subtitle,
      'authors': instance.authors,
      'creators': instance.creators,
      'publisher': instance.publisher,
      'publicationDate': instance.publicationDate,
      'edition': instance.edition,
      'languages': instance.languages,
      'subjects': instance.subjects,
      'keywords': instance.keywords,
      'description': instance.description,
      'abstract': instance.abstract,
      'format': instance.format,
      'technicalSpecs': instance.technicalSpecs,
      'rights': instance.rights,
      'license': instance.license,
      'coverage': instance.coverage,
      'geographicCoverage': instance.geographicCoverage,
      'temporalCoverage': instance.temporalCoverage,
      'contributors': instance.contributors,
      'tableOfContents': instance.tableOfContents,
      'physicalDescription': instance.physicalDescription,
      'pageCount': instance.pageCount,
      'hasIllustrations': instance.hasIllustrations,
      'isbn': instance.isbn,
      'doi': instance.doi,
      'issn': instance.issn,
      'categories': instance.categories,
      'deweyDecimal': instance.deweyDecimal,
      'libraryOfCongressClass': instance.libraryOfCongressClass,
      'acquisitionDate': instance.acquisitionDate,
      'digitizationDate': instance.digitizationDate,
      'lastModified': instance.lastModified?.toIso8601String(),
      'notes': instance.notes,
      'condition': instance.condition,
      'source': instance.source,
      'accessRestrictions': instance.accessRestrictions,
      'targetAudience': instance.targetAudience,
      'relatedResources': instance.relatedResources,
    };
