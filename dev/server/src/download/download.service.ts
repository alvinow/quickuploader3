import { Injectable, NotFoundException, ForbiddenException } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';
import { Response } from 'express';
import * as fs from 'fs';
import * as path from 'path';
import { FileEntity, FileDocument } from '../schemas/file.schema';

@Injectable()
export class DownloadService {
  constructor(
    @InjectModel(FileEntity.name) private fileModel: Model<FileDocument>,
  ) {}

  async downloadFile(fileId: string, userId: string, res: Response): Promise<void> {
    const file = await this.fileModel.findById(fileId);

    if (!file) {
      throw new NotFoundException('File not found');
    }

    if (file.userId.toString() !== userId) {
      throw new ForbiddenException('Access denied to this file');
    }

    if (!fs.existsSync(file.filePath)) {
      throw new NotFoundException('File not found on disk');
    }

    const stat = fs.statSync(file.filePath);

    res.setHeader('Content-Type', file.mimeType);
    res.setHeader('Content-Length', stat.size);
    res.setHeader('Content-Disposition', `attachment; filename="${file.originalName}"`);

    const fileStream = fs.createReadStream(file.filePath);
    fileStream.pipe(res);
  }

  async streamFile(fileId: string, userId: string, res: Response, range?: string): Promise<void> {
    const file = await this.fileModel.findById(fileId);

    if (!file) {
      throw new NotFoundException('File not found');
    }

    if (file.userId.toString() !== userId) {
      throw new ForbiddenException('Access denied to this file');
    }

    if (!fs.existsSync(file.filePath)) {
      throw new NotFoundException('File not found on disk');
    }

    const stat = fs.statSync(file.filePath);
    const fileSize = stat.size;

    if (range) {
      const parts = range.replace(/bytes=/, '').split('-');
      const start = parseInt(parts[0], 10);
      const end = parts[1] ? parseInt(parts[1], 10) : fileSize - 1;
      const chunkSize = (end - start) + 1;

      res.status(206);
      res.setHeader('Content-Range', `bytes ${start}-${end}/${fileSize}`);
      res.setHeader('Accept-Ranges', 'bytes');
      res.setHeader('Content-Length', chunkSize);
      res.setHeader('Content-Type', file.mimeType);

      const fileStream = fs.createReadStream(file.filePath, { start, end });
      fileStream.pipe(res);
    } else {
      res.setHeader('Content-Length', fileSize);
      res.setHeader('Content-Type', file.mimeType);
      res.setHeader('Accept-Ranges', 'bytes');

      const fileStream = fs.createReadStream(file.filePath);
      fileStream.pipe(res);
    }
  }

  async previewFile(fileId: string, userId: string, res: Response): Promise<void> {
    const file = await this.fileModel.findById(fileId);

    if (!file) {
      throw new NotFoundException('File not found');
    }

    if (file.userId.toString() !== userId) {
      throw new ForbiddenException('Access denied to this file');
    }

    if (!fs.existsSync(file.filePath)) {
      throw new NotFoundException('File not found on disk');
    }

    // Check if file type supports preview
    const supportedPreviewTypes = [
      'image/jpeg', 'image/jpg', 'image/png', 'image/gif', 'image/webp', 'image/svg+xml',
      'video/mp4', 'video/webm', 'video/ogg',
      'application/pdf',
      'text/plain', 'text/html', 'text/css', 'text/javascript',
      'application/json'
    ];

    if (!supportedPreviewTypes.includes(file.mimeType)) {
      throw new ForbiddenException('File type does not support preview');
    }

    const stat = fs.statSync(file.filePath);

    res.setHeader('Content-Type', file.mimeType);
    res.setHeader('Content-Length', stat.size);
    res.setHeader('Content-Disposition', `inline; filename="${file.originalName}"`);
    res.setHeader('Cache-Control', 'public, max-age=3600'); // Cache for 1 hour
    
    const fileStream = fs.createReadStream(file.filePath);
    fileStream.pipe(res);
  }

  async getFileInfo(fileId: string, userId: string): Promise<any> {
    const file = await this.fileModel.findById(fileId);

    if (!file) {
      throw new NotFoundException('File not found');
    }

    if (file.userId.toString() !== userId) {
      throw new ForbiddenException('Access denied to this file');
    }

    return {
      id: file._id.toString(),
      originalName: file.originalName,
      fileName: file.fileName,
      mimeType: file.mimeType,
      size: file.size,
      checksum: file.checksum,
      uploadedAt: file.createdAt,
      metadata: file.metadata,
    };
  }
}