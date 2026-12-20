import { Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import {
  OnGatewayConnection,
  OnGatewayDisconnect,
  WebSocketGateway,
  WebSocketServer,
} from '@nestjs/websockets';
import { Server, Socket } from 'socket.io';

export interface NewOrderNotificationPayload {
  notificationId: string;
  orderId: string;
  orderNumber: string;
  title: string;
  message: string;
  customerName: string;
  weightKg: number;
  totalAmount: number;
  isRead: boolean;
  createdAt: Date | string;
}

@WebSocketGateway({
  namespace: '/notifications',
  cors: {
    origin: true,
    credentials: true,
  },
})
export class NotificationsGateway
  implements OnGatewayConnection, OnGatewayDisconnect
{
  @WebSocketServer()
  server!: Server;

  private readonly logger = new Logger(NotificationsGateway.name);

  constructor(
    private readonly jwtService: JwtService,
    private readonly configService: ConfigService,
  ) {}

  async handleConnection(client: Socket) {
    try {
      const token = this.extractToken(client);
      if (!token) {
        this.logger.warn(`Socket ${client.id} ditolak: token tidak ditemukan.`);
        client.disconnect(true);
        return;
      }

      const secret =
        this.configService.get<string>('JWT_SECRET') ??
        'lelequ-super-secret-change-me';
      const payload = await this.jwtService.verifyAsync<{
        sub: string;
        username: string;
        role: string;
      }>(token, { secret });

      client.data.user = {
        userId: payload.sub,
        username: payload.username,
        role: payload.role,
      };

      await client.join(`user:${payload.sub}`);
      await client.join(`role:${payload.role}`);

      this.logger.log(
        `Socket connected: ${client.id} -> user:${payload.sub} (${payload.role})`,
      );
    } catch (error) {
      this.logger.warn(
        `Socket ${client.id} gagal autentikasi JWT: ${(error as Error).message}`,
      );
      client.disconnect(true);
    }
  }

  handleDisconnect(client: Socket) {
    this.logger.log(`Socket disconnected: ${client.id}`);
  }

  emitNewOrderNotification(
    targetUserId: string,
    payload: NewOrderNotificationPayload,
  ) {
    if (!this.server) return;
    this.server
      .to(`user:${targetUserId}`)
      .emit('new_order_notification', payload);
  }

  emitUserNotification(
    targetUserId: string,
    eventName: string,
    payload: Record<string, unknown>,
  ) {
    if (!this.server) return;
    this.server.to(`user:${targetUserId}`).emit(eventName, payload);
  }

  private extractToken(client: Socket): string | null {
    const authToken = client.handshake.auth?.token;
    if (typeof authToken === 'string' && authToken.trim().length > 0) {
      return authToken.replace(/^Bearer\s+/i, '').trim();
    }

    const headerAuth = client.handshake.headers?.authorization;
    if (typeof headerAuth === 'string' && headerAuth.startsWith('Bearer ')) {
      return headerAuth.slice(7).trim();
    }

    const queryToken = client.handshake.query?.token;
    if (typeof queryToken === 'string' && queryToken.trim().length > 0) {
      return queryToken.replace(/^Bearer\s+/i, '').trim();
    }

    return null;
  }
}
