import { IsEmail, IsEnum, IsOptional, IsDateString, IsString, IsBoolean, IsArray, ValidateNested } from 'class-validator';
import { Type } from 'class-transformer';
import { AccessLevel } from '../schemas/file-permission.schema';
import { FileVisibility } from '../schemas/file.schema';

export class ShareFileDto {
  @IsEmail()
  userEmail: string;

  @IsEnum(AccessLevel)
  accessLevel: AccessLevel;

  @IsOptional()
  @IsDateString()
  expiresAt?: Date;
}

export class BulkShareFileDto {
  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => ShareFileDto)
  shares: ShareFileDto[];
}

export class UpdateFileVisibilityDto {
  @IsEnum(FileVisibility)
  visibility: FileVisibility;

  @IsOptional()
  @IsBoolean()
  generatePublicLink?: boolean;
}

export class UpdatePermissionDto {
  @IsEnum(AccessLevel)
  accessLevel: AccessLevel;

  @IsOptional()
  @IsDateString()
  expiresAt?: Date;
}

export class RevokePermissionDto {
  @IsString()
  userId: string;
}

export class FileAccessLogQueryDto {
  @IsOptional()
  @IsString()
  action?: string;

  @IsOptional()
  @IsString()
  userId?: string;

  @IsOptional()
  @IsDateString()
  startDate?: Date;

  @IsOptional()
  @IsDateString()
  endDate?: Date;

  @IsOptional()
  @IsString()
  page?: string;

  @IsOptional()
  @IsString()
  limit?: string;
}

export class FilePermissionResponseDto {
  id: string;
  userId: string;
  userEmail: string;
  userName: string;
  accessLevel: AccessLevel;
  grantedBy: string;
  grantedAt: Date;
  expiresAt?: Date;
  isActive: boolean;
}

export class FileAccessLogResponseDto {
  id: string;
  userId: string;
  userEmail: string;
  userName: string;
  action: string;
  timestamp: Date;
  ipAddress: string;
  userAgent: string;
  metadata?: Record<string, any>;
  targetUserId?: string;
  targetUserEmail?: string;
  oldValue?: string;
  newValue?: string;
}