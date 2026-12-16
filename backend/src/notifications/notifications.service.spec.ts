import { NotFoundException } from '@nestjs/common';
import { NotificationType } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { NotificationsService } from './notifications.service';

describe('NotificationsService', () => {
  let prisma: any;
  let service: NotificationsService;

  beforeEach(() => {
    prisma = {
      userSettings: { findUnique: jest.fn().mockResolvedValue(null) },
      devicePushToken: {
        upsert: jest.fn().mockResolvedValue({ id: 'push-token-1', enabled: true }),
        findMany: jest.fn().mockResolvedValue([]),
        updateMany: jest.fn().mockResolvedValue({ count: 1 }),
      },
      userNotification: {
        create: jest.fn().mockResolvedValue({ id: 'notification-1' }),
        findMany: jest.fn().mockResolvedValue([]),
        count: jest.fn().mockResolvedValue(0),
        updateMany: jest.fn().mockResolvedValue({ count: 1 }),
        findFirst: jest.fn().mockResolvedValue({ id: 'notification-1' }),
      },
    };
    service = new NotificationsService(prisma as PrismaService);
  });

  it('registers an Android push token and reassigns it to the authenticated member', async () => {
    await service.registerPushToken('user-1', '  a-valid-device-push-token-value  ');
    expect(prisma.devicePushToken.upsert).toHaveBeenCalledWith(expect.objectContaining({
      where: { token: 'a-valid-device-push-token-value' },
      create: expect.objectContaining({ userId: 'user-1', platform: 'ANDROID', enabled: true }),
      update: expect.objectContaining({ userId: 'user-1', enabled: true }),
    }));
  });

  it('unregisters only the requesting member device token', async () => {
    await service.unregisterPushToken('user-1', 'device-token-value');
    expect(prisma.devicePushToken.updateMany).toHaveBeenCalledWith({
      where: { userId: 'user-1', token: 'device-token-value', enabled: true },
      data: { enabled: false },
    });
  });

  it('stores a match notification when the preference is enabled by default', async () => {
    await service.createForUser('user-1', NotificationType.MATCH, 'New match', 'You matched.');
    expect(prisma.userNotification.create).toHaveBeenCalledWith(expect.objectContaining({
      data: expect.objectContaining({ userId: 'user-1', type: NotificationType.MATCH }),
    }));
  });

  it('does not store a message notification when the member disabled them', async () => {
    prisma.userSettings.findUnique.mockResolvedValue({ messagesNotifications: false });
    const result = await service.createForUser('user-1', NotificationType.MESSAGE, 'New message', 'Hello');
    expect(result).toBeNull();
    expect(prisma.userNotification.create).not.toHaveBeenCalled();
  });

  it('marks only notifications belonging to the requesting member', async () => {
    await service.markRead('user-1', 'notification-1');
    expect(prisma.userNotification.updateMany).toHaveBeenCalledWith(expect.objectContaining({
      where: { id: 'notification-1', userId: 'user-1', readAt: null },
    }));
  });

  it('does not expose another member notification', async () => {
    prisma.userNotification.updateMany.mockResolvedValue({ count: 0 });
    prisma.userNotification.findFirst.mockResolvedValue(null);
    await expect(service.markRead('user-1', 'other-user-notification'))
      .rejects.toBeInstanceOf(NotFoundException);
  });
});
