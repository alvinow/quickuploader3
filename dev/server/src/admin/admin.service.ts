import { Injectable, NotFoundException, ConflictException } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';
import * as bcrypt from 'bcryptjs';
import { User, UserDocument, UserRole, UserStatus } from '../schemas/user.schema';
import { FileEntity, FileDocument } from '../schemas/file.schema';
import { CreateUserDto, UpdateUserDto, UserResponseDto, UsersListDto, FileMetadataUpdateDto } from './dto/admin.dto';

@Injectable()
export class AdminService {
  constructor(
    @InjectModel(User.name) private userModel: Model<UserDocument>,
    @InjectModel(FileEntity.name) private fileModel: Model<FileDocument>,
  ) {}

  // User Management Methods
  async createUser(createUserDto: CreateUserDto): Promise<UserResponseDto> {
    const { email, password, ...userData } = createUserDto;

    // Check if user already exists
    const existingUser = await this.userModel.findOne({ email });
    if (existingUser) {
      throw new ConflictException('User with this email already exists');
    }

    const hashedPassword = await bcrypt.hash(password, 12);

    const user = new this.userModel({
      email,
      password: hashedPassword,
      role: userData.role || UserRole.USER,
      status: userData.status || UserStatus.ACTIVE,
      firstName: userData.firstName,
      lastName: userData.lastName,
      storageLimit: userData.storageLimit || 10737418240, // 10GB default
    });

    await user.save();
    return this.toUserResponse(user);
  }

  async getAllUsers(page: number = 1, limit: number = 10, search?: string): Promise<UsersListDto> {
    const skip = (page - 1) * limit;

    const query = search
      ? {
          $or: [
            { email: { $regex: search, $options: 'i' } },
            { firstName: { $regex: search, $options: 'i' } },
            { lastName: { $regex: search, $options: 'i' } },
          ],
        }
      : {};

    const [users, total] = await Promise.all([
      this.userModel.find(query).select('-password').skip(skip).limit(limit).sort({ createdAt: -1 }),
      this.userModel.countDocuments(query),
    ]);

    return {
      users: users.map(user => this.toUserResponse(user)),
      total,
      page,
      limit,
      totalPages: Math.ceil(total / limit),
    };
  }

  async getUserById(id: string): Promise<UserResponseDto> {
    const user = await this.userModel.findById(id).select('-password');
    if (!user) {
      throw new NotFoundException('User not found');
    }
    return this.toUserResponse(user);
  }

  async updateUser(id: string, updateUserDto: UpdateUserDto): Promise<UserResponseDto> {
    const updateData: any = { ...updateUserDto };

    // Hash password if provided
    if (updateData.password) {
      updateData.password = await bcrypt.hash(updateData.password, 12);
    }

    // Check email uniqueness if email is being updated
    if (updateData.email) {
      const existingUser = await this.userModel.findOne({
        email: updateData.email,
        _id: { $ne: id }
      });
      if (existingUser) {
        throw new ConflictException('Email already exists');
      }
    }

    const user = await this.userModel.findByIdAndUpdate(
      id,
      updateData,
      { new: true }
    ).select('-password');

    if (!user) {
      throw new NotFoundException('User not found');
    }

    return this.toUserResponse(user);
  }

  async toggleUserStatus(id: string): Promise<UserResponseDto> {
    const user = await this.userModel.findById(id);
    if (!user) {
      throw new NotFoundException('User not found');
    }

    user.status = user.status === UserStatus.ACTIVE ? UserStatus.DISABLED : UserStatus.ACTIVE;
    await user.save();

    return this.toUserResponse(user);
  }

  async deleteUser(id: string): Promise<{ message: string }> {
    const user = await this.userModel.findById(id);
    if (!user) {
      throw new NotFoundException('User not found');
    }

    // Delete all user's files
    await this.fileModel.deleteMany({ userId: id });

    // Delete user
    await this.userModel.findByIdAndDelete(id);

    return { message: 'User and all associated files deleted successfully' };
  }

  // File Management Methods
  async getAllFiles(page: number = 1, limit: number = 10, search?: string) {
    const skip = (page - 1) * limit;

    const query = search
      ? {
          $or: [
            { originalName: { $regex: search, $options: 'i' } },
            { fileName: { $regex: search, $options: 'i' } },
            { 'metadata.title': { $regex: search, $options: 'i' } },
          ]
        }
      : {};

    const [files, total] = await Promise.all([
      this.fileModel.find(query)
        .populate('userId', 'email firstName lastName')
        .skip(skip)
        .limit(limit)
        .sort({ createdAt: -1 }),
      this.fileModel.countDocuments(query),
    ]);

    return {
      files,
      total,
      page,
      limit,
      totalPages: Math.ceil(total / limit),
    };
  }

  async getFileById(id: string) {
    const file = await this.fileModel.findById(id).populate('userId', 'email firstName lastName');
    if (!file) {
      throw new NotFoundException('File not found');
    }
    return file;
  }

  async updateFileMetadata(id: string, updateData: FileMetadataUpdateDto) {
    const file = await this.fileModel.findByIdAndUpdate(
      id,
      updateData,
      { new: true }
    ).populate('userId', 'email firstName lastName');

    if (!file) {
      throw new NotFoundException('File not found');
    }

    return file;
  }

  async deleteFile(id: string): Promise<{ message: string }> {
    const file = await this.fileModel.findByIdAndDelete(id);
    if (!file) {
      throw new NotFoundException('File not found');
    }

    // TODO: Delete actual file from storage
    // This would depend on your file storage implementation

    return { message: 'File deleted successfully' };
  }

  // Admin File Operations
  async renameFile(id: string, newName: string) {
    const file = await this.fileModel.findByIdAndUpdate(
      id,
      { originalName: newName },
      { new: true }
    ).populate('userId', 'email firstName lastName');

    if (!file) {
      throw new NotFoundException('File not found');
    }

    return file;
  }

  async toggleFileStar(id: string) {
    const file = await this.fileModel.findById(id);
    if (!file) {
      throw new NotFoundException('File not found');
    }

    file.isStarred = !file.isStarred;
    await file.save();

    return await this.fileModel.findById(id).populate('userId', 'email firstName lastName');
  }

  async moveFileToTrash(id: string) {
    const file = await this.fileModel.findByIdAndUpdate(
      id,
      {
        isTrashed: true,
        trashedAt: new Date()
      },
      { new: true }
    ).populate('userId', 'email firstName lastName');

    if (!file) {
      throw new NotFoundException('File not found');
    }

    return file;
  }

  async restoreFileFromTrash(id: string) {
    const file = await this.fileModel.findByIdAndUpdate(
      id,
      {
        isTrashed: false,
        $unset: { trashedAt: 1 }
      },
      { new: true }
    ).populate('userId', 'email firstName lastName');

    if (!file) {
      throw new NotFoundException('File not found');
    }

    return file;
  }

  async changeFileVisibility(id: string, visibility: 'public' | 'private') {
    const updateData: any = { visibility };

    if (visibility === 'public') {
      // Generate public share token if making public
      const crypto = require('crypto');
      updateData.publicShareToken = crypto.randomBytes(32).toString('hex');
    } else {
      // Remove public share token if making private
      updateData.publicShareToken = null;
    }

    const file = await this.fileModel.findByIdAndUpdate(
      id,
      updateData,
      { new: true }
    ).populate('userId', 'email firstName lastName');

    if (!file) {
      throw new NotFoundException('File not found');
    }

    return file;
  }

  async emptyTrash(): Promise<{ message: string; deletedCount: number }> {
    const trashedFiles = await this.fileModel.find({ isTrashed: true });
    const deletedCount = await this.fileModel.deleteMany({ isTrashed: true });

    // TODO: Delete actual files from storage
    // This would depend on your file storage implementation

    return {
      message: 'Trash emptied successfully',
      deletedCount: deletedCount.deletedCount || 0
    };
  }

  async getUserStats() {
    const [
      totalUsers,
      activeUsers,
      adminUsers,
      disabledUsers,
      totalFiles,
      totalStorageUsed
    ] = await Promise.all([
      this.userModel.countDocuments(),
      this.userModel.countDocuments({ status: UserStatus.ACTIVE }),
      this.userModel.countDocuments({ role: UserRole.ADMIN }),
      this.userModel.countDocuments({ status: UserStatus.DISABLED }),
      this.fileModel.countDocuments(),
      this.userModel.aggregate([
        { $group: { _id: null, total: { $sum: '$storageUsed' } } }
      ])
    ]);

    return {
      users: {
        total: totalUsers,
        active: activeUsers,
        admins: adminUsers,
        disabled: disabledUsers,
      },
      files: {
        total: totalFiles,
        totalStorageUsed: totalStorageUsed[0]?.total || 0,
      }
    };
  }

  async recalculateUserStorage(userId: string): Promise<{ message: string; storageUsed: number }> {
    const user = await this.userModel.findById(userId);
    if (!user) {
      throw new NotFoundException('User not found');
    }

    // Calculate actual storage used from non-trashed files
    const storageResult = await this.fileModel.aggregate([
      {
        $match: {
          userId: user._id,
          isTrashed: false
        }
      },
      {
        $group: {
          _id: null,
          totalSize: { $sum: '$size' }
        }
      }
    ]);

    const actualStorageUsed = storageResult[0]?.totalSize || 0;

    // Update user's storage
    user.storageUsed = actualStorageUsed;
    await user.save();

    return {
      message: 'Storage recalculated successfully',
      storageUsed: actualStorageUsed,
    };
  }

  // Helper method to convert user document to response DTO
  private toUserResponse(user: UserDocument): UserResponseDto {
    return {
      id: user._id.toString(),
      email: user.email,
      firstName: user.firstName,
      lastName: user.lastName,
      role: user.role,
      status: user.status,
      storageUsed: user.storageUsed,
      storageLimit: user.storageLimit,
      createdAt: user.createdAt,
      updatedAt: user.updatedAt,
    };
  }
}