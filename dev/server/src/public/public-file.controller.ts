import {
  Controller,
  Get,
  Param,
  Res,
  Header,
  NotFoundException,
} from '@nestjs/common';
import { Response } from 'express';
import { FileSharingService } from '../sharing/file-sharing.service';
import { AccessLevel } from '../schemas/file-permission.schema';
import * as path from 'path';
import * as fs from 'fs';

@Controller('public')
export class PublicFileController {
  constructor(private readonly fileSharingService: FileSharingService) {}

  @Get('share/:shareToken')
  async getPublicFileInfo(@Param('shareToken') shareToken: string) {
    // Check if user has permission to view public file
    const hasAccess = await this.fileSharingService.checkPublicFileAccess(
      shareToken,
      [AccessLevel.VIEW]
    );

    if (!hasAccess) {
      throw new NotFoundException('Public file not found or no longer available');
    }

    const file = await this.fileSharingService.getPublicFileByToken(shareToken);
    
    return {
      id: file._id.toString(),
      originalName: file.originalName,
      mimeType: file.mimeType,
      size: file.size,
      uploadedAt: file.createdAt,
      isPublic: true,
      shareToken,
    };
  }

  @Get('share/:shareToken/view')
  async viewPublicFile(
    @Param('shareToken') shareToken: string,
    @Res() res: Response,
  ) {
    // Check if user has permission to view public file
    const hasAccess = await this.fileSharingService.checkPublicFileAccess(
      shareToken,
      [AccessLevel.VIEW]
    );

    if (!hasAccess) {
      throw new NotFoundException('Public file not found or no longer available');
    }

    const file = await this.fileSharingService.getPublicFileByToken(shareToken);
    const absolutePath = path.resolve(file.filePath);

    // Check if file exists
    if (!fs.existsSync(absolutePath)) {
      throw new NotFoundException('File not found on server');
    }

    const stat = fs.statSync(absolutePath);
    const fileSize = stat.size;

    // Set headers for viewing
    res.setHeader('Content-Type', file.mimeType);
    res.setHeader('Content-Length', fileSize.toString());
    res.setHeader('Cache-Control', 'no-cache');
    res.setHeader('Content-Disposition', `inline; filename="${file.originalName}"`);

    // Send file for viewing
    res.status(200);
    const stream = fs.createReadStream(absolutePath);
    stream.pipe(res);
  }

  @Get('share/:shareToken/download')
  async downloadPublicFile(
    @Param('shareToken') shareToken: string,
    @Res() res: Response,
  ) {
    // Check if user has permission to download public file
    const hasAccess = await this.fileSharingService.checkPublicFileAccess(
      shareToken,
      [AccessLevel.DOWNLOAD]
    );

    if (!hasAccess) {
      throw new NotFoundException('Public file not found or download not allowed');
    }

    const file = await this.fileSharingService.getPublicFileByToken(shareToken);
    const absolutePath = path.resolve(file.filePath);

    // Check if file exists
    if (!fs.existsSync(absolutePath)) {
      throw new NotFoundException('File not found on server');
    }

    // Set headers for download
    res.setHeader('Content-Type', file.mimeType);
    res.setHeader('Content-Disposition', `attachment; filename="${file.originalName}"`);
    
    return res.sendFile(absolutePath);
  }

  @Get('share/:shareToken/stream')
  async streamPublicFile(
    @Param('shareToken') shareToken: string,
    @Res() res: Response,
  ) {
    // Check if user has permission to view public file (streaming is part of viewing)
    const hasAccess = await this.fileSharingService.checkPublicFileAccess(
      shareToken,
      [AccessLevel.VIEW]
    );

    if (!hasAccess) {
      throw new NotFoundException('Public file not found or streaming not allowed');
    }

    const file = await this.fileSharingService.getPublicFileByToken(shareToken);
    const absolutePath = path.resolve(file.filePath);
    
    // Check if file exists
    if (!fs.existsSync(absolutePath)) {
      throw new NotFoundException('File not found on server');
    }

    const stat = fs.statSync(absolutePath);
    const fileSize = stat.size;

    // Set common headers
    res.setHeader('Content-Type', file.mimeType);
    res.setHeader('Accept-Ranges', 'bytes');
    res.setHeader('Content-Length', fileSize.toString());
    res.setHeader('Cache-Control', 'no-cache');

    // Handle range requests for streaming
    const range = res.req.headers.range;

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
}