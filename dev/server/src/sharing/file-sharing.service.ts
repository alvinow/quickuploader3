import { Injectable, NotFoundException, ForbiddenException, ConflictException } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model, Types } from 'mongoose';
import { FileEntity, FileDocument, FileVisibility } from '../schemas/file.schema';
import { FilePermission, FilePermissionDocument, AccessLevel } from '../schemas/file-permission.schema';
import { FileAccessLog, FileAccessLogDocument, AccessAction } from '../schemas/file-access-log.schema';
import { User, UserDocument } from '../schemas/user.schema';
import { ShareFileDto, BulkShareFileDto, UpdateFileVisibilityDto, UpdatePermissionDto, FileAccessLogQueryDto } from '../dto/file-sharing.dto';
import { PermissionUtils } from './permission-utils';
import { randomBytes } from 'crypto';

@Injectable()
export class FileSharingService {
  constructor(
    @InjectModel(FileEntity.name) private fileModel: Model<FileDocument>,
    @InjectModel(FilePermission.name) private permissionModel: Model<FilePermissionDocument>,
    @InjectModel(FileAccessLog.name) private accessLogModel: Model<FileAccessLogDocument>,
    @InjectModel(User.name) private userModel: Model<UserDocument>,
  ) {}

  async shareFile(
    fileId: string,
    shareData: ShareFileDto,
    grantedByUserId: string,
    ipAddress: string,
    userAgent: string,
  ) {
    // Check if file exists and user has permission to share
    const file = await this.fileModel.findById(fileId);
    if (!file) {
      throw new NotFoundException('File not found');
    }

    const canShare = await this.checkPermission(fileId, grantedByUserId, [AccessLevel.SHARE, AccessLevel.OWNER]);
    if (!canShare) {
      throw new ForbiddenException('You do not have permission to share this file');
    }

    // Find target user
    const targetUser = await this.userModel.findOne({ email: shareData.userEmail });
    if (!targetUser) {
      throw new NotFoundException('User not found');
    }

    // Check if permission already exists
    const existingPermission = await this.permissionModel.findOne({
      fileId,
      userId: targetUser._id,
      isActive: true,
    });

    if (existingPermission) {
      throw new ConflictException('User already has access to this file');
    }

    // Create new permission
    const permission = new this.permissionModel({
      fileId,
      userId: targetUser._id,
      grantedBy: grantedByUserId,
      accessLevel: shareData.accessLevel,
      expiresAt: shareData.expiresAt,
    });

    await permission.save();

    // Log the action
    await this.logFileAccess({
      fileId,
      userId: grantedByUserId,
      action: AccessAction.PERMISSION_GRANTED,
      ipAddress,
      userAgent,
      targetUserId: targetUser._id.toString(),
      metadata: {
        accessLevel: shareData.accessLevel,
        expiresAt: shareData.expiresAt,
      },
    });

    return permission;
  }

  async bulkShareFile(
    fileId: string,
    bulkShareData: BulkShareFileDto,
    grantedByUserId: string,
    ipAddress: string,
    userAgent: string,
  ) {
    const results = [];
    const errors = [];

    for (const shareData of bulkShareData.shares) {
      try {
        const permission = await this.shareFile(fileId, shareData, grantedByUserId, ipAddress, userAgent);
        results.push({ success: true, userEmail: shareData.userEmail, permission });
      } catch (error) {
        errors.push({ success: false, userEmail: shareData.userEmail, error: error.message });
      }
    }

    return { results, errors };
  }


  async updatePermission(
    fileId: string,
    targetUserId: string,
    updateData: UpdatePermissionDto,
    updatedByUserId: string,
    ipAddress: string,
    userAgent: string,
  ) {
    // Check if user has permission to update permissions
    const canShare = await this.checkPermission(fileId, updatedByUserId, [AccessLevel.SHARE, AccessLevel.OWNER]);
    if (!canShare) {
      throw new ForbiddenException('You do not have permission to update permissions for this file');
    }

    const permission = await this.permissionModel.findOneAndUpdate(
      { fileId, userId: targetUserId, isActive: true },
      { 
        accessLevel: updateData.accessLevel,
        expiresAt: updateData.expiresAt,
      },
      { new: true }
    );

    if (!permission) {
      throw new NotFoundException('Permission not found');
    }

    // Log the action
    await this.logFileAccess({
      fileId,
      userId: updatedByUserId,
      action: AccessAction.PERMISSION_GRANTED,
      ipAddress,
      userAgent,
      targetUserId,
      metadata: {
        action: 'permission_update',
        accessLevel: updateData.accessLevel,
        expiresAt: updateData.expiresAt,
      },
    });

    return permission;
  }

  async revokePermission(
    fileId: string,
    targetUserId: string,
    revokedByUserId: string,
    ipAddress: string,
    userAgent: string,
  ) {
    // Check if user has permission to revoke permissions
    const canShare = await this.checkPermission(fileId, revokedByUserId, [AccessLevel.SHARE, AccessLevel.OWNER]);
    if (!canShare) {
      throw new ForbiddenException('You do not have permission to revoke permissions for this file');
    }

    const permission = await this.permissionModel.findOneAndUpdate(
      { fileId, userId: targetUserId, isActive: true },
      { 
        isActive: false,
        revokedAt: new Date(),
        revokedBy: revokedByUserId,
      },
      { new: true }
    );

    if (!permission) {
      throw new NotFoundException('Permission not found');
    }

    // Log the action
    await this.logFileAccess({
      fileId,
      userId: revokedByUserId,
      action: AccessAction.PERMISSION_REVOKED,
      ipAddress,
      userAgent,
      targetUserId,
    });

    return permission;
  }

  async getFilePermissions(fileId: string, userId: string) {
    // Check if user has permission to view permissions
    const canView = await this.checkPermission(fileId, userId, [AccessLevel.EDIT, AccessLevel.SHARE, AccessLevel.OWNER]);
    if (!canView) {
      throw new ForbiddenException('You do not have permission to view permissions for this file');
    }

    const permissions = await this.permissionModel
      .find({ fileId, isActive: true })
      .populate('userId', 'email name')
      .populate('grantedBy', 'email name')
      .sort({ grantedAt: -1 });

    return permissions;
  }

  async getFileAccessLogs(fileId: string, userId: string, query: FileAccessLogQueryDto) {
    // Check if user has permission to view access logs
    const canView = await this.checkPermission(fileId, userId, [AccessLevel.EDIT, AccessLevel.SHARE, AccessLevel.OWNER]);
    if (!canView) {
      throw new ForbiddenException('You do not have permission to view access logs for this file');
    }

    const filter: any = { fileId };
    
    if (query.action) {
      filter.action = query.action;
    }
    
    if (query.userId) {
      filter.userId = query.userId;
    }
    
    if (query.startDate || query.endDate) {
      filter.timestamp = {};
      if (query.startDate) {
        filter.timestamp.$gte = new Date(query.startDate);
      }
      if (query.endDate) {
        filter.timestamp.$lte = new Date(query.endDate);
      }
    }

    const page = parseInt(query.page) || 1;
    const limit = parseInt(query.limit) || 50;
    const skip = (page - 1) * limit;

    const [logs, total] = await Promise.all([
      this.accessLogModel
        .find(filter)
        .populate('userId', 'email name')
        .populate('targetUserId', 'email name')
        .sort({ timestamp: -1 })
        .skip(skip)
        .limit(limit),
      this.accessLogModel.countDocuments(filter),
    ]);

    return {
      logs,
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  async checkPermission(fileId: string, userId: string | null, requiredLevels: AccessLevel[]): Promise<boolean> {
    // Get file information
    const file = await this.fileModel.findById(fileId);
    if (!file) {
      return false;
    }

    // Handle public files - anyone can access with VIEW or DOWNLOAD permissions
    if (file.visibility === FileVisibility.PUBLIC) {
      // For public files, only allow VIEW and DOWNLOAD permissions
      const allowedPublicPermissions = requiredLevels.filter(level => 
        PermissionUtils.isValidPublicPermission(level)
      );
      return allowedPublicPermissions.length > 0;
    }

    // For private files, user must be authenticated
    if (!userId) {
      return false;
    }

    // Check if user is the owner
    if (file.userId.toString() === userId.toString()) {
      return true; // Owner has all permissions
    }

    // Get all active permissions for this user and file
    const permissions = await this.permissionModel.find({
      fileId,
      userId,
      isActive: true,
      $or: [
        { expiresAt: { $exists: false } },
        { expiresAt: null },
        { expiresAt: { $gt: new Date() } }
      ]
    });

    if (!permissions || permissions.length === 0) {
      return false;
    }

    // Get user's access levels
    const userAccessLevels = permissions.map(p => p.accessLevel);

    // Check if user has any of the required permissions using the hierarchy
    return PermissionUtils.hasAnyPermission(userAccessLevels, requiredLevels);
  }

  async updateFileVisibility(
    fileId: string,
    updateData: UpdateFileVisibilityDto,
    userId: string,
    ipAddress: string,
    userAgent: string
  ) {
    // Check if user has permission to change visibility (must be owner)
    const file = await this.fileModel.findById(fileId);
    if (!file) {
      throw new NotFoundException('File not found');
    }

    if (file.userId.toString() !== userId.toString()) {
      throw new ForbiddenException('Only the file owner can change visibility');
    }

    // Generate public share token if making file public
    let publicShareToken = file.publicShareToken;
    if (updateData.visibility === FileVisibility.PUBLIC && !publicShareToken) {
      publicShareToken = randomBytes(32).toString('hex');
    }

    // Update file visibility
    const updatedFile = await this.fileModel.findByIdAndUpdate(
      fileId,
      { 
        visibility: updateData.visibility, 
        publicShareToken: updateData.visibility === FileVisibility.PUBLIC ? publicShareToken : null,
        updatedAt: new Date()
      },
      { new: true }
    );

    // Log the action
    await this.logFileAccess({
      fileId,
      userId,
      action: AccessAction.VISIBILITY_CHANGED,
      ipAddress,
      userAgent,
      oldValue: file.visibility,
      newValue: updateData.visibility,
      metadata: { publicShareToken: updateData.visibility === FileVisibility.PUBLIC ? publicShareToken : null }
    });

    return updatedFile;
  }

  async getPublicFileByToken(shareToken: string) {
    const file = await this.fileModel.findOne({
      publicShareToken: shareToken,
      visibility: FileVisibility.PUBLIC,
      isTrashed: false
    });

    if (!file) {
      throw new NotFoundException('Public file not found or no longer available');
    }

    return file;
  }

  async checkPublicFileAccess(shareToken: string, requiredPermissions: AccessLevel[]): Promise<boolean> {
    try {
      const file = await this.getPublicFileByToken(shareToken);
      
      // For public files, only allow VIEW and DOWNLOAD permissions
      const allowedPermissions = requiredPermissions.filter(permission => 
        PermissionUtils.isValidPublicPermission(permission)
      );
      
      return allowedPermissions.length > 0;
    } catch {
      return false;
    }
  }

  async logFileAccess(logData: {
    fileId: string;
    userId: string;
    action: AccessAction;
    ipAddress: string;
    userAgent: string;
    targetUserId?: string;
    oldValue?: string;
    newValue?: string;
    metadata?: Record<string, any>;
  }) {
    const accessLog = new this.accessLogModel(logData);
    await accessLog.save();
    return accessLog;
  }

  async getUserFilePermissions(userId: string) {
    const permissions = await this.permissionModel
      .find({ userId, isActive: true })
      .populate('fileId')
      .populate('grantedBy', 'email name')
      .sort({ grantedAt: -1 });

    return permissions;
  }

  async getPublicFile(shareToken: string) {
    const file = await this.fileModel.findOne({
      publicShareToken: shareToken,
      visibility: FileVisibility.PUBLIC,
    });

    if (!file) {
      throw new NotFoundException('Public file not found or access denied');
    }

    return file;
  }
}