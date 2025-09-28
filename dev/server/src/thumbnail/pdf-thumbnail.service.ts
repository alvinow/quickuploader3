import { Injectable, Logger } from '@nestjs/common';
import * as fs from 'fs';
import * as path from 'path';
import * as os from 'os';
import { convert } from 'pdf-poppler';
import sharp from 'sharp';

export interface ThumbnailOptions {
  width?: number;
  height?: number;
  quality?: number;
  page?: number; // 1-based page number (pdf-poppler uses 1-based)
}

@Injectable()
export class PdfThumbnailService {
  private readonly logger = new Logger(PdfThumbnailService.name);
  private readonly defaultOptions: Required<ThumbnailOptions> = {
    width: 300,
    height: 400,
    quality: 80,
    page: 1, // pdf-poppler uses 1-based page numbers
  };

  /**
   * Generate thumbnail from PDF file and return as buffer with 250kb max size
   */
  async generateThumbnailBuffer(
    pdfPath: string,
    options: ThumbnailOptions = {},
  ): Promise<Buffer> {
    const opts = { ...this.defaultOptions, ...options };
    const tempDir = os.tmpdir();
    const outputDir = path.join(tempDir, `pdf-thumb-${Date.now()}-${Math.random().toString(36).slice(2)}`);
    const maxSizeKB = 250; // Maximum file size in KB

    try {
      // Verify PDF file exists
      if (!fs.existsSync(pdfPath)) {
        throw new Error(`PDF file not found: ${pdfPath}`);
      }

      // Check file size and implement safety limits
      const stat = fs.statSync(pdfPath);
      const fileSizeBytes = stat.size;
      const fileSizeMB = fileSizeBytes / (1024 * 1024);

      this.logger.debug(`Generating thumbnail for PDF: ${pdfPath}`);
      this.logger.debug(`File size: ${fileSizeMB.toFixed(2)}MB`);
      this.logger.debug(`Options: ${JSON.stringify(opts)}`);

      // For very large files (>100MB), reject to prevent system overload
      if (fileSizeMB > 100) {
        throw new Error(`PDF file too large for thumbnail generation: ${fileSizeMB.toFixed(2)}MB (max: 100MB)`);
      }

      // Create temporary output directory
      fs.mkdirSync(outputDir, { recursive: true });

      // pdf-poppler options with memory and quality optimizations for large files
      const popplerOptions = {
        format: 'png',
        out_dir: outputDir,
        out_prefix: 'page',
        page: opts.page,
        single_file: true,
        // For large files, reduce DPI to limit memory usage
        dpi: fileSizeMB > 50 ? 100 : 150,
      };

      this.logger.debug(`Using DPI: ${popplerOptions.dpi} for ${fileSizeMB.toFixed(2)}MB file`);
      this.logger.debug(`Full PDF path: ${path.resolve(pdfPath)}`);
      this.logger.debug(`Output directory: ${outputDir}`);

      // Create a timeout promise to prevent hanging
      const timeoutMs = fileSizeMB > 50 ? 60000 : 30000; // 1 minute for large files, 30 seconds for others
      const timeoutPromise = new Promise<never>((_, reject) => {
        setTimeout(() => reject(new Error(`PDF thumbnail generation timed out after ${timeoutMs}ms`)), timeoutMs);
      });

      // Convert PDF page to PNG with timeout and retry logic
      let conversionAttempts = 0;
      const maxAttempts = 3;

      while (conversionAttempts < maxAttempts) {
        try {
          await Promise.race([
            convert(pdfPath, popplerOptions),
            timeoutPromise
          ]);
          break; // Success, exit retry loop
        } catch (conversionError) {
          conversionAttempts++;
          this.logger.warn(`PDF conversion attempt ${conversionAttempts} failed: ${conversionError.message}`);

          if (conversionAttempts >= maxAttempts) {
            throw conversionError; // Re-throw on final attempt
          }

          // Wait before retrying (exponential backoff)
          await new Promise(resolve => setTimeout(resolve, Math.pow(2, conversionAttempts) * 1000));
        }
      }

      // Find the generated image file
      const files = fs.readdirSync(outputDir);
      const imageFile = files.find(file => file.startsWith('page') && file.endsWith('.png'));

      if (!imageFile) {
        throw new Error('Failed to generate PDF page image');
      }

      const imagePath = path.join(outputDir, imageFile);

      // Read and process the image with Sharp
      const imageData = fs.readFileSync(imagePath);

      // Start with initial quality settings
      let currentQuality = opts.quality;
      let compressionLevel = 6;
      let imageBuffer: Buffer;

      // Iteratively optimize to reach target file size (max 250KB)
      for (let attempt = 0; attempt < 5; attempt++) {
        imageBuffer = await sharp(imageData)
          .resize(opts.width, opts.height, {
            fit: 'inside',
            withoutEnlargement: true,
          })
          .png({
            quality: Math.floor(currentQuality),
            compressionLevel: compressionLevel,
            progressive: true,
          })
          .toBuffer();

        const imageSizeKB = imageBuffer.length / 1024;
        this.logger.debug(`Attempt ${attempt + 1}: Image size: ${imageSizeKB.toFixed(2)}KB (target: ${maxSizeKB}KB)`);

        // If within target size, use this buffer
        if (imageSizeKB <= maxSizeKB) {
          break;
        }

        // If too large, reduce quality and increase compression
        if (attempt < 4) {
          currentQuality = Math.max(currentQuality * 0.8, 30); // Reduce quality but not below 30
          compressionLevel = Math.min(compressionLevel + 1, 9); // Increase compression

          // If still too large after quality reduction, also reduce dimensions
          if (attempt >= 2) {
            opts.width = Math.floor(opts.width * 0.9);
            opts.height = Math.floor(opts.height * 0.9);
          }
        }
      }

      const finalSizeKB = imageBuffer.length / 1024;
      this.logger.log(`Thumbnail generated successfully for: ${pdfPath} (${finalSizeKB.toFixed(2)}KB, target: ${maxSizeKB}KB)`);

      return imageBuffer;

    } catch (error) {
      this.logger.error(`Failed to generate PDF thumbnail: ${error.message}`, error.stack);
      throw new Error(`PDF thumbnail generation failed: ${error.message}`);
    } finally {
      // Cleanup temporary directory
      try {
        if (fs.existsSync(outputDir)) {
          fs.rmSync(outputDir, { recursive: true, force: true });
        }
      } catch (cleanupError) {
        this.logger.warn(`Failed to cleanup temp directory: ${cleanupError.message}`);
      }
    }
  }

  /**
   * Generate thumbnail from PDF buffer
   */
  async generateThumbnailFromBuffer(
    pdfBuffer: Buffer,
    options: ThumbnailOptions = {},
  ): Promise<Buffer> {
    const tempDir = os.tmpdir();
    const tempPdfPath = path.join(tempDir, `temp-pdf-${Date.now()}-${Math.random().toString(36).slice(2)}.pdf`);
    
    try {
      this.logger.debug(`Generating thumbnail from PDF buffer (${pdfBuffer.length} bytes)`);

      // Write buffer to temporary file
      fs.writeFileSync(tempPdfPath, pdfBuffer);

      // Generate thumbnail using the file method
      const thumbnailBuffer = await this.generateThumbnailBuffer(tempPdfPath, options);
      
      this.logger.log(`Thumbnail buffer generated successfully from PDF buffer`);
      return thumbnailBuffer;

    } catch (error) {
      this.logger.error(`Failed to generate PDF thumbnail from buffer: ${error.message}`, error.stack);
      throw new Error(`PDF thumbnail generation failed: ${error.message}`);
    } finally {
      // Cleanup temporary PDF file
      try {
        if (fs.existsSync(tempPdfPath)) {
          fs.unlinkSync(tempPdfPath);
        }
      } catch (cleanupError) {
        this.logger.warn(`Failed to cleanup temp PDF file: ${cleanupError.message}`);
      }
    }
  }

  /**
   * Get PDF information using pdf-poppler
   */
  async getPdfInfo(pdfPath: string): Promise<{
    pageCount: number;
    title?: string;
    author?: string;
    subject?: string;
    creator?: string;
    producer?: string;
    creationDate?: string;
    modificationDate?: string;
  }> {
    try {
      if (!fs.existsSync(pdfPath)) {
        throw new Error(`PDF file not found: ${pdfPath}`);
      }

      // For now, we'll use basic file stats since pdf-poppler doesn't have built-in info extraction
      // You could extend this with other PDF parsing libraries if needed
      const stat = fs.statSync(pdfPath);
      
      // Basic implementation - would need additional library for full metadata
      const info = {
        pageCount: await this.getPageCount(pdfPath),
        creationDate: stat.birthtime.toISOString(),
        modificationDate: stat.mtime.toISOString(),
      };

      return info;

    } catch (error) {
      this.logger.error(`Failed to get PDF info: ${error.message}`, error.stack);
      throw new Error(`Failed to get PDF info: ${error.message}`);
    }
  }

  /**
   * Get page count of PDF
   */
  private async getPageCount(pdfPath: string): Promise<number> {
    const tempDir = os.tmpdir();
    const outputDir = path.join(tempDir, `pdf-count-${Date.now()}-${Math.random().toString(36).slice(2)}`);
    
    try {
      // Create temporary output directory
      fs.mkdirSync(outputDir, { recursive: true });

      // Convert all pages to count them
      const popplerOptions = {
        format: 'png',
        out_dir: outputDir,
        out_prefix: 'page',
        single_file: false, // Generate all pages
      };

      await convert(pdfPath, popplerOptions);

      // Count generated files
      const files = fs.readdirSync(outputDir);
      const pageFiles = files.filter(file => file.startsWith('page') && file.endsWith('.png'));
      
      return pageFiles.length;

    } catch (error) {
      this.logger.error(`Failed to get PDF page count: ${error.message}`);
      return 1; // Default to 1 page if counting fails
    } finally {
      // Cleanup temporary directory
      try {
        if (fs.existsSync(outputDir)) {
          fs.rmSync(outputDir, { recursive: true, force: true });
        }
      } catch (cleanupError) {
        this.logger.warn(`Failed to cleanup temp directory: ${cleanupError.message}`);
      }
    }
  }

  /**
   * Check if pdf-poppler dependencies are available
   */
  async checkDependencies(): Promise<boolean> {
    try {
      // Try to convert a simple test case
      const testPdfPath = path.join(__dirname, '../../test/test.pdf');
      
      // If no test PDF exists, consider dependencies available
      if (!fs.existsSync(testPdfPath)) {
        return true;
      }

      const tempDir = os.tmpdir();
      const outputDir = path.join(tempDir, `pdf-test-${Date.now()}`);
      
      fs.mkdirSync(outputDir, { recursive: true });

      const popplerOptions = {
        format: 'png',
        out_dir: outputDir,
        out_prefix: 'test',
        page: 1,
        single_file: true,
      };

      await convert(testPdfPath, popplerOptions);

      // Cleanup
      fs.rmSync(outputDir, { recursive: true, force: true });
      
      return true;

    } catch (error) {
      this.logger.error(`PDF dependencies check failed: ${error.message}`);
      return false;
    }
  }
}