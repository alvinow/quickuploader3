import {
  Controller,
  Get,
  Post,
  Put,
  Delete,
  Param,
  Body,
  Query,
  HttpStatus,
  HttpException,
} from '@nestjs/common';
import { LanguagePackService } from './language-pack.service';
import { CreateLanguagePackDto, UpdateLanguagePackDto } from './dto/language-pack.dto';

@Controller('language-pack')
export class LanguagePackController {
  constructor(private readonly languagePackService: LanguagePackService) {}

  @Get('available')
  async getAvailableLanguages() {
    try {
      const languages = await this.languagePackService.getAvailableLanguages();
      return {
        success: true,
        data: languages,
        message: 'Available languages retrieved successfully',
      };
    } catch (error) {
      throw new HttpException(
        {
          success: false,
          message: 'Failed to retrieve available languages',
          error: error.message,
        },
        HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }
  }

  @Get('pack/:languageCode')
  async getLanguagePack(@Param('languageCode') languageCode: string) {
    try {
      const languagePack = await this.languagePackService.getLanguagePack(languageCode);

      if (!languagePack) {
        throw new HttpException(
          {
            success: false,
            message: `Language pack for '${languageCode}' not found`,
          },
          HttpStatus.NOT_FOUND,
        );
      }

      return {
        success: true,
        data: languagePack,
        message: `Language pack for '${languageCode}' retrieved successfully`,
      };
    } catch (error) {
      if (error instanceof HttpException) {
        throw error;
      }

      throw new HttpException(
        {
          success: false,
          message: 'Failed to retrieve language pack',
          error: error.message,
        },
        HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }
  }

  @Get('pack/:languageCode/version')
  async getLanguagePackVersion(@Param('languageCode') languageCode: string) {
    try {
      const version = await this.languagePackService.getLanguagePackVersion(languageCode);

      return {
        success: true,
        data: {
          languageCode,
          version,
          lastUpdated: new Date().toISOString(),
        },
        message: 'Language pack version retrieved successfully',
      };
    } catch (error) {
      throw new HttpException(
        {
          success: false,
          message: 'Failed to retrieve language pack version',
          error: error.message,
        },
        HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }
  }

  @Get('pack/:languageCode/keys')
  async getLanguagePackKeys(
    @Param('languageCode') languageCode: string,
    @Query('namespace') namespace?: string,
  ) {
    try {
      const keys = await this.languagePackService.getLanguagePackKeys(
        languageCode,
        namespace,
      );

      return {
        success: true,
        data: {
          languageCode,
          namespace: namespace || 'all',
          keys,
          count: Object.keys(keys).length,
        },
        message: 'Language pack keys retrieved successfully',
      };
    } catch (error) {
      throw new HttpException(
        {
          success: false,
          message: 'Failed to retrieve language pack keys',
          error: error.message,
        },
        HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }
  }

  @Get('fallback/:primaryLanguage/:fallbackLanguage')
  async getLanguagePackWithFallback(
    @Param('primaryLanguage') primaryLanguage: string,
    @Param('fallbackLanguage') fallbackLanguage: string,
  ) {
    try {
      const languagePack = await this.languagePackService.getLanguagePackWithFallback(
        primaryLanguage,
        fallbackLanguage,
      );

      return {
        success: true,
        data: languagePack,
        message: 'Language pack with fallback retrieved successfully',
      };
    } catch (error) {
      throw new HttpException(
        {
          success: false,
          message: 'Failed to retrieve language pack with fallback',
          error: error.message,
        },
        HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }
  }

  // Admin endpoints - TODO: Add authentication when JWT guard is available
  @Post('admin/pack')
  async createLanguagePack(@Body() createLanguagePackDto: CreateLanguagePackDto) {
    try {
      const languagePack = await this.languagePackService.createLanguagePack(
        createLanguagePackDto,
      );

      return {
        success: true,
        data: languagePack,
        message: 'Language pack created successfully',
      };
    } catch (error) {
      throw new HttpException(
        {
          success: false,
          message: 'Failed to create language pack',
          error: error.message,
        },
        HttpStatus.BAD_REQUEST,
      );
    }
  }

  @Put('admin/pack/:languageCode')
  async updateLanguagePack(
    @Param('languageCode') languageCode: string,
    @Body() updateLanguagePackDto: UpdateLanguagePackDto,
  ) {
    try {
      const languagePack = await this.languagePackService.updateLanguagePack(
        languageCode,
        updateLanguagePackDto,
      );

      return {
        success: true,
        data: languagePack,
        message: 'Language pack updated successfully',
      };
    } catch (error) {
      throw new HttpException(
        {
          success: false,
          message: 'Failed to update language pack',
          error: error.message,
        },
        HttpStatus.BAD_REQUEST,
      );
    }
  }

  @Delete('admin/pack/:languageCode')
  async deleteLanguagePack(@Param('languageCode') languageCode: string) {
    try {
      await this.languagePackService.deleteLanguagePack(languageCode);

      return {
        success: true,
        message: 'Language pack deleted successfully',
      };
    } catch (error) {
      throw new HttpException(
        {
          success: false,
          message: 'Failed to delete language pack',
          error: error.message,
        },
        HttpStatus.BAD_REQUEST,
      );
    }
  }
}