import {
  Controller,
  Get,
  Param,
  Query,
  Res,
  UseGuards,
  BadRequestException,
  NotFoundException,
  InternalServerErrorException,
} from '@nestjs/common';
import { Response } from 'express';
import { PdfThumbnailService, ThumbnailOptions } from './pdf-thumbnail.service';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { User } from '../schemas/user.schema';
import { UploadService } from '../upload/upload.service';
import * as fs from 'fs';
import * as path from 'path';

@Controller('thumbnail')
@UseGuards(JwtAuthGuard)
export class ThumbnailController {
  constructor(
    private readonly pdfThumbnailService: PdfThumbnailService,
    private readonly uploadService: UploadService,
  ) {}

  @Get('pdf/:fileId')
  async getPdfThumbnail(
    @Param('fileId') fileId: string,
    @CurrentUser() user: User,
    @Res() res: Response,
    @Query('width') width?: string,
    @Query('height') height?: string,
    @Query('page') page?: string,
    @Query('quality') quality?: string,
  ): Promise<void> {
    console.log(`PDF thumbnail request for fileId: ${fileId}, user: ${user._id}`);
    try {
      // Validate fileId - handle both ObjectId (24 chars) and potential filename lookups
      if (!fileId || (fileId.length !== 24 && !fileId.includes('-'))) {
        throw new BadRequestException('Invalid file ID format');
      }

      let fileDocument;

      // Try to get file by ObjectId first (standard case)
      if (fileId.length === 24) {
        fileDocument = await this.uploadService.getFileById(fileId, user._id);
      } else {
        // If it looks like a filename, try to find by filename
        // This is a fallback for cases where filename is provided instead of ObjectId
        const files = await this.uploadService.getUserFiles(user._id);
        fileDocument = files.find(f => f.fileName === fileId || f.originalName === fileId);

        if (!fileDocument) {
          throw new BadRequestException(`No PDF file found with identifier: ${fileId}`);
        }
      }
      
      // Check if it's a PDF file
      if (fileDocument.mimeType !== 'application/pdf') {
        throw new BadRequestException('File is not a PDF');
      }

      // Parse query parameters
      const options: ThumbnailOptions = {
        width: width ? parseInt(width, 10) : 300,
        height: height ? parseInt(height, 10) : 400,
        page: page ? parseInt(page, 10) : 1,
        quality: quality ? parseInt(quality, 10) : 80,
      };

      // Validate parameters
      if (options.width < 50 || options.width > 2000) {
        throw new BadRequestException('Width must be between 50 and 2000 pixels');
      }
      if (options.height < 50 || options.height > 2000) {
        throw new BadRequestException('Height must be between 50 and 2000 pixels');
      }
      if (options.page < 1) {
        throw new BadRequestException('Page number must be 1 or greater');
      }
      if (options.quality < 1 || options.quality > 100) {
        throw new BadRequestException('Quality must be between 1 and 100');
      }

      // Use the file path from the database
      const filePath = fileDocument.filePath;

      // Check if file exists on disk
      if (!fs.existsSync(filePath)) {
        throw new NotFoundException('PDF file not found on disk');
      }

      // Generate thumbnail
      const thumbnailBuffer = await this.pdfThumbnailService.generateThumbnailBuffer(
        filePath,
        options,
      );

      // Set response headers
      res.set({
        'Content-Type': 'image/png',
        'Content-Length': thumbnailBuffer.length.toString(),
        'Cache-Control': 'public, max-age=86400', // Cache for 24 hours
        'ETag': `"${fileId}-${options.width}-${options.height}-${options.page}"`,
      });

      // Send thumbnail
      res.send(thumbnailBuffer);

    } catch (error) {
      if (error instanceof BadRequestException || error instanceof NotFoundException) {
        throw error;
      }
      
      console.error('Error generating PDF thumbnail:', error);
      throw new InternalServerErrorException('Failed to generate PDF thumbnail');
    }
  }

  @Get('pdf/:fileId/info')
  async getPdfInfo(
    @Param('fileId') fileId: string,
    @CurrentUser() user: User,
  ) {
    try {
      // Validate fileId
      if (!fileId || fileId.length !== 24) {
        throw new BadRequestException('Invalid file ID');
      }

      // Get file information from database
      const fileDocument = await this.uploadService.getFileById(fileId, user._id);
      
      // Check if it's a PDF file
      if (fileDocument.mimeType !== 'application/pdf') {
        throw new BadRequestException('File is not a PDF');
      }

      // Use the file path from the database
      const filePath = fileDocument.filePath;

      // Check if file exists on disk
      if (!fs.existsSync(filePath)) {
        throw new NotFoundException('PDF file not found on disk');
      }

      // Get PDF information
      const pdfInfo = await this.pdfThumbnailService.getPdfInfo(filePath);

      return {
        fileId,
        ...pdfInfo,
      };

    } catch (error) {
      if (error instanceof BadRequestException || error instanceof NotFoundException) {
        throw error;
      }
      
      console.error('Error getting PDF info:', error);
      throw new InternalServerErrorException('Failed to get PDF information');
    }
  }

  @Get('pdf/:fileId/pages/:pageNumber')
  async getPdfPageThumbnail(
    @Param('fileId') fileId: string,
    @Param('pageNumber') pageNumber: string,
    @CurrentUser() user: User,
    @Res() res: Response,
    @Query('width') width?: string,
    @Query('height') height?: string,
    @Query('quality') quality?: string,
  ): Promise<void> {
    try {
      // Validate parameters
      if (!fileId || fileId.length !== 24) {
        throw new BadRequestException('Invalid file ID');
      }

      const page = parseInt(pageNumber, 10);
      if (isNaN(page) || page < 1) {
        throw new BadRequestException('Invalid page number');
      }

      // Get file information from database
      const fileDocument = await this.uploadService.getFileById(fileId, user._id);
      
      // Check if it's a PDF file
      if (fileDocument.mimeType !== 'application/pdf') {
        throw new BadRequestException('File is not a PDF');
      }

      // Parse options
      const options: ThumbnailOptions = {
        width: width ? parseInt(width, 10) : 300,
        height: height ? parseInt(height, 10) : 400,
        page: page,
        quality: quality ? parseInt(quality, 10) : 80,
      };

      // Validate parameters
      if (options.width < 50 || options.width > 2000) {
        throw new BadRequestException('Width must be between 50 and 2000 pixels');
      }
      if (options.height < 50 || options.height > 2000) {
        throw new BadRequestException('Height must be between 50 and 2000 pixels');
      }

      // Use the file path from the database
      const filePath = fileDocument.filePath;

      // Check if file exists on disk
      if (!fs.existsSync(filePath)) {
        throw new NotFoundException('PDF file not found on disk');
      }

      // Generate thumbnail for specific page
      const thumbnailBuffer = await this.pdfThumbnailService.generateThumbnailBuffer(
        filePath,
        options,
      );

      // Set response headers
      res.set({
        'Content-Type': 'image/png',
        'Content-Length': thumbnailBuffer.length.toString(),
        'Cache-Control': 'public, max-age=86400', // Cache for 24 hours
        'ETag': `"${fileId}-${options.width}-${options.height}-${page}"`,
      });

      // Send thumbnail
      res.send(thumbnailBuffer);

    } catch (error) {
      if (error instanceof BadRequestException || error instanceof NotFoundException) {
        throw error;
      }
      
      console.error('Error generating PDF page thumbnail:', error);
      throw new InternalServerErrorException('Failed to generate PDF page thumbnail');
    }
  }
}