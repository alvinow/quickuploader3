import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';
import { LanguagePackController } from './language-pack.controller';
import { LanguagePackService } from './language-pack.service';
import { LanguagePack, LanguagePackSchema } from './schemas/language-pack.schema';

@Module({
  imports: [
    MongooseModule.forFeature([
      { name: LanguagePack.name, schema: LanguagePackSchema },
    ]),
  ],
  controllers: [LanguagePackController],
  providers: [LanguagePackService],
  exports: [LanguagePackService],
})
export class LanguagePackModule {}