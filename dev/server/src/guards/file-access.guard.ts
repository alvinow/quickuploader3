import { Injectable, CanActivate, ExecutionContext, ForbiddenException, NotFoundException } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { FileSharingService } from '../sharing/file-sharing.service';
import { AccessLevel } from '../schemas/file-permission.schema';

export const REQUIRED_ACCESS_LEVELS = 'requiredAccessLevels';

export const RequireFileAccess = (levels: AccessLevel[]) => {
  return (target: any, propertyKey: string, descriptor: PropertyDescriptor) => {
    Reflect.defineMetadata(REQUIRED_ACCESS_LEVELS, levels, descriptor.value);
    return descriptor;
  };
};

@Injectable()
export class FileAccessGuard implements CanActivate {
  constructor(
    private reflector: Reflector,
    private fileSharingService: FileSharingService,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const requiredLevels = this.reflector.get<AccessLevel[]>(
      REQUIRED_ACCESS_LEVELS,
      context.getHandler(),
    );

    if (!requiredLevels) {
      return true; // No access levels required
    }

    const request = context.switchToHttp().getRequest();
    const user = request.user;
    const fileId = request.params.fileId || request.params.id;
    const shareToken = request.params.shareToken || request.query.token;

    if (!fileId) {
      throw new ForbiddenException('File ID required');
    }

    // Handle public file access via share token
    if (shareToken) {
      const hasPublicAccess = await this.fileSharingService.checkPublicFileAccess(
        shareToken,
        requiredLevels
      );
      
      if (hasPublicAccess) {
        return true;
      }
    }

    // For private files or when public access fails, check user permissions
    const userId = user ? user._id.toString() : null;
    
    const hasPermission = await this.fileSharingService.checkPermission(
      fileId,
      userId,
      requiredLevels,
    );

    if (!hasPermission) {
      if (!user) {
        throw new ForbiddenException('Authentication required for private files');
      } else {
        throw new ForbiddenException('Insufficient permissions for this file');
      }
    }

    return true;
  }
}