import {
  Controller,
  Get,
  Post,
  Put,
  Delete,
  Patch,
  Body,
  Param,
  Query,
  UseGuards,
  HttpStatus,
  HttpException,
} from '@nestjs/common';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { AdminGuard } from '../auth/guards/admin.guard';
import { AdminService } from './admin.service';
import { CreateUserDto, UpdateUserDto, FileMetadataUpdateDto } from './dto/admin.dto';
import { UserSessionService } from '../auth/user-session.service';

@Controller('admin')
@UseGuards(JwtAuthGuard, AdminGuard)
export class AdminController {
  constructor(
    private readonly adminService: AdminService,
    private readonly userSessionService: UserSessionService,
  ) {}

  // Dashboard Statistics
  @Get('stats')
  async getStats() {
    try {
      const stats = await this.adminService.getUserStats();
      return {
        success: true,
        data: stats,
        message: 'Statistics retrieved successfully',
      };
    } catch (error) {
      throw new HttpException(
        {
          success: false,
          message: 'Failed to retrieve statistics',
          error: error.message,
        },
        HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }
  }

  // User Management Endpoints
  @Post('users')
  async createUser(@Body() createUserDto: CreateUserDto) {
    try {
      const user = await this.adminService.createUser(createUserDto);
      return {
        success: true,
        data: user,
        message: 'User created successfully',
      };
    } catch (error) {
      throw new HttpException(
        {
          success: false,
          message: 'Failed to create user',
          error: error.message,
        },
        error.status || HttpStatus.BAD_REQUEST,
      );
    }
  }

  @Get('users')
  async getAllUsers(
    @Query('page') page: string = '1',
    @Query('limit') limit: string = '10',
    @Query('search') search?: string,
  ) {
    try {
      const pageNum = parseInt(page, 10);
      const limitNum = parseInt(limit, 10);
      const users = await this.adminService.getAllUsers(pageNum, limitNum, search);
      return {
        success: true,
        data: users,
        message: 'Users retrieved successfully',
      };
    } catch (error) {
      throw new HttpException(
        {
          success: false,
          message: 'Failed to retrieve users',
          error: error.message,
        },
        HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }
  }

  @Get('users/:id')
  async getUserById(@Param('id') id: string) {
    try {
      const user = await this.adminService.getUserById(id);
      return {
        success: true,
        data: user,
        message: 'User retrieved successfully',
      };
    } catch (error) {
      throw new HttpException(
        {
          success: false,
          message: 'Failed to retrieve user',
          error: error.message,
        },
        error.status || HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }
  }

  @Put('users/:id')
  async updateUser(@Param('id') id: string, @Body() updateUserDto: UpdateUserDto) {
    try {
      const user = await this.adminService.updateUser(id, updateUserDto);
      return {
        success: true,
        data: user,
        message: 'User updated successfully',
      };
    } catch (error) {
      throw new HttpException(
        {
          success: false,
          message: 'Failed to update user',
          error: error.message,
        },
        error.status || HttpStatus.BAD_REQUEST,
      );
    }
  }

  @Put('users/:id/toggle-status')
  async toggleUserStatus(@Param('id') id: string) {
    try {
      const user = await this.adminService.toggleUserStatus(id);
      return {
        success: true,
        data: user,
        message: `User ${user.status === 'active' ? 'enabled' : 'disabled'} successfully`,
      };
    } catch (error) {
      throw new HttpException(
        {
          success: false,
          message: 'Failed to toggle user status',
          error: error.message,
        },
        error.status || HttpStatus.BAD_REQUEST,
      );
    }
  }

  @Delete('users/:id')
  async deleteUser(@Param('id') id: string) {
    try {
      const result = await this.adminService.deleteUser(id);
      return {
        success: true,
        data: null,
        message: result.message,
      };
    } catch (error) {
      throw new HttpException(
        {
          success: false,
          message: 'Failed to delete user',
          error: error.message,
        },
        error.status || HttpStatus.BAD_REQUEST,
      );
    }
  }

  @Put('users/:id/recalculate-storage')
  async recalculateUserStorage(@Param('id') id: string) {
    try {
      const result = await this.adminService.recalculateUserStorage(id);
      return {
        success: true,
        data: result,
        message: 'Storage recalculated successfully',
      };
    } catch (error) {
      throw new HttpException(
        {
          success: false,
          message: 'Failed to recalculate storage',
          error: error.message,
        },
        error.status || HttpStatus.BAD_REQUEST,
      );
    }
  }

  // File Management Endpoints
  @Get('files')
  async getAllFiles(
    @Query('page') page: string = '1',
    @Query('limit') limit: string = '10',
    @Query('search') search?: string,
  ) {
    try {
      const pageNum = parseInt(page, 10);
      const limitNum = parseInt(limit, 10);
      const files = await this.adminService.getAllFiles(pageNum, limitNum, search);
      return {
        success: true,
        data: files,
        message: 'Files retrieved successfully',
      };
    } catch (error) {
      throw new HttpException(
        {
          success: false,
          message: 'Failed to retrieve files',
          error: error.message,
        },
        HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }
  }

  @Get('files/:id')
  async getFileById(@Param('id') id: string) {
    try {
      const file = await this.adminService.getFileById(id);
      return {
        success: true,
        data: file,
        message: 'File retrieved successfully',
      };
    } catch (error) {
      throw new HttpException(
        {
          success: false,
          message: 'Failed to retrieve file',
          error: error.message,
        },
        error.status || HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }
  }

  @Put('files/:id')
  async updateFileMetadata(
    @Param('id') id: string,
    @Body() updateData: FileMetadataUpdateDto,
  ) {
    try {
      const file = await this.adminService.updateFileMetadata(id, updateData);
      return {
        success: true,
        data: file,
        message: 'File metadata updated successfully',
      };
    } catch (error) {
      throw new HttpException(
        {
          success: false,
          message: 'Failed to update file metadata',
          error: error.message,
        },
        error.status || HttpStatus.BAD_REQUEST,
      );
    }
  }

  @Delete('files/:id')
  async deleteFile(@Param('id') id: string) {
    try {
      const result = await this.adminService.deleteFile(id);
      return {
        success: true,
        data: null,
        message: result.message,
      };
    } catch (error) {
      throw new HttpException(
        {
          success: false,
          message: 'Failed to delete file',
          error: error.message,
        },
        error.status || HttpStatus.BAD_REQUEST,
      );
    }
  }

  // Admin File Operations (star, rename, trash, restore)
  @Put('files/:id/rename')
  async renameFile(@Param('id') id: string, @Body() { newName }: { newName: string }) {
    try {
      const file = await this.adminService.renameFile(id, newName);
      return {
        success: true,
        data: file,
        message: 'File renamed successfully',
      };
    } catch (error) {
      throw new HttpException(
        {
          success: false,
          message: 'Failed to rename file',
          error: error.message,
        },
        error.status || HttpStatus.BAD_REQUEST,
      );
    }
  }

  @Patch('files/:id/star')
  async toggleFileStar(@Param('id') id: string) {
    try {
      const file = await this.adminService.toggleFileStar(id);
      return {
        success: true,
        data: file,
        message: `File ${file.isStarred ? 'starred' : 'unstarred'} successfully`,
      };
    } catch (error) {
      throw new HttpException(
        {
          success: false,
          message: 'Failed to toggle file star status',
          error: error.message,
        },
        error.status || HttpStatus.BAD_REQUEST,
      );
    }
  }

  @Patch('files/:id/trash')
  async moveFileToTrash(@Param('id') id: string) {
    try {
      const file = await this.adminService.moveFileToTrash(id);
      return {
        success: true,
        data: file,
        message: 'File moved to trash successfully',
      };
    } catch (error) {
      throw new HttpException(
        {
          success: false,
          message: 'Failed to move file to trash',
          error: error.message,
        },
        error.status || HttpStatus.BAD_REQUEST,
      );
    }
  }

  @Patch('files/:id/restore')
  async restoreFileFromTrash(@Param('id') id: string) {
    try {
      const file = await this.adminService.restoreFileFromTrash(id);
      return {
        success: true,
        data: file,
        message: 'File restored from trash successfully',
      };
    } catch (error) {
      throw new HttpException(
        {
          success: false,
          message: 'Failed to restore file from trash',
          error: error.message,
        },
        error.status || HttpStatus.BAD_REQUEST,
      );
    }
  }

  @Patch('files/:id/visibility')
  async changeFileVisibility(@Param('id') id: string, @Body() { visibility }: { visibility: 'public' | 'private' }) {
    try {
      const file = await this.adminService.changeFileVisibility(id, visibility);
      return {
        success: true,
        data: file,
        message: `File visibility changed to ${visibility} successfully`,
      };
    } catch (error) {
      throw new HttpException(
        {
          success: false,
          message: 'Failed to change file visibility',
          error: error.message,
        },
        error.status || HttpStatus.BAD_REQUEST,
      );
    }
  }

  @Delete('files/trash/empty')
  async emptyTrash() {
    try {
      const result = await this.adminService.emptyTrash();
      return {
        success: true,
        data: result,
        message: 'Trash emptied successfully',
      };
    } catch (error) {
      throw new HttpException(
        {
          success: false,
          message: 'Failed to empty trash',
          error: error.message,
        },
        error.status || HttpStatus.BAD_REQUEST,
      );
    }
  }

  // Session Management Endpoints
  @Get('sessions')
  async getAllSessions() {
    try {
      const sessions = await this.userSessionService.getAllActiveSessions();
      return {
        success: true,
        data: sessions,
        message: 'Active sessions retrieved successfully',
      };
    } catch (error) {
      throw new HttpException(
        {
          success: false,
          message: 'Failed to retrieve sessions',
          error: error.message,
        },
        HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }
  }

  @Get('users/:userId/sessions')
  async getUserSessions(@Param('userId') userId: string) {
    try {
      const sessions = await this.userSessionService.getUserSessions(userId);
      return {
        success: true,
        data: sessions,
        message: 'User sessions retrieved successfully',
      };
    } catch (error) {
      throw new HttpException(
        {
          success: false,
          message: 'Failed to retrieve user sessions',
          error: error.message,
        },
        error.status || HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }
  }

  @Post('sessions/:sessionId/revoke')
  async revokeSession(@Param('sessionId') sessionId: string) {
    try {
      await this.userSessionService.revokeSessionById(sessionId);
      return {
        success: true,
        data: null,
        message: 'Session revoked successfully',
      };
    } catch (error) {
      throw new HttpException(
        {
          success: false,
          message: 'Failed to revoke session',
          error: error.message,
        },
        error.status || HttpStatus.BAD_REQUEST,
      );
    }
  }

  @Post('users/:userId/sessions/revoke-all')
  async revokeAllUserSessions(@Param('userId') userId: string) {
    try {
      await this.userSessionService.revokeAllUserSessions(userId);
      return {
        success: true,
        data: null,
        message: 'All user sessions revoked successfully',
      };
    } catch (error) {
      throw new HttpException(
        {
          success: false,
          message: 'Failed to revoke user sessions',
          error: error.message,
        },
        error.status || HttpStatus.BAD_REQUEST,
      );
    }
  }
}