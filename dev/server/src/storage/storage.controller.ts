import { Controller, Get, UseGuards, Req } from '@nestjs/common';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { StorageService } from './storage.service';

@Controller('storage')
@UseGuards(JwtAuthGuard)
export class StorageController {
  constructor(private readonly storageService: StorageService) {}

  @Get('info')
  async getUserStorageInfo(@Req() req: any) {
    return this.storageService.getUserStorageInfo(req.user.userId);
  }

  @Get('recalculate')
  async recalculateStorage(@Req() req: any) {
    await this.storageService.recalculateUserStorage(req.user.userId);
    return this.storageService.getUserStorageInfo(req.user.userId);
  }

  @Get('statistics')
  async getStorageStatistics() {
    return this.storageService.getStorageStatistics();
  }
}