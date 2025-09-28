import { Injectable, BadRequestException } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model, Types } from 'mongoose';
import { User, UserDocument } from '../schemas/user.schema';
import { FileEntity, FileDocument } from '../schemas/file.schema';

@Injectable()
export class StorageService {
  constructor(
    @InjectModel(User.name) private userModel: Model<UserDocument>,
    @InjectModel(FileEntity.name) private fileModel: Model<FileDocument>,
  ) {}

  async getUserStorageInfo(userId: string | Types.ObjectId): Promise<{
    storageUsed: number;
    storageLimit: number;
    storageAvailable: number;
    usagePercentage: number;
    formattedUsed: string;
    formattedLimit: string;
    formattedAvailable: string;
  }> {
    const user = await this.userModel.findById(userId);
    if (!user) {
      throw new BadRequestException('User not found');
    }

    // Calculate actual storage used from non-trashed files
    const actualUsed = await this.calculateActualStorageUsed(userId);
    
    // Update user's storage if it's different
    if (user.storageUsed !== actualUsed) {
      await this.userModel.findByIdAndUpdate(userId, { storageUsed: actualUsed });
      user.storageUsed = actualUsed;
    }

    const storageAvailable = Math.max(0, user.storageLimit - user.storageUsed);
    const usagePercentage = (user.storageUsed / user.storageLimit) * 100;

    return {
      storageUsed: user.storageUsed,
      storageLimit: user.storageLimit,
      storageAvailable,
      usagePercentage: Math.round(usagePercentage * 100) / 100,
      formattedUsed: this.formatBytes(user.storageUsed),
      formattedLimit: this.formatBytes(user.storageLimit),
      formattedAvailable: this.formatBytes(storageAvailable),
    };
  }

  async calculateActualStorageUsed(userId: string | Types.ObjectId): Promise<number> {
    const files = await this.fileModel.find({
      userId,
      isTrashed: false,
    }).select('size');

    return files.reduce((total, file) => total + (file.size || 0), 0);
  }

  async checkStorageAvailable(userId: string | Types.ObjectId, requiredBytes: number): Promise<boolean> {
    const storageInfo = await this.getUserStorageInfo(userId);
    return storageInfo.storageAvailable >= requiredBytes;
  }

  async validateStorageForUpload(userId: string | Types.ObjectId, fileSize: number): Promise<void> {
    const hasSpace = await this.checkStorageAvailable(userId, fileSize);
    
    if (!hasSpace) {
      const storageInfo = await this.getUserStorageInfo(userId);
      throw new BadRequestException(
        `Insufficient storage space. Required: ${this.formatBytes(fileSize)}, Available: ${storageInfo.formattedAvailable}`
      );
    }
  }

  async updateStorageUsed(userId: string | Types.ObjectId, bytesToAdd: number): Promise<void> {
    await this.userModel.findByIdAndUpdate(
      userId,
      { $inc: { storageUsed: bytesToAdd } }
    );
  }

  async recalculateUserStorage(userId: string | Types.ObjectId): Promise<void> {
    const actualUsed = await this.calculateActualStorageUsed(userId);
    await this.userModel.findByIdAndUpdate(userId, { storageUsed: actualUsed });
  }

  formatBytes(bytes: number): string {
    if (bytes === 0) return '0 Bytes';

    const k = 1024;
    const sizes = ['Bytes', 'KB', 'MB', 'GB', 'TB'];
    const i = Math.floor(Math.log(bytes) / Math.log(k));

    return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
  }

  formatBytesToGB(bytes: number): string {
    return (bytes / (1024 ** 3)).toFixed(2) + ' GB';
  }

  async getStorageStatistics(): Promise<{
    totalUsers: number;
    totalStorageUsed: number;
    averageStoragePerUser: number;
    formattedTotalUsed: string;
    formattedAveragePerUser: string;
  }> {
    const users = await this.userModel.find().select('storageUsed');
    const totalUsers = users.length;
    const totalStorageUsed = users.reduce((total, user) => total + (user.storageUsed || 0), 0);
    const averageStoragePerUser = totalUsers > 0 ? totalStorageUsed / totalUsers : 0;

    return {
      totalUsers,
      totalStorageUsed,
      averageStoragePerUser,
      formattedTotalUsed: this.formatBytes(totalStorageUsed),
      formattedAveragePerUser: this.formatBytes(averageStoragePerUser),
    };
  }
}