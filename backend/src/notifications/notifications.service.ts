import { Injectable, NotFoundException } from '@nestjs/common';
import { NotificationType } from '@prisma/client';
import { createSign } from 'node:crypto';
import { PrismaService } from '../prisma/prisma.service';

type FirebaseServiceAccount = {
  project_id: string;
  client_email: string;
  private_key: string;
  token_uri?: string;
};

@Injectable()
export class NotificationsService {
  private oauthToken?: { value: string; expiresAt: number };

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

    const notification = await this.prisma.userNotification.create({
      data: { userId, type, title, body, data: data ?? undefined },
    });
    // Push delivery is best-effort: a temporary FCM outage must not roll back
    // the in-app notification or the business operation that created it.
    await this.sendPushToUser(userId, title, body, data ?? {}).catch(() => undefined);
    return notification;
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

  private async sendPushToUser(
    userId: string,
    title: string,
    body: string,
    data: Record<string, string>,
  ): Promise<void> {
    const tokens = await this.prisma.devicePushToken.findMany({
      where: { userId, enabled: true, platform: 'ANDROID' },
      select: { id: true, token: true },
    });
    if (!tokens.length) return;

    const account = this.readFirebaseServiceAccount();
    if (!account) return;
    const accessToken = await this.getFirebaseAccessToken(account);
    const endpoint = `https://fcm.googleapis.com/v1/projects/${account.project_id}/messages:send`;

    await Promise.all(tokens.map(async (device) => {
      const response = await fetch(endpoint, {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${accessToken}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          message: {
            token: device.token,
            notification: { title, body },
            data: Object.fromEntries(
              Object.entries(data).map(([key, value]) => [key, String(value)]),
            ),
            android: { priority: 'high' },
          },
        }),
      });
      if (response.ok) return;

      const payload = await response.json().catch(() => ({})) as {
        error?: { status?: string; message?: string };
      };
      const status = payload.error?.status ?? 'UNKNOWN';
      if (status === 'NOT_FOUND' || status === 'UNREGISTERED') {
        await this.prisma.devicePushToken.updateMany({
          where: { id: device.id },
          data: { enabled: false },
        });
      }
      // Do not log device tokens, credentials, or raw FCM response bodies.
      console.error(`Covenant FCM delivery failed (HTTP ${response.status}, ${status}).`);
    }));
  }

  private readFirebaseServiceAccount(): FirebaseServiceAccount | null {
    const raw = process.env.FIREBASE_SERVICE_ACCOUNT_JSON;
    const encoded = process.env.FIREBASE_SERVICE_ACCOUNT_JSON_BASE64;
    if (!raw && !encoded) return null;
    try {
      const json = raw ?? Buffer.from(encoded!, 'base64').toString('utf8');
      const account = JSON.parse(json) as FirebaseServiceAccount;
      if (!account.project_id || !account.client_email || !account.private_key) {
        throw new Error('Firebase service-account fields are incomplete.');
      }
      return account;
    } catch {
      console.error('Covenant FCM is disabled: Firebase service-account configuration is invalid.');
      return null;
    }
  }

  private async getFirebaseAccessToken(account: FirebaseServiceAccount): Promise<string> {
    if (this.oauthToken && this.oauthToken.expiresAt > Date.now() + 60_000) {
      return this.oauthToken.value;
    }
    const now = Math.floor(Date.now() / 1000);
    const encode = (value: unknown) => Buffer.from(JSON.stringify(value)).toString('base64url');
    const unsigned = [
      encode({ alg: 'RS256', typ: 'JWT' }),
      encode({
        iss: account.client_email,
        scope: 'https://www.googleapis.com/auth/firebase.messaging',
        aud: account.token_uri || 'https://oauth2.googleapis.com/token',
        iat: now,
        exp: now + 3600,
      }),
    ].join('.');
    const signature = createSign('RSA-SHA256')
      .update(unsigned)
      .end()
      .sign(account.private_key, 'base64url');
    const assertion = `${unsigned}.${signature}`;
    const tokenUri = account.token_uri || 'https://oauth2.googleapis.com/token';
    const response = await fetch(tokenUri, {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: new URLSearchParams({
        grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
        assertion,
      }),
    });
    if (!response.ok) {
      console.error(`Covenant FCM OAuth failed (HTTP ${response.status}).`);
      throw new Error('Unable to obtain Firebase messaging access token.');
    }
    const result = await response.json() as { access_token: string; expires_in?: number };
    this.oauthToken = {
      value: result.access_token,
      expiresAt: Date.now() + (result.expires_in ?? 3600) * 1000,
    };
    return this.oauthToken.value;
  }
}
