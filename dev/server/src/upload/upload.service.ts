import { Injectable, BadRequestException, NotFoundException, Inject, forwardRef } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';
import { ConfigService } from '@nestjs/config';
import * as crypto from 'crypto';
import * as fs from 'fs';
import * as path from 'path';
import { FileEntity, FileDocument } from '../schemas/file.schema';
import { User } from '../schemas/user.schema';
import { UploadResponseDto, FileUploadDto } from './dto/upload.dto';
import { UpdateBookMetadataDto } from '../dto/book-metadata.dto';
import { FileSharingService } from '../sharing/file-sharing.service';
import { AccessAction } from '../schemas/file-access-log.schema';
import { StorageService } from '../storage/storage.service';

@Injectable()
export class UploadService {
  private readonly uploadDir: string;

  constructor(
    @InjectModel(FileEntity.name) private fileModel: Model<FileDocument>,
    private configService: ConfigService,
    @Inject(forwardRef(() => FileSharingService))
    private fileSharingService: FileSharingService,
    private storageService: StorageService,
  ) {
    this.uploadDir = this.configService.get('upload.destination');
    this.ensureUploadDir();
  }

  async uploadFile(
    file: Express.Multer.File,
    user: User,
    uploadDto: FileUploadDto,
  ): Promise<UploadResponseDto> {
    if (!file) {
      throw new BadRequestException('No file provided');
    }

    this.validateFile(file);

    // Validate storage before proceeding with upload
    await this.storageService.validateStorageForUpload(user._id, file.size);

    const checksum = await this.calculateChecksum(file.path);
    const fileName = this.generateFileName(file.originalname);
    const finalPath = path.join(this.uploadDir, fileName);

    await fs.promises.rename(file.path, finalPath);

    const fileEntity = new this.fileModel({
      userId: user._id,
      originalName: uploadDto.originalFileName || file.originalname,
      fileName,
      filePath: finalPath,
      mimeType: file.mimetype,
      size: file.size,
      checksum,
      metadata: uploadDto.metadata || {},
    });

    await fileEntity.save();

    // Update user's storage usage
    await this.storageService.updateStorageUsed(user._id, file.size);

    return {
      id: fileEntity._id.toString(),
      originalName: fileEntity.originalName,
      fileName: fileEntity.fileName,
      mimeType: fileEntity.mimeType,
      size: fileEntity.size,
      checksum: fileEntity.checksum,
      uploadedAt: fileEntity.createdAt,
    };
  }

  async getFileById(fileId: string, userId: any): Promise<FileDocument> {
    const file = await this.fileModel.findOne({
      _id: fileId,
      userId,
    });

    if (!file) {
      throw new NotFoundException('File not found');
    }

    return file;
  }

  async getUserFiles(userId: any): Promise<FileDocument[]> {
    return this.fileModel.find({ userId, isTrashed: false }).sort({ createdAt: -1 });
  }

  async getStarredFiles(userId: any): Promise<FileDocument[]> {
    return this.fileModel.find({ userId, isStarred: true, isTrashed: false }).sort({ createdAt: -1 });
  }

  async getTrashedFiles(userId: any): Promise<FileDocument[]> {
    return this.fileModel.find({ userId, isTrashed: true }).sort({ trashedAt: -1 });
  }

  async downloadFile(
    fileId: string, 
    userId: any, 
    ipAddress: string = 'unknown', 
    userAgent: string = 'unknown'
  ): Promise<{ filePath: string; originalName: string; mimeType: string }> {
    const file = await this.getFileById(fileId, userId);
    
    if (!fs.existsSync(file.filePath)) {
      throw new NotFoundException('File not found on disk');
    }

    // Log the download action
    await this.fileSharingService.logFileAccess({
      fileId,
      userId,
      action: AccessAction.DOWNLOAD,
      ipAddress,
      userAgent,
    });

    return {
      filePath: file.filePath,
      originalName: file.originalName,
      mimeType: file.mimeType,
    };
  }

  async renameFile(
    fileId: string, 
    userId: any, 
    newName: string,
    ipAddress: string = 'unknown',
    userAgent: string = 'unknown'
  ): Promise<FileDocument> {
    const file = await this.getFileById(fileId, userId);
    
    if (!newName || newName.trim().length === 0) {
      throw new BadRequestException('New name cannot be empty');
    }

    const oldName = file.originalName;
    file.originalName = newName.trim();
    await file.save();
    
    // Log the rename action
    await this.fileSharingService.logFileAccess({
      fileId,
      userId,
      action: AccessAction.RENAME,
      ipAddress,
      userAgent,
      oldValue: oldName,
      newValue: newName.trim(),
    });
    
    return file;
  }

  async toggleStarred(
    fileId: string, 
    userId: any,
    ipAddress: string = 'unknown',
    userAgent: string = 'unknown'
  ): Promise<FileDocument> {
    const file = await this.getFileById(fileId, userId);
    
    file.isStarred = !file.isStarred;
    await file.save();
    
    // Log the star/unstar action
    await this.fileSharingService.logFileAccess({
      fileId,
      userId,
      action: file.isStarred ? AccessAction.STAR : AccessAction.UNSTAR,
      ipAddress,
      userAgent,
    });
    
    return file;
  }

  async moveToTrash(
    fileId: string, 
    userId: any,
    ipAddress: string = 'unknown',
    userAgent: string = 'unknown'
  ): Promise<FileDocument> {
    const file = await this.getFileById(fileId, userId);
    
    file.isTrashed = true;
    file.trashedAt = new Date();
    await file.save();
    
    // Log the delete action
    await this.fileSharingService.logFileAccess({
      fileId,
      userId,
      action: AccessAction.DELETE,
      ipAddress,
      userAgent,
    });
    
    return file;
  }

  async restoreFromTrash(
    fileId: string, 
    userId: any,
    ipAddress: string = 'unknown',
    userAgent: string = 'unknown'
  ): Promise<FileDocument> {
    const file = await this.fileModel.findOne({
      _id: fileId,
      userId,
      isTrashed: true,
    });

    if (!file) {
      throw new NotFoundException('File not found in trash');
    }

    file.isTrashed = false;
    file.trashedAt = undefined;
    await file.save();
    
    // Log the restore action
    await this.fileSharingService.logFileAccess({
      fileId,
      userId,
      action: AccessAction.RESTORE,
      ipAddress,
      userAgent,
    });
    
    return file;
  }

  async deleteFile(fileId: string, userId: any): Promise<void> {
    const file = await this.fileModel.findOne({
      _id: fileId,
      userId,
    });

    if (!file) {
      throw new NotFoundException('File not found');
    }

    try {
      await fs.promises.unlink(file.filePath);
    } catch (error) {
      console.warn(`Could not delete file from disk: ${error.message}`);
    }

    await this.fileModel.deleteOne({ _id: fileId });
  }

  async emptyTrash(userId: any, ipAddress: string, userAgent: string): Promise<number> {
    // Get all trashed files for the user
    const trashedFiles = await this.fileModel.find({
      userId,
      isTrashed: true,
    });

    let deletedCount = 0;

    // Delete each file from disk and database
    for (const file of trashedFiles) {
      try {
        // Delete physical file
        await fs.promises.unlink(file.filePath);
      } catch (error) {
        console.warn(`Could not delete file from disk: ${error.message}`);
      }

      // Log the permanent deletion action
      try {
        await this.fileSharingService.logFileAccess({
          fileId: file._id.toString(),
          userId,
          action: AccessAction.DELETE,
          ipAddress,
          userAgent,
          metadata: { action: 'empty_trash' },
        });
      } catch (error) {
        console.warn(`Could not log file access: ${error.message}`);
      }

      deletedCount++;
    }

    // Remove all trashed files from database
    await this.fileModel.deleteMany({
      userId,
      isTrashed: true,
    });

    return deletedCount;
  }

  async updateBookMetadata(
    fileId: string,
    userId: any,
    metadataDto: UpdateBookMetadataDto,
    ipAddress: string = 'unknown',
    userAgent: string = 'unknown'
  ): Promise<FileDocument> {
    const file = await this.getFileById(fileId, userId);
    
    // Update the bookMetadata field
    file.bookMetadata = {
      ...file.bookMetadata,
      ...metadataDto,
      lastModified: new Date(),
    };
    
    await file.save();
    
    // Log the metadata update action
    await this.fileSharingService.logFileAccess({
      fileId,
      userId,
      action: AccessAction.METADATA_UPDATE,
      ipAddress,
      userAgent,
      metadata: { updatedFields: Object.keys(metadataDto) },
    });
    
    return file;
  }

  private validateFile(file: Express.Multer.File): void {
    const allowedTypes = this.configService.get('upload.allowedTypes');
    
    if (!allowedTypes.includes(file.mimetype)) {
      throw new BadRequestException(
        `File type ${file.mimetype} not allowed. Allowed types: ${allowedTypes.join(', ')}`,
      );
    }

    // Get type-specific size limit
    const maxSize = this.getMaxSizeForFileType(file.mimetype);

    if (file.size > maxSize) {
      throw new BadRequestException(
        `File size ${this.formatFileSize(file.size)} exceeds maximum allowed size of ${this.formatFileSize(maxSize)} for ${this.getFileTypeCategory(file.mimetype)} files`,
      );
    }
  }

  private async calculateChecksum(filePath: string): Promise<string> {
    const hash = crypto.createHash('sha256');
    const stream = fs.createReadStream(filePath);

    return new Promise((resolve, reject) => {
      stream.on('data', (data) => hash.update(data));
      stream.on('end', () => resolve(hash.digest('hex')));
      stream.on('error', reject);
    });
  }

  private generateFileName(originalName: string): string {
    const ext = path.extname(originalName);
    const timestamp = Date.now();
    const randomBytes = crypto.randomBytes(8).toString('hex');
    return `${timestamp}-${randomBytes}${ext}`;
  }

  private parseFileSize(size: string): number {
    const units = { B: 1, KB: 1024, MB: 1024 ** 2, GB: 1024 ** 3 };
    const match = size.match(/^(\d+(?:\.\d+)?)\s*(B|KB|MB|GB)$/i);
    
    if (!match) {
      throw new Error(`Invalid file size format: ${size}`);
    }
    
    const value = parseFloat(match[1]);
    const unit = match[2].toUpperCase() as keyof typeof units;
    
    return Math.floor(value * units[unit]);
  }

  private getFileTypeCategory(mimeType: string): string {
    if (mimeType.startsWith('image/')) {
      return 'image';
    } else if (mimeType.startsWith('video/')) {
      return 'video';
    } else if (mimeType === 'application/pdf' || mimeType.startsWith('text/') || 
               mimeType === 'application/msword' || 
               mimeType === 'application/vnd.openxmlformats-officedocument.wordprocessingml.document' ||
               mimeType === 'application/vnd.ms-excel' ||
               mimeType === 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet') {
      return 'document';
    } else {
      return 'default';
    }
  }

  private getMaxSizeForFileType(mimeType: string): number {
    const category = this.getFileTypeCategory(mimeType);
    const typeLimits = this.configService.get('upload.typeLimits');
    const sizeString = typeLimits[category] || typeLimits.default;
    return this.parseFileSize(sizeString);
  }

  private formatFileSize(bytes: number): string {
    if (bytes === 0) return '0 B';
    
    const k = 1024;
    const sizes = ['B', 'KB', 'MB', 'GB', 'TB'];
    const i = Math.floor(Math.log(bytes) / Math.log(k));
    
    return `${parseFloat((bytes / Math.pow(k, i)).toFixed(2))} ${sizes[i]}`;
  }

  private ensureUploadDir(): void {
    if (!fs.existsSync(this.uploadDir)) {
      fs.mkdirSync(this.uploadDir, { recursive: true });
    }
  }
}