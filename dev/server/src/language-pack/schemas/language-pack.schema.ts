import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document } from 'mongoose';

@Schema({
  timestamps: true,
  collection: 'languagepacks',
})
export class LanguagePack extends Document {
  @Prop({
    required: true,
    unique: true,
    index: true,
    trim: true,
    minlength: 2,
    maxlength: 10,
  })
  languageCode: string;

  @Prop({
    required: true,
    trim: true,
    minlength: 1,
    maxlength: 100,
  })
  name: string;

  @Prop({
    required: true,
    default: '1.0.0',
    match: /^\d+\.\d+\.\d+$/,
  })
  version: string;

  @Prop({
    type: Object,
    required: true,
    default: {},
  })
  keys: Record<string, string>;

  @Prop({
    default: true,
  })
  isActive: boolean;

  @Prop({
    default: Date.now,
  })
  lastUpdated: Date;

  @Prop({
    trim: true,
    maxlength: 500,
  })
  description?: string;

  @Prop({
    type: [String],
    default: [],
  })
  tags?: string[];

  @Prop({
    trim: true,
    maxlength: 100,
  })
  author?: string;

  @Prop({
    min: 0,
    max: 100,
    default: 100,
  })
  completionPercentage?: number;

  @Prop({
    type: Object,
    default: {},
  })
  metadata?: Record<string, any>;
}

export const LanguagePackSchema = SchemaFactory.createForClass(LanguagePack);

// Add indexes for better query performance
LanguagePackSchema.index({ languageCode: 1, isActive: 1 });
LanguagePackSchema.index({ isActive: 1, name: 1 });
LanguagePackSchema.index({ lastUpdated: -1 });

// Add virtual for key count
LanguagePackSchema.virtual('keyCount').get(function() {
  return this.keys ? Object.keys(this.keys).length : 0;
});

// Ensure virtuals are included in JSON output
LanguagePackSchema.set('toJSON', { virtuals: true });
LanguagePackSchema.set('toObject', { virtuals: true });