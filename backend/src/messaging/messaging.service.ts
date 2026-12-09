import { ForbiddenException, Injectable, NotFoundException, BadRequestException, Optional } from '@nestjs/common';
import { NotificationType } from '@prisma/client';
import { NotificationsService } from '../notifications/notifications.service';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class MessagingService {
  constructor(
    private readonly prisma: PrismaService,
    @Optional() private readonly notifications?: NotificationsService,
  ) {}

  private async assertActiveMember(userId: string): Promise<void> {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      select: { status: true, emailVerifiedAt: true, phoneVerifiedAt: true },
    });
    if (!user || user.status !== 'ACTIVE' || (!user.emailVerifiedAt && !user.phoneVerifiedAt)) {
      throw new ForbiddenException('An active, verified account is required to use messaging.');
    }
  }

  private async assertMatchAccess(userId: string, matchId: string) {
    await this.assertActiveMember(userId);
    const match = await this.prisma.match.findUnique({
      where: { id: matchId },
      include: { memberA: { select: { status: true } }, memberB: { select: { status: true } } },
    });
    if (!match || (match.memberAId !== userId && match.memberBId !== userId)) {
      throw new NotFoundException('Mutual match not found.');
    }
    if (match.memberA.status !== 'ACTIVE' || match.memberB.status !== 'ACTIVE') {
      throw new ForbiddenException('Messaging is unavailable for this match.');
    }
    const block = await this.prisma.userBlock.findFirst({
      where: { OR: [
        { blockerId: match.memberAId, blockedId: match.memberBId },
        { blockerId: match.memberBId, blockedId: match.memberAId },
      ] },
      select: { id: true },
    });
    if (block) throw new ForbiddenException('Messaging is unavailable because a member has blocked the other.');
    return match;
  }

  async openConversation(userId: string, matchId: string) {
    const match = await this.assertMatchAccess(userId, matchId);
    const conversation = await this.prisma.conversation.upsert({
      where: { matchId },
      create: { matchId, memberAId: match.memberAId, memberBId: match.memberBId },
      update: {},
      include: { memberA: { include: { profile: true } }, memberB: { include: { profile: true } } },
    });
    return this.presentConversation(conversation, userId);
  }

  async listConversations(userId: string) {
    await this.assertActiveMember(userId);
    const rows = await this.prisma.conversation.findMany({
      where: { OR: [{ memberAId: userId }, { memberBId: userId }] },
      orderBy: { updatedAt: 'desc' },
      include: {
        memberA: { include: { profile: true } },
        memberB: { include: { profile: true } },
        match: { select: { memberA: { select: { status: true } }, memberB: { select: { status: true } } } },
        messages: { orderBy: { createdAt: 'desc' }, take: 1 },
      },
    });
    const blocks = await this.prisma.userBlock.findMany({
      where: { OR: [{ blockerId: userId }, { blockedId: userId }] },
      select: { blockerId: true, blockedId: true },
    });
    const blockedIds = new Set(blocks.map((block) => block.blockerId === userId ? block.blockedId : block.blockerId));
    return rows.filter((row) => {
      const otherId = row.memberAId === userId ? row.memberBId : row.memberAId;
      return row.match.memberA.status === 'ACTIVE' && row.match.memberB.status === 'ACTIVE' && !blockedIds.has(otherId);
    }).map((row) => this.presentConversation(row, userId));
  }

  async getMessages(userId: string, conversationId: string, limit = 50, before?: string) {
    const conversation = await this.getAuthorizedConversation(userId, conversationId);
    if (before && Number.isNaN(new Date(before).getTime())) {
      throw new BadRequestException('before must be a valid ISO date-time.');
    }
    const rows = await this.prisma.message.findMany({
      where: { conversationId: conversation.id, ...(before ? { createdAt: { lt: new Date(before) } } : {}) },
      orderBy: { createdAt: 'desc' },
      take: limit,
      include: { sender: { select: { id: true } } },
    });
    return { items: rows.reverse(), pagination: { limit, hasMore: rows.length === limit } };
  }

  async sendMessage(userId: string, conversationId: string, body: string) {
    const conversation = await this.getAuthorizedConversation(userId, conversationId);
    const normalized = body.trim();
    if (!normalized) throw new BadRequestException('Message cannot be empty.');
    if (normalized.length > 2000) throw new BadRequestException('Message exceeds 2000 characters.');
    const message = await this.prisma.$transaction(async (tx) => {
      const block = await tx.userBlock.findFirst({
        where: { OR: [
          { blockerId: conversation.memberAId, blockedId: conversation.memberBId },
          { blockerId: conversation.memberBId, blockedId: conversation.memberAId },
        ] },
        select: { id: true },
      });
      if (block) throw new ForbiddenException('Messaging is unavailable because a member has blocked the other.');
      const created = await tx.message.create({
        data: { conversationId: conversation.id, senderId: userId, body: normalized },
      });
      await tx.conversation.update({ where: { id: conversation.id }, data: { updatedAt: new Date() } });
      return created;
    });
    const recipientId = conversation.memberAId === userId ? conversation.memberBId : conversation.memberAId;
    try {
      await this.notifications?.createForUser(
        recipientId,
        NotificationType.MESSAGE,
        'New message',
        normalized.length > 120 ? normalized.slice(0, 117) + '…' : normalized,
        { conversationId: conversation.id },
      );
    } catch {
      // A notification failure must not undo a successfully persisted message.
    }
    return message;
  }

  async markDelivered(userId: string, conversationId: string) {
    const conversation = await this.getAuthorizedConversation(userId, conversationId);
    const result = await this.prisma.message.updateMany({
      where: { conversationId: conversation.id, senderId: { not: userId }, deliveredAt: null },
      data: { deliveredAt: new Date() },
    });
    return { updated: result.count };
  }

  async markRead(userId: string, conversationId: string) {
    const conversation = await this.getAuthorizedConversation(userId, conversationId);
    const settings = await this.prisma.userSettings.findUnique({
      where: { userId }, select: { readReceipts: true },
    });
    const now = new Date();
    const result = await this.prisma.message.updateMany({
      where: { conversationId: conversation.id, senderId: { not: userId }, seenAt: null },
      data: {
        seenAt: now,
        deliveredAt: now,
        ...(settings?.readReceipts === false ? {} : { readAt: now }),
      },
    });
    return { updated: result.count, readReceiptsEnabled: settings?.readReceipts !== false };
  }

  async assertConversationAccess(userId: string, conversationId: string): Promise<void> {
    await this.getAuthorizedConversation(userId, conversationId);
  }

  private async getAuthorizedConversation(userId: string, conversationId: string) {
    const conversation = await this.prisma.conversation.findUnique({ where: { id: conversationId } });
    if (!conversation || (conversation.memberAId !== userId && conversation.memberBId !== userId)) {
      throw new NotFoundException('Conversation not found.');
    }
    await this.assertMatchAccess(userId, conversation.matchId);
    return conversation;
  }

  private presentConversation(row: any, userId: string) {
    const other = row.memberAId === userId ? row.memberB : row.memberA;
    const latest = row.messages?.[0] ?? null;
    return {
      id: row.id,
      matchId: row.matchId,
      updatedAt: row.updatedAt,
      member: other ? {
        id: other.id,
        fullName: other.profile?.fullName ?? 'Covenant member',
        city: other.profile?.city ?? null,
      } : null,
      latestMessage: latest ? {
        id: latest.id,
        senderId: latest.senderId,
        body: latest.body,
        createdAt: latest.createdAt,
        deliveredAt: latest.deliveredAt,
        readAt: latest.readAt,
      } : null,
    };
  }
}
