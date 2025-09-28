import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';

@Schema({ _id: false })
export class BookMetadata {
  // Digital Book Metadata Elements
  
  @Prop()
  title: string; // The name given to the resource

  @Prop()
  creator: string; // The person or organization primarily responsible for creating the book

  @Prop()
  subject: string; // The topic of the book

  @Prop()
  description: string; // An account or summary of the book

  @Prop()
  publisher: string; // The entity responsible for making the book available

  @Prop()
  contributor: string; // A person or organization that has made secondary contributions

  @Prop()
  rights: string; // Information about rights held over the resource

  @Prop()
  date: string; // The point or period in time associated with an event

  @Prop()
  type: string; // The nature or genre of the resource

  @Prop()
  format: string; // The physical or digital manifestation of the book

  @Prop()
  identifier: string; // An unambiguous reference to the book

  @Prop()
  language: string; // The language of the book's intellectual content

  @Prop()
  source: string; // A related resource from which the described book is derived

  @Prop()
  relation: string; // A related resource

  @Prop()
  coverage: string; // The spatial or temporal topic of the book

  @Prop()
  lastModified: Date; // Last metadata modification date
}

export const BookMetadataSchema = SchemaFactory.createForClass(BookMetadata);