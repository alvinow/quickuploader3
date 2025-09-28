import {
  IsString,
  IsNotEmpty,
  IsObject,
  IsBoolean,
  IsOptional,
  IsArray,
  IsNumber,
  Min,
  Max,
  Matches,
  MaxLength,
  MinLength,
  ValidateNested,
} from 'class-validator';
import { Type } from 'class-transformer';

export class CreateLanguagePackDto {
  @IsString()
  @IsNotEmpty()
  @MinLength(2)
  @MaxLength(10)
  @Matches(/^[a-z]{2}(-[A-Z]{2})?$/, {
    message: 'Language code must be in format like "en", "en-US", "zh-CN"',
  })
  languageCode: string;

  @IsString()
  @IsNotEmpty()
  @MinLength(1)
  @MaxLength(100)
  name: string;

  @IsString()
  @IsOptional()
  @Matches(/^\d+\.\d+\.\d+$/, {
    message: 'Version must be in semver format (e.g., 1.0.0)',
  })
  version?: string;

  @IsObject()
  @IsNotEmpty()
  keys: Record<string, string>;

  @IsBoolean()
  @IsOptional()
  isActive?: boolean;

  @IsString()
  @IsOptional()
  @MaxLength(500)
  description?: string;

  @IsArray()
  @IsOptional()
  @IsString({ each: true })
  tags?: string[];

  @IsString()
  @IsOptional()
  @MaxLength(100)
  author?: string;

  @IsNumber()
  @IsOptional()
  @Min(0)
  @Max(100)
  completionPercentage?: number;

  @IsObject()
  @IsOptional()
  metadata?: Record<string, any>;
}

export class UpdateLanguagePackDto {
  @IsString()
  @IsOptional()
  @MinLength(1)
  @MaxLength(100)
  name?: string;

  @IsString()
  @IsOptional()
  @Matches(/^\d+\.\d+\.\d+$/, {
    message: 'Version must be in semver format (e.g., 1.0.0)',
  })
  version?: string;

  @IsObject()
  @IsOptional()
  keys?: Record<string, string>;

  @IsBoolean()
  @IsOptional()
  isActive?: boolean;

  @IsString()
  @IsOptional()
  @MaxLength(500)
  description?: string;

  @IsArray()
  @IsOptional()
  @IsString({ each: true })
  tags?: string[];

  @IsString()
  @IsOptional()
  @MaxLength(100)
  author?: string;

  @IsNumber()
  @IsOptional()
  @Min(0)
  @Max(100)
  completionPercentage?: number;

  @IsObject()
  @IsOptional()
  metadata?: Record<string, any>;
}

export class LanguagePackKeyDto {
  @IsString()
  @IsNotEmpty()
  key: string;

  @IsString()
  @IsNotEmpty()
  value: string;

  @IsString()
  @IsOptional()
  description?: string;
}

export class BulkUpdateKeysDto {
  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => LanguagePackKeyDto)
  keys: LanguagePackKeyDto[];

  @IsBoolean()
  @IsOptional()
  replaceAll?: boolean;
}

export class LanguagePackFilterDto {
  @IsString()
  @IsOptional()
  search?: string;

  @IsArray()
  @IsOptional()
  @IsString({ each: true })
  tags?: string[];

  @IsBoolean()
  @IsOptional()
  isActive?: boolean;

  @IsString()
  @IsOptional()
  author?: string;

  @IsNumber()
  @IsOptional()
  @Min(0)
  @Max(100)
  minCompletionPercentage?: number;
}

export class LanguagePackResponseDto {
  success: boolean;
  data?: any;
  message: string;
  error?: string;
}

export class AvailableLanguageDto {
  code: string;
  name: string;
  version: string;
  lastUpdated: Date;
  completionPercentage?: number;
  isDefault?: boolean;
}

export class LanguagePackVersionDto {
  languageCode: string;
  version: string;
  lastUpdated: string;
  keyCount?: number;
  completionPercentage?: number;
}