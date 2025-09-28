import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document, Types } from 'mongoose';
import { User } from './user.schema';
import { FileEntity } from './file.schema';

export type FilePermissionDocument = FilePermission & Document;

export enum AccessLevel {
  VIEW = 'view',                  // Basic viewing access
  DOWNLOAD = 'download',          // Independent download permission (requires VIEW or EDIT)
  EDIT = 'edit',                  // Can view, edit, and rename (includes VIEW)
  SHARE = 'share',                // Can share to others (requires EDIT access)
  OWNER = 'owner'                 // Full control (only one owner)
}

export enum FileVisibility {
  PRIVATE = 'private',            // Only accessible by owner and shared users
  PUBLIC = 'public'               // Accessible by anyone with link
}

@Schema({ timestamps: true })
export class FilePermission {
  @Prop({ type: Types.ObjectId, ref: 'FileEntity', required: true })
  fileId: Types.ObjectId | FileEntity;

  @Prop({ type: Types.ObjectId, ref: 'User', required: true })
  userId: Types.ObjectId | User;

  @Prop({ type: Types.ObjectId, ref: 'User', required: true })
  grantedBy: Types.ObjectId | User;

  @Prop({ type: String, enum: AccessLevel, required: true })
  accessLevel: AccessLevel;

  @Prop({ default: true })
  isActive: boolean;

  @Prop()
  expiresAt: Date;

  @Prop({ default: Date.now })
  grantedAt: Date;

  @Prop()
  revokedAt: Date;

  @Prop({ type: Types.ObjectId, ref: 'User' })
  revokedBy: Types.ObjectId | User;
}

export const FilePermissionSchema = SchemaFactory.createForClass(FilePermission);

// Create compound index for efficient queries
FilePermissionSchema.index({ fileId: 1, userId: 1 }, { unique: true });
FilePermissionSchema.index({ fileId: 1, isActive: 1 });
FilePermissionSchema.index({ userId: 1, isActive: 1 });