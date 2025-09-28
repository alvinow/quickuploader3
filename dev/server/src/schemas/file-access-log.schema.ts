import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document, Types } from 'mongoose';
import { User } from './user.schema';
import { FileEntity } from './file.schema';

export type FileAccessLogDocument = FileAccessLog & Document;

export enum AccessAction {
  VIEW = 'view',
  DOWNLOAD = 'download',
  EDIT = 'edit',
  SHARE = 'share',
  RENAME = 'rename',
  DELETE = 'delete',
  RESTORE = 'restore',
  STAR = 'star',
  UNSTAR = 'unstar',
  PERMISSION_GRANTED = 'permission_granted',
  PERMISSION_REVOKED = 'permission_revoked',
  VISIBILITY_CHANGED = 'visibility_changed',
  METADATA_UPDATE = 'metadata_update'
}

@Schema({ timestamps: true })
export class FileAccessLog {
  @Prop({ type: Types.ObjectId, ref: 'FileEntity', required: true })
  fileId: Types.ObjectId | FileEntity;

  @Prop({ type: Types.ObjectId, ref: 'User', required: true })
  userId: Types.ObjectId | User;

  @Prop({ type: String, enum: AccessAction, required: true })
  action: AccessAction;

  @Prop({ required: true })
  ipAddress: string;

  @Prop({ required: true })
  userAgent: string;

  @Prop({ type: Object })
  metadata: Record<string, any>;

  @Prop({ default: Date.now })
  timestamp: Date;

  // Additional context for some actions
  @Prop({ type: Types.ObjectId, ref: 'User' })
  targetUserId: Types.ObjectId | User; // For share/permission actions

  @Prop()
  oldValue: string; // For edit actions (old filename)

  @Prop()
  newValue: string; // For edit actions (new filename)
}

export const FileAccessLogSchema = SchemaFactory.createForClass(FileAccessLog);

// Create indexes for efficient queries
FileAccessLogSchema.index({ fileId: 1, timestamp: -1 });
FileAccessLogSchema.index({ userId: 1, timestamp: -1 });
FileAccessLogSchema.index({ fileId: 1, action: 1, timestamp: -1 });