import { Injectable, NotFoundException } from '@nestjs/common';
import { NotificationType } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class NotificationsService {
  constructor(private readonly prisma: PrismaService) {}

  async createForUser(
    userId: string,
    type: NotificationType,
    title: string,
    body: string,
    data?: Record<string, string>,
  ) {
    const settings = await this.prisma.userSettings.findUnique({
      where: { userId },
      select: {
        likesNotifications: true,
        matchesNotifications: true,
        messagesNotifications: true,
      },
    });
    const enabled = type === NotificationType.MATCH
      ? settings?.matchesNotifications !== false
      : type === NotificationType.MESSAGE
        ? settings?.messagesNotifications !== false
        : type === NotificationType.LIKE
          ? settings?.likesNotifications !== false
          : true;
    if (!enabled) return null;

    return this.prisma.userNotification.create({
      data: { userId, type, title, body, data: data ?? undefined },
    });
  }

  async registerPushToken(userId: string, token: string) {
    const normalizedToken = token.trim();
    return this.prisma.devicePushToken.upsert({
      where: { token: normalizedToken },
      create: {
        userId,
        token: normalizedToken,
        platform: 'ANDROID',
        enabled: true,
        lastSeenAt: new Date(),
      },
      update: {
        userId,
        platform: 'ANDROID',
        enabled: true,
        lastSeenAt: new Date(),
      },
      select: { id: true, platform: true, enabled: true, lastSeenAt: true },
    });
  }

  async unregisterPushToken(userId: string, token: string) {
    const result = await this.prisma.devicePushToken.updateMany({
      where: { userId, token: token.trim(), enabled: true },
      data: { enabled: false },
    });
    return { updated: result.count };
  }

  async list(userId: string, limit = 30) {
    const take = Math.min(Math.max(Number(limit) || 30, 1), 100);
    const [items, unreadCount] = await Promise.all([
      this.prisma.userNotification.findMany({
        where: { userId },
        orderBy: { createdAt: 'desc' },
        take,
      }),
      this.prisma.userNotification.count({ where: { userId, readAt: null } }),
    ]);
    return { items, unreadCount };
  }

  async markRead(userId: string, notificationId: string) {
    const result = await this.prisma.userNotification.updateMany({
      where: { id: notificationId, userId, readAt: null },
      data: { readAt: new Date() },
    });
    if (result.count === 0) {
      const existing = await this.prisma.userNotification.findFirst({
        where: { id: notificationId, userId },
        select: { id: true },
      });
      if (!existing) throw new NotFoundException('Notification not found.');
    }
    return { updated: result.count };
  }

  async markAllRead(userId: string) {
    const result = await this.prisma.userNotification.updateMany({
      where: { userId, readAt: null },
      data: { readAt: new Date() },
    });
    return { updated: result.count };
  }
}
