import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model, Types } from 'mongoose';
import { UserSession, UserSessionDocument } from '../schemas/user-session.schema';

interface CreateSessionOptions {
  userId: string | Types.ObjectId;
  refreshToken: string;
  userAgent: string;
  ipAddress: string;
  isRemembered?: boolean;
  expiresAt?: Date;
}

export interface SessionInfo {
  _id: string;
  userId: string;
  userAgent: string;
  ipAddress: string;
  browser?: string;
  os?: string;
  device?: string;
  location?: string;
  isActive: boolean;
  isRemembered: boolean;
  lastActivity: Date;
  createdAt: Date;
}

@Injectable()
export class UserSessionService {
  constructor(
    @InjectModel(UserSession.name) private userSessionModel: Model<UserSessionDocument>,
  ) {}

  async createSession(options: CreateSessionOptions): Promise<UserSessionDocument> {
    const { browser, os, device } = this.parseUserAgent(options.userAgent);

    const session = new this.userSessionModel({
      userId: new Types.ObjectId(options.userId),
      refreshToken: options.refreshToken,
      userAgent: options.userAgent,
      ipAddress: options.ipAddress,
      browser,
      os,
      device,
      isRemembered: options.isRemembered || false,
      expiresAt: options.expiresAt,
      lastActivity: new Date(),
    });

    return session.save();
  }

  async updateSessionActivity(refreshToken: string): Promise<void> {
    await this.userSessionModel.updateOne(
      { refreshToken, isActive: true },
      {
        lastActivity: new Date(),
        updatedAt: new Date(),
      }
    );
  }

  async updateRefreshToken(oldToken: string, newToken: string): Promise<void> {
    await this.userSessionModel.updateOne(
      { refreshToken: oldToken, isActive: true },
      {
        refreshToken: newToken,
        lastActivity: new Date(),
        updatedAt: new Date(),
      }
    );
  }

  async revokeSession(refreshToken: string): Promise<void> {
    await this.userSessionModel.updateOne(
      { refreshToken },
      {
        isActive: false,
        updatedAt: new Date(),
      }
    );
  }

  async revokeSessionById(sessionId: string): Promise<void> {
    await this.userSessionModel.updateOne(
      { _id: new Types.ObjectId(sessionId) },
      {
        isActive: false,
        updatedAt: new Date(),
      }
    );
  }

  async revokeAllUserSessions(userId: string | Types.ObjectId): Promise<void> {
    await this.userSessionModel.updateMany(
      { userId: new Types.ObjectId(userId), isActive: true },
      {
        isActive: false,
        updatedAt: new Date(),
      }
    );
  }

  async getUserSessions(userId: string | Types.ObjectId): Promise<SessionInfo[]> {
    const sessions = await this.userSessionModel.find({
      userId: new Types.ObjectId(userId),
      isActive: true,
    }).sort({ lastActivity: -1 }).lean();

    return sessions.map(session => ({
      _id: session._id.toString(),
      userId: session.userId.toString(),
      userAgent: session.userAgent,
      ipAddress: session.ipAddress,
      browser: session.browser,
      os: session.os,
      device: session.device,
      location: session.location,
      isActive: session.isActive,
      isRemembered: session.isRemembered,
      lastActivity: session.lastActivity,
      createdAt: session.createdAt,
    }));
  }

  async getAllActiveSessions(): Promise<(SessionInfo & { userEmail: string })[]> {
    const sessions = await this.userSessionModel.aggregate([
      { $match: { isActive: true } },
      {
        $lookup: {
          from: 'users',
          localField: 'userId',
          foreignField: '_id',
          as: 'user'
        }
      },
      { $unwind: '$user' },
      { $sort: { lastActivity: -1 } },
      {
        $project: {
          _id: 1,
          userId: 1,
          userAgent: 1,
          ipAddress: 1,
          browser: 1,
          os: 1,
          device: 1,
          location: 1,
          isActive: 1,
          isRemembered: 1,
          lastActivity: 1,
          createdAt: 1,
          userEmail: '$user.email'
        }
      }
    ]);

    return sessions.map(session => ({
      _id: session._id.toString(),
      userId: session.userId.toString(),
      userEmail: session.userEmail,
      userAgent: session.userAgent,
      ipAddress: session.ipAddress,
      browser: session.browser,
      os: session.os,
      device: session.device,
      location: session.location,
      isActive: session.isActive,
      isRemembered: session.isRemembered,
      lastActivity: session.lastActivity,
      createdAt: session.createdAt,
    }));
  }

  async cleanupExpiredSessions(): Promise<void> {
    await this.userSessionModel.updateMany(
      {
        expiresAt: { $lt: new Date() },
        isActive: true
      },
      {
        isActive: false,
        updatedAt: new Date(),
      }
    );
  }

  async getSessionByRefreshToken(refreshToken: string): Promise<UserSessionDocument | null> {
    return this.userSessionModel.findOne({
      refreshToken,
      isActive: true,
    });
  }

  private parseUserAgent(userAgent: string): { browser?: string; os?: string; device?: string } {
    const result: { browser?: string; os?: string; device?: string } = {};

    // Browser detection
    if (userAgent.includes('Chrome')) {
      result.browser = 'Chrome';
    } else if (userAgent.includes('Firefox')) {
      result.browser = 'Firefox';
    } else if (userAgent.includes('Safari') && !userAgent.includes('Chrome')) {
      result.browser = 'Safari';
    } else if (userAgent.includes('Edge')) {
      result.browser = 'Edge';
    } else if (userAgent.includes('Opera')) {
      result.browser = 'Opera';
    } else {
      result.browser = 'Unknown';
    }

    // OS detection
    if (userAgent.includes('Windows')) {
      result.os = 'Windows';
    } else if (userAgent.includes('Mac OS')) {
      result.os = 'macOS';
    } else if (userAgent.includes('Linux')) {
      result.os = 'Linux';
    } else if (userAgent.includes('Android')) {
      result.os = 'Android';
    } else if (userAgent.includes('iOS')) {
      result.os = 'iOS';
    } else {
      result.os = 'Unknown';
    }

    // Device detection
    if (userAgent.includes('Mobile') || userAgent.includes('Android')) {
      result.device = 'Mobile';
    } else if (userAgent.includes('Tablet') || userAgent.includes('iPad')) {
      result.device = 'Tablet';
    } else {
      result.device = 'Desktop';
    }

    return result;
  }
}