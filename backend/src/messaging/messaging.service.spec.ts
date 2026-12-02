import { ForbiddenException, NotFoundException } from '@nestjs/common';
import { MessagingService } from './messaging.service';
import { PrismaService } from '../prisma/prisma.service';

describe('MessagingService', () => {
  const userId = '11111111-1111-4111-8111-111111111111';
  const otherId = '22222222-2222-4222-8222-222222222222';
  const conversationId = '33333333-3333-4333-8333-333333333333';
  const matchId = '44444444-4444-4444-8444-444444444444';

  let prisma: any;
  let service: MessagingService;

  beforeEach(() => {
    const tx = {
      userBlock: { findFirst: jest.fn().mockResolvedValue(null) },
      message: { create: jest.fn().mockResolvedValue({ id: 'message-1', body: 'Hello', senderId: userId }) },
      conversation: { update: jest.fn().mockResolvedValue({}) },
    };
    prisma = {
      user: { findUnique: jest.fn().mockResolvedValue({ status: 'ACTIVE', emailVerifiedAt: new Date(), phoneVerifiedAt: null }) },
      userSettings: { findUnique: jest.fn().mockResolvedValue({ readReceipts: true }) },
      match: { findUnique: jest.fn().mockResolvedValue({ id: matchId, memberAId: userId, memberBId: otherId, memberA: { status: 'ACTIVE' }, memberB: { status: 'ACTIVE' } }) },
      userBlock: { findFirst: jest.fn().mockResolvedValue(null) },
      conversation: { findUnique: jest.fn().mockResolvedValue({ id: conversationId, matchId, memberAId: userId, memberBId: otherId }) },
      message: { updateMany: jest.fn().mockResolvedValue({ count: 1 }) },
      $transaction: jest.fn((callback) => callback(tx)),
      tx,
    };
    service = new MessagingService(prisma as PrismaService);
  });

  it('persists a trimmed message only after confirming mutual-match access', async () => {
    const result = await service.sendMessage(userId, conversationId, '  Hello  ');
    expect(result.body).toBe('Hello');
    expect(prisma.tx.message.create).toHaveBeenCalledWith({
      data: { conversationId, senderId: userId, body: 'Hello' },
    });
    expect(prisma.tx.conversation.update).toHaveBeenCalled();
  });

  it('rejects a member who is not part of the conversation', async () => {
    prisma.conversation.findUnique.mockResolvedValue({
      id: conversationId, matchId, memberAId: otherId, memberBId: '55555555-5555-4555-8555-555555555555',
    });
    await expect(service.sendMessage(userId, conversationId, 'Hello')).rejects.toBeInstanceOf(NotFoundException);
  });

  it('rejects messaging when either matched member has blocked the other', async () => {
    prisma.userBlock.findFirst.mockResolvedValue({ id: 'block-1' });
    await expect(service.sendMessage(userId, conversationId, 'Hello')).rejects.toBeInstanceOf(ForbiddenException);
  });

  it('rejects empty messages', async () => {
    await expect(service.sendMessage(userId, conversationId, '   ')).rejects.toThrow('Message cannot be empty.');
  });

  it('records read receipts only for messages sent by the other member', async () => {
    const result = await service.markRead(userId, conversationId);
    expect(result.updated).toBe(1);
    expect(result.readReceiptsEnabled).toBe(true);
    expect(prisma.message.updateMany).toHaveBeenCalledWith(expect.objectContaining({
      where: expect.objectContaining({ conversationId, senderId: { not: userId }, seenAt: null }),
      data: expect.objectContaining({ seenAt: expect.any(Date), readAt: expect.any(Date) }),
    }));
  });

  it('keeps read timestamps private when the recipient disables read receipts', async () => {
    prisma.userSettings.findUnique.mockResolvedValue({ readReceipts: false });
    const result = await service.markRead(userId, conversationId);
    expect(result.readReceiptsEnabled).toBe(false);
    const update = prisma.message.updateMany.mock.calls[0][0];
    expect(update.data.seenAt).toBeInstanceOf(Date);
    expect(update.data).not.toHaveProperty('readAt');
  });
});

