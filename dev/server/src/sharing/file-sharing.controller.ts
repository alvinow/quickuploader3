import {
  Controller,
  Get,
  Post,
  Put,
  Delete,
  Param,
  Body,
  Query,
  UseGuards,
  Req,
  HttpCode,
  HttpStatus,
} from '@nestjs/common';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { FileSharingService } from './file-sharing.service';
import {
  ShareFileDto,
  BulkShareFileDto,
  UpdateFileVisibilityDto,
  UpdatePermissionDto,
  RevokePermissionDto,
  FileAccessLogQueryDto,
} from '../dto/file-sharing.dto';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { User } from '../schemas/user.schema';
import { Request } from 'express';

@Controller('sharing')
@UseGuards(JwtAuthGuard)
export class FileSharingController {
  constructor(private readonly fileSharingService: FileSharingService) {}

  @Post('files/:fileId/share')
  async shareFile(
    @Param('fileId') fileId: string,
    @Body() shareData: ShareFileDto,
    @CurrentUser() user: User,
    @Req() req: Request,
  ) {
    const userId = user._id.toString();
    const ipAddress = req.ip || req.connection.remoteAddress || 'unknown';
    const userAgent = req.get('User-Agent') || 'unknown';

    return await this.fileSharingService.shareFile(
      fileId,
      shareData,
      userId,
      ipAddress,
      userAgent,
    );
  }

  @Post('files/:fileId/share/bulk')
  async bulkShareFile(
    @Param('fileId') fileId: string,
    @Body() bulkShareData: BulkShareFileDto,
    @CurrentUser() user: User,
    @Req() req: Request,
  ) {
    const userId = user._id.toString();
    const ipAddress = req.ip || req.connection.remoteAddress || 'unknown';
    const userAgent = req.get('User-Agent') || 'unknown';

    return await this.fileSharingService.bulkShareFile(
      fileId,
      bulkShareData,
      userId,
      ipAddress,
      userAgent,
    );
  }

  @Put('files/:fileId/visibility')
  async updateFileVisibility(
    @Param('fileId') fileId: string,
    @Body() updateData: UpdateFileVisibilityDto,
    @CurrentUser() user: User,
    @Req() req: Request,
  ) {
    const userId = user._id.toString();
    const ipAddress = req.ip || req.connection.remoteAddress || 'unknown';
    const userAgent = req.get('User-Agent') || 'unknown';

    return await this.fileSharingService.updateFileVisibility(
      fileId,
      updateData,
      userId,
      ipAddress,
      userAgent,
    );
  }

  @Put('files/:fileId/permissions/:userId')
  async updatePermission(
    @Param('fileId') fileId: string,
    @Param('userId') targetUserId: string,
    @Body() updateData: UpdatePermissionDto,
    @CurrentUser() user: User,
    @Req() req: Request,
  ) {
    const userId = user._id.toString();
    const ipAddress = req.ip || req.connection.remoteAddress || 'unknown';
    const userAgent = req.get('User-Agent') || 'unknown';

    return await this.fileSharingService.updatePermission(
      fileId,
      targetUserId,
      updateData,
      userId,
      ipAddress,
      userAgent,
    );
  }

  @Delete('files/:fileId/permissions/:userId')
  @HttpCode(HttpStatus.NO_CONTENT)
  async revokePermission(
    @Param('fileId') fileId: string,
    @Param('userId') targetUserId: string,
    @CurrentUser() user: User,
    @Req() req: Request,
  ) {
    const userId = user._id.toString();
    const ipAddress = req.ip || req.connection.remoteAddress || 'unknown';
    const userAgent = req.get('User-Agent') || 'unknown';

    await this.fileSharingService.revokePermission(
      fileId,
      targetUserId,
      userId,
      ipAddress,
      userAgent,
    );
  }

  @Get('files/:fileId/permissions')
  async getFilePermissions(
    @Param('fileId') fileId: string,
    @CurrentUser() user: User,
  ) {
    const userId = user._id.toString();
    return await this.fileSharingService.getFilePermissions(fileId, userId);
  }

  @Get('files/:fileId/access-logs')
  async getFileAccessLogs(
    @Param('fileId') fileId: string,
    @Query() query: FileAccessLogQueryDto,
    @CurrentUser() user: User,
  ) {
    const userId = user._id.toString();
    return await this.fileSharingService.getFileAccessLogs(fileId, userId, query);
  }

  @Get('my-permissions')
  async getUserFilePermissions(@CurrentUser() user: User) {
    const userId = user._id.toString();
    return await this.fileSharingService.getUserFilePermissions(userId);
  }

  @Get('public/:shareToken')
  async getPublicFile(@Param('shareToken') shareToken: string) {
    return await this.fileSharingService.getPublicFile(shareToken);
  }
}