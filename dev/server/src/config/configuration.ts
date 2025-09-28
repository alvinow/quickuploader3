export default () => ({
  port: parseInt(process.env.PORT, 10) || 3000,
  database: {
    uri: process.env.MONGODB_URI || 'mongodb://localhost:27017/quickuploader',
    name: process.env.DATABASE_NAME || 'quickuploader',
  },
  jwt: {
    secret: process.env.JWT_SECRET || 'your-secret-key-here',
    expiresIn: process.env.JWT_EXPIRE_TIME || '24h',
    refreshSecret: process.env.JWT_REFRESH_SECRET || 'your-refresh-secret-key-here',
    refreshExpiresIn: process.env.JWT_REFRESH_EXPIRE_TIME || '7d',
  },
  upload: {
    maxFileSize: process.env.MAX_FILE_SIZE || '50MB',
    destination: process.env.UPLOAD_DEST || './uploads',
    allowedTypes: process.env.ALLOWED_FILE_TYPES?.split(',') || [
      'image/jpeg',
      'image/png',
      'image/gif',
      'application/pdf',
      'text/plain',
      'video/mp4',
      'video/quicktime',  // .mov
      'video/mpeg',       // .mpg, .mpeg
      'video/x-msvideo',  // .avi
      'video/x-matroska', // .mkv
      'video/webm',       // .webm
      'video/ogg',        // .ogv
    ],
    typeLimits: {
      // Image files: 100MB
      image: process.env.IMAGE_MAX_SIZE || '100MB',
      // Document files: 500MB  
      document: process.env.DOCUMENT_MAX_SIZE || '500MB',
      // Video files: 10GB
      video: process.env.VIDEO_MAX_SIZE || '10GB',
      // Default for other types: 50MB
      default: process.env.DEFAULT_MAX_SIZE || '50MB',
    },
  },
  throttle: {
    ttl: parseInt(process.env.THROTTLE_TTL, 10) || 60,
    limit: parseInt(process.env.THROTTLE_LIMIT, 10) || 1000,
  },
  cors: {
    origins: process.env.CORS_ORIGINS?.split(',') || [
      'http://localhost:3000',
      'http://localhost:3002', 
      'http://localhost:3003',
      'http://localhost:4001',
      'http://localhost:4002',
      'http://localhost:4003',
      'http://localhost:4004',
      'http://localhost:4005',
      'http://localhost:4006',
      'http://localhost:8080',
      'http://localhost:8081'
    ],
    credentials: process.env.CORS_CREDENTIALS === 'true' || true,
  },
});