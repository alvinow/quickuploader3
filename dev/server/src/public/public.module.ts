import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';
import { PublicFileController } from './public-file.controller';
import { FileSharingModule } from '../sharing/file-sharing.module';
import { FileEntity, FileSchema } from '../schemas/file.schema';

@Module({
  imports: [
    MongooseModule.forFeature([
      { name: FileEntity.name, schema: FileSchema },
    ]),
    FileSharingModule,
  ],
  controllers: [PublicFileController],
})
export class PublicModule {}