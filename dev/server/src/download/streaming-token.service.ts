import { Injectable } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { ConfigService } from '@nestjs/config';

export interface StreamingTokenPayload {
  fileId: string;
  userId: string;
  exp: number;
  iat: number;
}

@Injectable()
export class StreamingTokenService {
  constructor(
    private readonly jwtService: JwtService,
    private readonly configService: ConfigService,
  ) {}

  generateStreamingToken(fileId: string, userId: string): string {
    const payload = {
      fileId,
      userId,
      type: 'streaming',
    };

    // Token expires in 2 hours for video streaming
    return this.jwtService.sign(payload, {
      secret: this.configService.get('jwt.secret'),
      expiresIn: '2h',
    });
  }

  async validateStreamingToken(token: string): Promise<StreamingTokenPayload | null> {
    try {
      const payload = await this.jwtService.verifyAsync(token, {
        secret: this.configService.get('jwt.secret'),
      });

      if (payload.type !== 'streaming') {
        return null;
      }

      return {
        fileId: payload.fileId,
        userId: payload.userId,
        exp: payload.exp,
        iat: payload.iat,
      };
    } catch (error) {
      return null;
    }
  }

  generateStreamingUrl(fileId: string, userId: string, baseUrl: string): string {
    const token = this.generateStreamingToken(fileId, userId);
    return `${baseUrl}/api/download/${fileId}/secure-stream?token=${token}`;
  }
}