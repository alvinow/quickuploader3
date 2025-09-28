import {
  Controller,
  Get,
  Param,
  Res,
  UseGuards,
  Headers,
  Query,
  BadRequestException,
} from '@nestjs/common';
import { Response } from 'express';
import { DownloadService } from './download.service';
import { StreamingTokenService } from './streaming-token.service';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { User } from '../schemas/user.schema';

@Controller('download')
export class DownloadController {
  constructor(
    private readonly downloadService: DownloadService,
    private readonly streamingTokenService: StreamingTokenService,
  ) {}

  @Get(':id')
  @UseGuards(JwtAuthGuard)
  async downloadFile(
    @Param('id') fileId: string,
    @CurrentUser() user: User,
    @Res() res: Response,
  ): Promise<void> {
    await this.downloadService.downloadFile(fileId, user._id.toString(), res);
  }

  @Get(':id/stream')
  @UseGuards(JwtAuthGuard)
  async streamFile(
    @Param('id') fileId: string,
    @CurrentUser() user: User,
    @Headers('range') range: string,
    @Res() res: Response,
  ): Promise<void> {
    await this.downloadService.streamFile(fileId, user._id.toString(), res, range);
  }

  @Get(':id/info')
  @UseGuards(JwtAuthGuard)
  async getFileInfo(
    @Param('id') fileId: string,
    @CurrentUser() user: User,
  ) {
    return this.downloadService.getFileInfo(fileId, user._id.toString());
  }

  @Get(':id/preview')
  @UseGuards(JwtAuthGuard)
  async previewFile(
    @Param('id') fileId: string,
    @CurrentUser() user: User,
    @Res() res: Response,
  ): Promise<void> {
    await this.downloadService.previewFile(fileId, user._id.toString(), res);
  }

  @Get(':id/streaming-url')
  @UseGuards(JwtAuthGuard)
  async getStreamingUrl(
    @Param('id') fileId: string,
    @CurrentUser() user: User,
  ) {
    // Generate a secure streaming URL with temporary token
    const baseUrl = process.env.BASE_URL || 'http://localhost:3001';
    const streamingUrl = this.streamingTokenService.generateStreamingUrl(
      fileId, 
      user._id.toString(), 
      baseUrl
    );
    
    return {
      streamingUrl,
      expiresIn: '2h',
    };
  }

  @Get(':id/secure-stream')
  async secureStreamFile(
    @Param('id') fileId: string,
    @Query('token') token: string,
    @Headers('range') range: string,
    @Res() res: Response,
  ): Promise<void> {
    if (!token) {
      throw new BadRequestException('Streaming token is required');
    }

    const tokenPayload = await this.streamingTokenService.validateStreamingToken(token);
    if (!tokenPayload) {
      throw new BadRequestException('Invalid or expired streaming token');
    }

    if (tokenPayload.fileId !== fileId) {
      throw new BadRequestException('Token does not match file ID');
    }

    // Set CORS headers for streaming
    res.setHeader('Access-Control-Allow-Origin', '*');
    res.setHeader('Access-Control-Allow-Methods', 'GET, HEAD, OPTIONS');
    res.setHeader('Access-Control-Allow-Headers', 'Range, Content-Range, Content-Length, Content-Type');
    res.setHeader('Access-Control-Expose-Headers', 'Content-Range, Content-Length, Accept-Ranges');

    await this.downloadService.streamFile(fileId, tokenPayload.userId, res, range);
  }
}