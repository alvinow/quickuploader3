import {
  Controller,
  Post,
  Get,
  Delete,
  Param,
  UseGuards,
  UseInterceptors,
  UploadedFile,
  Body,
  ValidationPipe,
  Put,
  Patch,
  Res,
  Req,
  Header,
} from '@nestjs/common';
import { Response, Request } from 'express';
import { FileInterceptor } from '@nestjs/platform-express';
import { diskStorage } from 'multer';
import { UploadService } from './upload.service';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { FileAccessGuard, RequireFileAccess } from '../guards/file-access.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { User } from '../schemas/user.schema';
import { UploadResponseDto, FileUploadDto } from './dto/upload.dto';
import { AccessLevel, FileVisibility } from '../schemas/file-permission.schema';
import { FileSharingService } from '../sharing/file-sharing.service';
import { UpdateFileVisibilityDto } from '../dto/file-sharing.dto';
import { UpdateBookMetadataDto } from '../dto/book-metadata.dto';
import * as path from 'path';
import * as fs from 'fs';

@Controller('upload')
@UseGuards(JwtAuthGuard)
export class UploadController {
  constructor(
    private readonly uploadService: UploadService,
    private readonly fileSharingService: FileSharingService,
  ) {}

  @Post()
  @UseInterceptors(
    FileInterceptor('file', {
      storage: diskStorage({
        destination: './temp',
        filename: (req, file, cb) => {
          const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1e9);
          const ext = path.extname(file.originalname);
          cb(null, `${file.fieldname}-${uniqueSuffix}${ext}`);
        },
      }),
      limits: {
        fileSize: 2 * 1024 * 1024 * 1024, // 2GB limit
        fieldNameSize: 100,
        fieldSize: 1024 * 1024,
        fields: 10,
        files: 1
      },
    }),
  )
  async uploadFile(
    @UploadedFile() file: Express.Multer.File,
    @CurrentUser() user: User,
    @Body(ValidationPipe) uploadDto: FileUploadDto,
  ): Promise<UploadResponseDto> {
    return this.uploadService.uploadFile(file, user, uploadDto);
  }

  @Get()
  async getUserFiles(@CurrentUser() user: User) {
    const files = await this.uploadService.getUserFiles(user._id);
    return files.map(file => ({
      id: file._id.toString(),
      originalName: file.originalName,
      fileName: file.fileName,
      mimeType: file.mimeType,
      size: file.size,
      checksum: file.checksum || null,
      uploadedAt: file.createdAt,
      metadata: file.metadata || null,
      isStarred: file.isStarred || false,
      isTrashed: file.isTrashed || false,
      trashedAt: file.trashedAt || null,

      visibility: file.visibility || 'private',
      publicShareToken: file.publicShareToken || null,
    }));
  }

  @Get('starred')
  async getStarredFiles(@CurrentUser() user: User) {
    const files = await this.uploadService.getStarredFiles(user._id);
    return files.map(file => ({
      id: file._id.toString(),
      originalName: file.originalName,
      fileName: file.fileName,
      mimeType: file.mimeType,
      size: file.size,
      checksum: file.checksum || null,
      uploadedAt: file.createdAt,
      metadata: file.metadata || null,
      isStarred: file.isStarred || false,
      isTrashed: file.isTrashed || false,
      trashedAt: file.trashedAt || null,

      visibility: file.visibility || 'private',
      publicShareToken: file.publicShareToken || null,
    }));
  }

  @Get('trash')
  async getTrashedFiles(@CurrentUser() user: User) {
    const files = await this.uploadService.getTrashedFiles(user._id);
    return files.map(file => ({
      id: file._id.toString(),
      originalName: file.originalName,
      fileName: file.fileName,
      mimeType: file.mimeType,
      size: file.size,
      checksum: file.checksum || null,
      uploadedAt: file.createdAt,
      trashedAt: file.trashedAt || null,
      metadata: file.metadata || null,
      isStarred: file.isStarred || false,
      isTrashed: file.isTrashed || false,

      visibility: file.visibility || 'private',
      publicShareToken: file.publicShareToken || null,
    }));
  }

  @Get(':id/download')
  @UseGuards(FileAccessGuard)
  @RequireFileAccess([AccessLevel.DOWNLOAD, AccessLevel.EDIT, AccessLevel.SHARE, AccessLevel.OWNER])
  async downloadFile(
    @Param('id') fileId: string,
    @CurrentUser() user: User,
    @Req() req: Request,
    @Res() res: Response,
  ) {
    const { filePath, originalName, mimeType } = await this.uploadService.downloadFile(
      fileId, 
      user._id, 
      req.ip || 'unknown', 
      req.get('User-Agent') || 'unknown'
    );
    
    res.setHeader('Content-Type', mimeType);
    res.setHeader('Content-Disposition', `attachment; filename="${originalName}"`);
    
    return res.sendFile(path.resolve(filePath));
  }

  @Get(':id/stream')
  @UseGuards(FileAccessGuard)
  @RequireFileAccess([AccessLevel.VIEW, AccessLevel.DOWNLOAD, AccessLevel.EDIT, AccessLevel.SHARE, AccessLevel.OWNER])
  async streamFile(
    @Param('id') fileId: string,
    @CurrentUser() user: User,
    @Req() req: Request,
    @Res() res: Response,
  ) {
    const { filePath, originalName, mimeType } = await this.uploadService.downloadFile(
      fileId, 
      user._id, 
      req.ip || 'unknown', 
      req.get('User-Agent') || 'unknown'
    );
    
    const absolutePath = path.resolve(filePath);
    
    // Check if file exists
    if (!fs.existsSync(absolutePath)) {
      return res.status(404).json({ message: 'File not found' });
    }

    const stat = fs.statSync(absolutePath);
    const fileSize = stat.size;
    const range = req.headers.range;

    // Set common headers
    res.setHeader('Content-Type', mimeType);
    res.setHeader('Accept-Ranges', 'bytes');
    res.setHeader('Content-Length', fileSize.toString());
    res.setHeader('Cache-Control', 'no-cache');

    if (range) {
      // Parse range header
      const parts = range.replace(/bytes=/, "").split("-");
      const start = parseInt(parts[0], 10);
      const end = parts[1] ? parseInt(parts[1], 10) : fileSize - 1;
      const chunksize = (end - start) + 1;

      // Validate range
      if (start >= fileSize || end >= fileSize) {
        res.setHeader('Content-Range', `bytes */${fileSize}`);
        return res.status(416).json({ message: 'Range not satisfiable' });
      }

      // Set partial content headers
      res.status(206);
      res.setHeader('Content-Range', `bytes ${start}-${end}/${fileSize}`);
      res.setHeader('Content-Length', chunksize.toString());

      // Create read stream for the specified range
      const stream = fs.createReadStream(absolutePath, { start, end });
      stream.pipe(res);
    } else {
      // Send entire file
      res.status(200);
      const stream = fs.createReadStream(absolutePath);
      stream.pipe(res);
    }
  }

  @Get(':id')
  @UseGuards(FileAccessGuard)
  @RequireFileAccess([AccessLevel.VIEW, AccessLevel.DOWNLOAD, AccessLevel.EDIT, AccessLevel.SHARE, AccessLevel.OWNER])
  async getFile(@Param('id') fileId: string, @CurrentUser() user: User) {
    const file = await this.uploadService.getFileById(fileId, user._id);
    return {
      id: file._id.toString(),
      originalName: file.originalName,
      fileName: file.fileName,
      mimeType: file.mimeType,
      size: file.size,
      checksum: file.checksum || null,
      uploadedAt: file.createdAt,
      metadata: file.metadata || null,
      isStarred: file.isStarred || false,
      isTrashed: file.isTrashed || false,

    };
  }

  @Put(':id/rename')
  @UseGuards(FileAccessGuard)
  @RequireFileAccess([AccessLevel.EDIT, AccessLevel.SHARE, AccessLevel.OWNER])
  async renameFile(
    @Param('id') fileId: string,
    @CurrentUser() user: User,
    @Body('name') newName: string,
    @Req() req: Request,
  ) {
    const file = await this.uploadService.renameFile(
      fileId, 
      user._id, 
      newName,
      req.ip || 'unknown',
      req.get('User-Agent') || 'unknown'
    );
    return {
      id: file._id.toString(),
      originalName: file.originalName,
      fileName: file.fileName,
      mimeType: file.mimeType,
      size: file.size,
      checksum: file.checksum || null,
      uploadedAt: file.createdAt,
      metadata: file.metadata || null,
      isStarred: file.isStarred || false,
      isTrashed: file.isTrashed || false,

    };
  }

  @Patch(':id/star')
  @UseGuards(FileAccessGuard)
  @RequireFileAccess([AccessLevel.VIEW, AccessLevel.DOWNLOAD, AccessLevel.EDIT, AccessLevel.SHARE, AccessLevel.OWNER])
  async toggleStarred(
    @Param('id') fileId: string, 
    @CurrentUser() user: User,
    @Req() req: Request,
  ) {
    const file = await this.uploadService.toggleStarred(
      fileId, 
      user._id,
      req.ip || 'unknown',
      req.get('User-Agent') || 'unknown'
    );
    return {
      id: file._id.toString(),
      originalName: file.originalName,
      fileName: file.fileName,
      mimeType: file.mimeType,
      size: file.size,
      checksum: file.checksum || null,
      uploadedAt: file.createdAt,
      metadata: file.metadata || null,
      isStarred: file.isStarred || false,
      isTrashed: file.isTrashed || false,
      trashedAt: file.trashedAt || null,

      visibility: file.visibility || 'private',
      publicShareToken: file.publicShareToken || null,
    };
  }

  @Patch(':id/trash')
  @UseGuards(FileAccessGuard)
  @RequireFileAccess([AccessLevel.EDIT, AccessLevel.SHARE, AccessLevel.OWNER])
  async moveToTrash(
    @Param('id') fileId: string, 
    @CurrentUser() user: User,
    @Req() req: Request,
  ) {
    const file = await this.uploadService.moveToTrash(
      fileId, 
      user._id,
      req.ip || 'unknown',
      req.get('User-Agent') || 'unknown'
    );
    return {
      id: file._id.toString(),
      originalName: file.originalName,
      fileName: file.fileName,
      mimeType: file.mimeType,
      size: file.size,
      checksum: file.checksum || null,
      uploadedAt: file.createdAt,
      metadata: file.metadata || null,
      isStarred: file.isStarred || false,
      isTrashed: file.isTrashed || false,
      trashedAt: file.trashedAt || null,

      visibility: file.visibility || 'private',
      publicShareToken: file.publicShareToken || null,
    };
  }

  @Patch(':id/restore')
  @UseGuards(FileAccessGuard)
  @RequireFileAccess([AccessLevel.EDIT, AccessLevel.SHARE, AccessLevel.OWNER])
  async restoreFromTrash(
    @Param('id') fileId: string, 
    @CurrentUser() user: User,
    @Req() req: Request,
  ) {
    const file = await this.uploadService.restoreFromTrash(
      fileId, 
      user._id,
      req.ip || 'unknown',
      req.get('User-Agent') || 'unknown'
    );
    return {
      id: file._id.toString(),
      originalName: file.originalName,
      fileName: file.fileName,
      mimeType: file.mimeType,
      size: file.size,
      checksum: file.checksum || null,
      uploadedAt: file.createdAt,
      metadata: file.metadata || null,
      isStarred: file.isStarred || false,
      isTrashed: file.isTrashed || false,
      trashedAt: file.trashedAt || null,

      visibility: file.visibility || 'private',
      publicShareToken: file.publicShareToken || null,
    };
  }

  @Patch(':id/visibility')
  @UseGuards(FileAccessGuard)
  @RequireFileAccess([AccessLevel.OWNER])
  async updateFileVisibility(
    @Param('id') fileId: string,
    @CurrentUser() user: User,
    @Body(ValidationPipe) updateVisibilityDto: UpdateFileVisibilityDto,
    @Req() req: Request,
  ) {
    const updatedFile = await this.fileSharingService.updateFileVisibility(
      fileId,
      updateVisibilityDto,
      user._id.toString(),
      req.ip || 'unknown',
      req.get('User-Agent') || 'unknown'
    );

    return {
      id: updatedFile._id.toString(),
      originalName: updatedFile.originalName,
      visibility: updatedFile.visibility,
      publicShareToken: updatedFile.publicShareToken,
      publicShareUrl: updatedFile.visibility === FileVisibility.PUBLIC && updatedFile.publicShareToken 
        ? `/public/share/${updatedFile.publicShareToken}` 
        : null,
      message: `File visibility updated to ${updatedFile.visibility}`,
    };
  }

  @Get(':id/visibility')
  @UseGuards(FileAccessGuard)
  @RequireFileAccess([AccessLevel.VIEW, AccessLevel.DOWNLOAD, AccessLevel.EDIT, AccessLevel.SHARE, AccessLevel.OWNER])
  async getFileVisibility(
    @Param('id') fileId: string,
    @CurrentUser() user: User,
  ) {
    const file = await this.uploadService.getFileById(fileId, user._id);
    return {
      id: file._id.toString(),
      originalName: file.originalName,
      visibility: file.visibility || FileVisibility.PRIVATE,
      publicShareToken: file.publicShareToken,
      publicShareUrl: file.visibility === FileVisibility.PUBLIC && file.publicShareToken 
        ? `/public/share/${file.publicShareToken}` 
        : null,
    };
  }

  @Get(':id/metadata')
  @UseGuards(FileAccessGuard)
  @RequireFileAccess([AccessLevel.VIEW, AccessLevel.DOWNLOAD, AccessLevel.EDIT, AccessLevel.SHARE, AccessLevel.OWNER])
  async getFileMetadata(
    @Param('id') fileId: string,
    @CurrentUser() user: User,
  ) {
    const file = await this.uploadService.getFileById(fileId, user._id);
    return {
      id: file._id.toString(),
      originalName: file.originalName,
      bookMetadata: file.bookMetadata || {},
    };
  }

  @Put(':id/metadata')
  @UseGuards(FileAccessGuard)
  @RequireFileAccess([AccessLevel.EDIT, AccessLevel.SHARE, AccessLevel.OWNER])
  async updateFileMetadata(
    @Param('id') fileId: string,
    @CurrentUser() user: User,
    @Body(ValidationPipe) metadataDto: UpdateBookMetadataDto,
    @Req() req: Request,
  ) {
    const updatedFile = await this.uploadService.updateBookMetadata(
      fileId,
      user._id,
      metadataDto,
      req.ip || 'unknown',
      req.get('User-Agent') || 'unknown'
    );

    return {
      id: updatedFile._id.toString(),
      originalName: updatedFile.originalName,
      bookMetadata: updatedFile.bookMetadata,
      message: 'Book metadata updated successfully',
    };
  }

  @Delete('trash/empty')
  async emptyTrash(@CurrentUser() user: User, @Req() req: Request) {
    const deletedCount = await this.uploadService.emptyTrash(
      user._id,
      req.ip || 'unknown',
      req.get('User-Agent') || 'unknown'
    );
    return { 
      message: `${deletedCount} file${deletedCount === 1 ? '' : 's'} deleted permanently`,
      deletedCount 
    };
  }

  @Delete(':id')
  @UseGuards(FileAccessGuard)
  @RequireFileAccess([AccessLevel.OWNER])
  async deleteFile(@Param('id') fileId: string, @CurrentUser() user: User) {
    await this.uploadService.deleteFile(fileId, user._id);
    return { message: 'File deleted successfully' };
  }
}