import { Module } from '@nestjs/common';
import { ThumbnailController } from './thumbnail.controller';
import { PdfThumbnailService } from './pdf-thumbnail.service';
import { UploadModule } from '../upload/upload.module';

@Module({
  imports: [UploadModule],
  controllers: [ThumbnailController],
  providers: [PdfThumbnailService],
  exports: [PdfThumbnailService],
})
export class ThumbnailModule {}