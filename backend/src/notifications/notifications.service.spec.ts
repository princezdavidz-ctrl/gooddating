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
