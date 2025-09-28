import { Controller, Post, Get, Body, ValidationPipe, UseGuards, Req, Headers } from '@nestjs/common';
import { AuthService } from './auth.service';
import { RegisterDto, LoginDto, AuthResponseDto } from './dto/auth.dto';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { UserSessionService } from './user-session.service';
import { Request } from 'express';

@Controller('auth')
export class AuthController {
  constructor(
    private readonly authService: AuthService,
    private readonly userSessionService: UserSessionService,
  ) {}

  @Post('register')
  async register(
    @Body(ValidationPipe) registerDto: RegisterDto,
  ): Promise<AuthResponseDto> {
    return this.authService.register(registerDto);
  }

  @Post('login')
  async login(
    @Body(ValidationPipe) loginDto: LoginDto,
    @Req() req: Request,
    @Headers('user-agent') userAgent: string,
  ): Promise<AuthResponseDto> {
    const ipAddress = req.ip || req.connection.remoteAddress || '127.0.0.1';

    const response = await this.authService.login(loginDto);

    // Create session tracking
    await this.userSessionService.createSession({
      userId: response.user.id,
      refreshToken: response.refreshToken,
      userAgent: userAgent || 'Unknown',
      ipAddress,
      isRemembered: loginDto.rememberMe || false,
    });

    return response;
  }

  @Get('me')
  @UseGuards(JwtAuthGuard)
  async getCurrentUser(@CurrentUser() user: any) {
    return {
      id: user._id.toString(),
      email: user.email,
      role: user.role,
    };
  }

  @Post('logout')
  @UseGuards(JwtAuthGuard)
  async logout(@CurrentUser() user: any, @Headers('authorization') authHeader: string) {
    // Extract refresh token from session (you may need to modify based on your JWT implementation)
    const sessions = await this.userSessionService.getUserSessions(user._id);
    if (sessions.length > 0) {
      // For now, revoke the most recent session - you may want to improve this logic
      await this.userSessionService.revokeSessionById(sessions[0]._id);
    }
    return { success: true, message: 'Logged out successfully' };
  }

  @Get('sessions')
  @UseGuards(JwtAuthGuard)
  async getUserSessions(@CurrentUser() user: any) {
    const sessions = await this.userSessionService.getUserSessions(user._id);
    return { sessions };
  }

  @Post('sessions/:sessionId/revoke')
  @UseGuards(JwtAuthGuard)
  async revokeSession(@CurrentUser() user: any, @Body('sessionId') sessionId: string) {
    await this.userSessionService.revokeSessionById(sessionId);
    return { success: true, message: 'Session revoked successfully' };
  }

  @Post('sessions/revoke-all')
  @UseGuards(JwtAuthGuard)
  async revokeAllSessions(@CurrentUser() user: any) {
    await this.userSessionService.revokeAllUserSessions(user._id);
    return { success: true, message: 'All sessions revoked successfully' };
  }
}