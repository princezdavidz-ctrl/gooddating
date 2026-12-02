import { ConnectedSocket, MessageBody, OnGatewayConnection, OnGatewayDisconnect, SubscribeMessage, WebSocketGateway, WebSocketServer } from '@nestjs/websockets';
import { JwtService } from '@nestjs/jwt';
import { Logger } from '@nestjs/common';
import { Server, Socket } from 'socket.io';
import { ConfigService } from '@nestjs/config';
import { MessagingService } from './messaging.service';

type AuthenticatedSocket = Socket & { data: { userId?: string } };

@WebSocketGateway({
  namespace: '/messaging',
  cors: { origin: process.env.CORS_ORIGINS?.split(',').map((value) => value.trim()) ?? false, credentials: true },
})
export class MessagingGateway implements OnGatewayConnection, OnGatewayDisconnect {
  @WebSocketServer() server!: Server;
  private readonly logger = new Logger(MessagingGateway.name);

  constructor(
    private readonly jwt: JwtService,
    private readonly config: ConfigService,
    private readonly messaging: MessagingService,
  ) {}

  async handleConnection(client: AuthenticatedSocket): Promise<void> {
    const token = client.handshake.auth?.token as string | undefined;
    if (!token) {
      client.disconnect(true);
      return;
    }
    try {
      const payload = await this.jwt.verifyAsync(token, {
        secret: this.config.getOrThrow<string>('JWT_ACCESS_SECRET'),
      });
      if (payload.type !== 'access' || typeof payload.sub !== 'string') throw new Error('Invalid access token');
      client.data.userId = payload.sub;
      await client.join(this.userRoom(payload.sub));
    } catch {
      client.disconnect(true);
    }
  }

  handleDisconnect(client: AuthenticatedSocket): void {
    if (client.data.userId) this.logger.debug(`Messaging socket disconnected for account ${client.data.userId}`);
  }

  @SubscribeMessage('conversation:join')
  async joinConversation(@ConnectedSocket() client: AuthenticatedSocket, @MessageBody() payload: { conversationId?: string }) {
    const userId = client.data.userId;
    if (!userId || !payload?.conversationId) return { event: 'error', data: { message: 'Invalid conversation request.' } };
    await this.messaging.assertConversationAccess(userId, payload.conversationId);
    await client.join(this.conversationRoom(payload.conversationId));
    const delivery = await this.messaging.markDelivered(userId, payload.conversationId);
    if (delivery.updated > 0) {
      this.server.to(this.conversationRoom(payload.conversationId)).emit('message:delivered', {
        conversationId: payload.conversationId, recipientId: userId, updated: delivery.updated,
      });
    }
    return { event: 'conversation:joined', data: { conversationId: payload.conversationId } };
  }

  @SubscribeMessage('message:send')
  async sendMessage(@ConnectedSocket() client: AuthenticatedSocket, @MessageBody() payload: { conversationId?: string; body?: string }) {
    const userId = client.data.userId;
    if (!userId || !payload?.conversationId || typeof payload.body !== 'string') {
      return { event: 'error', data: { message: 'Invalid message request.' } };
    }
    const message = await this.messaging.sendMessage(userId, payload.conversationId, payload.body);
    this.server.to(this.conversationRoom(payload.conversationId)).emit('message:new', message);
    return { event: 'message:accepted', data: message };
  }

  @SubscribeMessage('message:delivered')
  async markDelivered(@ConnectedSocket() client: AuthenticatedSocket, @MessageBody() payload: { conversationId?: string }) {
    const userId = client.data.userId;
    if (!userId || !payload?.conversationId) return { event: 'error', data: { message: 'Invalid delivery receipt request.' } };
    const result = await this.messaging.markDelivered(userId, payload.conversationId);
    this.server.to(this.conversationRoom(payload.conversationId)).emit('message:delivered', {
      conversationId: payload.conversationId, recipientId: userId, updated: result.updated,
    });
    return { event: 'message:delivered:accepted', data: result };
  }

  @SubscribeMessage('message:read')
  async markRead(@ConnectedSocket() client: AuthenticatedSocket, @MessageBody() payload: { conversationId?: string }) {
    const userId = client.data.userId;
    if (!userId || !payload?.conversationId) return { event: 'error', data: { message: 'Invalid read receipt request.' } };
    const result = await this.messaging.markRead(userId, payload.conversationId);
    if (result.readReceiptsEnabled) {
      this.server.to(this.conversationRoom(payload.conversationId)).emit('message:read', {
        conversationId: payload.conversationId, readerId: userId, updated: result.updated,
      });
    }
    return { event: 'message:read:accepted', data: result };
  }

  private userRoom(userId: string) { return `user:${userId}`; }
  private conversationRoom(conversationId: string) { return `conversation:${conversationId}`; }
}
