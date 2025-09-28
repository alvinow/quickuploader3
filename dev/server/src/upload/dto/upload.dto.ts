import { IsOptional, IsString, IsBoolean } from 'class-validator';

export class UploadResponseDto {
  id: string;
  originalName: string;
  fileName: string;
  mimeType: string;
  size: number;
  checksum: string;
  uploadedAt: Date;
}

export class FileUploadDto {
  @IsOptional()
  @IsString()
  description?: string;

  @IsOptional()
  metadata?: Record<string, any>;

  @IsOptional()
  @IsString()
  originalFileName?: string;
}