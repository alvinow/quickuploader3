import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';
import { JwtModule } from '@nestjs/jwt';
import { DownloadController } from './download.controller';
import { DownloadService } from './download.service';
import { StreamingTokenService } from './streaming-token.service';
import { FileEntity, FileSchema } from '../schemas/file.schema';

@Module({
  imports: [
    MongooseModule.forFeature([{ name: FileEntity.name, schema: FileSchema }]),
    JwtModule.register({}), // Empty config, will use global config
  ],
  controllers: [DownloadController],
  providers: [DownloadService, StreamingTokenService],
})
export class DownloadModule {}