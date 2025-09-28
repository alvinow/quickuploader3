import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';

@Schema({ _id: false })
export class DigitalLibraryMetadata {
  // Core Metadata Fields for Books
  
  @Prop()
  identifier: string; // Unique ID (ISBN, DOI, internal library ID)

  @Prop()
  title: string; // Main title of the book

  @Prop()
  subtitle: string; // Subtitle if applicable

  @Prop([String])
  authors: string[]; // Array of author names

  @Prop([String])
  creators: string[]; // Array of creator names (editors, contributors)

  @Prop()
  publisher: string; // Organization or person responsible for publishing

  @Prop()
  publicationDate: Date; // When the book was published

  @Prop()
  edition: string; // Edition number (1st, 2nd, revised, etc.)

  @Prop([String])
  languages: string[]; // Language(s) the book is written in

  @Prop([String])
  subjects: string[]; // Thematic descriptors or tags

  @Prop([String])
  keywords: string[]; // Additional keywords for searching

  @Prop()
  description: string; // Short summary of the book content

  @Prop()
  abstract: string; // Abstract or longer description

  @Prop()
  format: string; // File type (PDF, EPUB, MOBI, etc.)

  @Prop()
  technicalSpecs: string; // Technical specifications (size, etc.)

  @Prop()
  rights: string; // Copyright statement or usage rights

  @Prop()
  license: string; // License type (Creative Commons, public domain, etc.)

  @Prop()
  coverage: string; // Geographic location or time period covered

  @Prop()
  geographicCoverage: string; // Geographic location covered by content

  @Prop()
  temporalCoverage: string; // Time period covered by content

  @Prop([String])
  contributors: string[]; // Additional roles (illustrator, translator, editor)

  @Prop([String])
  tableOfContents: string[]; // List of chapters or sections

  @Prop()
  physicalDescription: string; // Number of pages, illustrations, dimensions

  @Prop()
  pageCount: number; // Total number of pages

  @Prop()
  hasIllustrations: boolean; // Whether the book contains illustrations

  @Prop()
  isbn: string; // ISBN if available

  @Prop()
  doi: string; // DOI if available

  @Prop()
  issn: string; // ISSN for serials

  @Prop([String])
  categories: string[]; // Library categories/classifications

  @Prop()
  deweyDecimal: string; // Dewey Decimal Classification

  @Prop()
  libraryOfCongressClass: string; // Library of Congress Classification

  @Prop()
  acquisitionDate: Date; // When the library acquired the item

  @Prop()
  digitizationDate: Date; // When the item was digitized

  @Prop()
  lastModified: Date; // Last metadata modification date

  @Prop()
  notes: string; // Additional notes about the item

  @Prop()
  condition: string; // Physical condition of original (if applicable)

  @Prop()
  source: string; // Source of the digital file

  @Prop()
  accessRestrictions: string; // Any access restrictions

  @Prop()
  targetAudience: string; // Intended audience (general, academic, children, etc.)

  @Prop([String])
  relatedResources: string[]; // URLs or references to related resources
}

export const DigitalLibraryMetadataSchema = SchemaFactory.createForClass(DigitalLibraryMetadata);