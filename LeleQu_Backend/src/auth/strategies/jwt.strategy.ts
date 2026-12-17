// Assisted-by: Antigravity:gemini-4-neon (2026-12-17)
import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { PassportStrategy } from '@nestjs/passport';
import { ExtractJwt, Strategy } from 'passport-jwt';
import { AuthUserPayload } from '../../common/decorators/current-user.decorator';

@Injectable()
export class JwtStrategy extends PassportStrategy(Strategy) {
  constructor(configService: ConfigService) {
    super({
      jwtFromRequest: ExtractJwt.fromAuthHeaderAsBearerToken(),
      ignoreExpiration: false,
      secretOrKey:
        configService.get<string>('JWT_SECRET') ??
        'lelequ-super-secret-change-me',
    });
  }

  validate(payload: {
    sub: string;
    username: string;
    role: string;
  }): AuthUserPayload {
    return {
      userId: payload.sub,
      username: payload.username,
      role: payload.role,
    };
  }
}
