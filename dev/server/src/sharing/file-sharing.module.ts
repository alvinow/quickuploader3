import { Module, forwardRef } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';
import { FileSharingController } from './file-sharing.controller';
import { FileSharingService } from './file-sharing.service';
import { FileEntity, FileSchema } from '../schemas/file.schema';
import { FilePermission, FilePermissionSchema } from '../schemas/file-permission.schema';
import { FileAccessLog, FileAccessLogSchema } from '../schemas/file-access-log.schema';
import { User, UserSchema } from '../schemas/user.schema';
import { UploadModule } from '../upload/upload.module';

@Module({
  imports: [
    MongooseModule.forFeature([
      { name: FileEntity.name, schema: FileSchema },
      { name: FilePermission.name, schema: FilePermissionSchema },
      { name: FileAccessLog.name, schema: FileAccessLogSchema },
      { name: User.name, schema: UserSchema },
    ]),
    forwardRef(() => UploadModule),
  ],
  controllers: [FileSharingController],
  providers: [FileSharingService],
  exports: [FileSharingService],
})
export class FileSharingModule {}