import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document, Types } from 'mongoose';
import { User } from './user.schema';
import { BookMetadata, BookMetadataSchema } from './book-metadata.schema';

export enum FileVisibility {
  PRIVATE = 'private',
  PUBLIC = 'public'
}

export type FileDocument = FileEntity & Document;

@Schema({ timestamps: true })
export class FileEntity {
  @Prop({ type: Types.ObjectId, ref: 'User', required: true })
  userId: Types.ObjectId | User;

  @Prop({ required: true })
  originalName: string;

  @Prop({ required: true })
  fileName: string;

  @Prop({ required: true })
  filePath: string;

  @Prop({ required: true })
  mimeType: string;

  @Prop({ required: true })
  size: number;

  @Prop()
  checksum: string;

  @Prop({ type: Object })
  metadata: Record<string, any>;

  @Prop({ type: BookMetadataSchema })
  bookMetadata: BookMetadata;

  @Prop({ default: false })
  isStarred: boolean;

  @Prop({ default: false })
  isTrashed: boolean;

  @Prop()
  trashedAt: Date;


  @Prop({ type: String, enum: FileVisibility, default: FileVisibility.PRIVATE })
  visibility: FileVisibility;

  @Prop()
  publicShareToken: string;

  @Prop({ default: Date.now })
  createdAt: Date;

  @Prop({ default: Date.now })
  updatedAt: Date;
}

export const FileSchema = SchemaFactory.createForClass(FileEntity);