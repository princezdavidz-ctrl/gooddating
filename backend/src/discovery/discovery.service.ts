import { BadRequestException, ConflictException, Injectable, NotFoundException, Optional } from '@nestjs/common';
import { NotificationType, SwipeType } from '@prisma/client';
import { NotificationsService } from '../notifications/notifications.service';
import { PrismaService } from '../prisma/prisma.service';
import { SwipeAction } from './dto/swipe.dto';

@Injectable()
export class DiscoveryService {
  constructor(
    private readonly prisma: PrismaService,
    @Optional() private readonly notifications?: NotificationsService,
  ) {}

  private age(date: Date, now = new Date()) {
    let age = now.getFullYear() - date.getFullYear();
    const beforeBirthday = now.getMonth() < date.getMonth() ||
      (now.getMonth() === date.getMonth() && now.getDate() < date.getDate());
    if (beforeBirthday) age--;
    return age;
  }

  private overlaps(a: string[], b: string[]) {
    return a.length === 0 || b.length === 0 || a.some((value) => b.includes(value));
  }

  private locationCompatible(preferences: any, ownerProfile: any, candidateProfile: any) {
    const scope = preferences?.locationScope ?? 'GLOBAL';
    if (scope === 'CITY') {
      return (ownerProfile?.city ?? '').trim().toLowerCase() ===
        (candidateProfile?.city ?? '').trim().toLowerCase();
    }
    if (scope === 'COUNTRY') {
      return (ownerProfile?.countryCode ?? 'KE') === (candidateProfile?.countryCode ?? 'KE');
    }
    return true;
  }

  private async context(userId: string) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      include: { profile: true, faithProfile: true, preferences: true, settings: true },
    });
    if (!user || user.status !== 'ACTIVE' || (!user.emailVerifiedAt && !user.phoneVerifiedAt)) {
      throw new NotFoundException('An active, verified account is required for discovery.');
    }
    if (!user.profile || !user.faithProfile) throw new BadRequestException('Complete your personal and faith profiles first.');
    return user;
  }

  private eligibleForEachOther(viewer: any, candidate: any) {
    const viewerAge = this.age(viewer.dateOfBirth);
    const candidateAge = this.age(candidate.dateOfBirth);
    const vp = viewer.preferences;
    const cp = candidate.preferences;
    if (candidateAge < (vp?.minimumAge ?? 18) || candidateAge > (vp?.maximumAge ?? 80)) return false;
    if (viewerAge < (cp?.minimumAge ?? 18) || viewerAge > (cp?.maximumAge ?? 80)) return false;
    if (vp?.denominations?.length && !vp.denominations.includes(candidate.faithProfile.denomination)) return false;
    if (cp?.denominations?.length && !cp.denominations.includes(viewer.faithProfile.denomination)) return false;
    if (!this.overlaps(vp?.faithValues ?? [], candidate.faithProfile.faithValues ?? [])) return false;
    if (!this.overlaps(cp?.faithValues ?? [], viewer.faithProfile.faithValues ?? [])) return false;
    if (vp?.relationshipIntent && cp?.relationshipIntent && vp.relationshipIntent !== cp.relationshipIntent) return false;
    if (!this.locationCompatible(vp, viewer.profile, candidate.profile)) return false;
    if (!this.locationCompatible(cp, candidate.profile, viewer.profile)) return false;
    return true;
  }

  async discover(userId: string, limit = 20, offset = 0) {
    const viewer = await this.context(userId);
    const blocks = await this.prisma.userBlock.findMany({
      where: { OR: [{ blockerId: userId }, { blockedId: userId }] },
      select: { blockerId: true, blockedId: true },
    });
    const blockedIds = blocks.map((b) => b.blockerId === userId ? b.blockedId : b.blockerId);
    const swiped = await this.prisma.swipe.findMany({ where: { actorId: userId }, select: { targetId: true } });
    const excluded = [...new Set([userId, ...blockedIds, ...swiped.map((s) => s.targetId)])];
    const rows = await this.prisma.user.findMany({
      where: {
        id: { notIn: excluded },
        status: 'ACTIVE',
        AND: [
          { OR: [{ emailVerifiedAt: { not: null } }, { phoneVerifiedAt: { not: null } }] },
          { OR: [{ settings: { is: { visibility: 'VISIBLE' } } }, { settings: { is: null } }] },
        ],
        profile: { isNot: null },
        faithProfile: { isNot: null },
      },
      include: { profile: true, faithProfile: true, preferences: true },
      orderBy: { createdAt: 'desc' },
      take: 500,
    });
    const eligible = rows.filter((candidate) => this.age(candidate.dateOfBirth) >= 18 && this.eligibleForEachOther(viewer, candidate));
    const page = eligible.slice(offset, offset + limit);
    return {
      items: page.map((candidate) => ({
        id: candidate.id,
        dateOfBirth: candidate.dateOfBirth,
        age: this.age(candidate.dateOfBirth),
        profile: candidate.profile,
        faithProfile: candidate.faithProfile,
      })),
      pagination: { limit, offset, hasMore: eligible.length > offset + limit },
    };
  }

  async swipe(userId: string, targetUserId: string, action: SwipeAction) {
    if (userId === targetUserId) throw new BadRequestException('You cannot swipe on your own profile.');
    const viewer = await this.context(userId);
    const candidate = await this.prisma.user.findUnique({
      where: { id: targetUserId },
      include: { profile: true, faithProfile: true, preferences: true, settings: true },
    });
    if (!candidate || candidate.status !== 'ACTIVE' || (!candidate.emailVerifiedAt && !candidate.phoneVerifiedAt) ||
      (candidate.settings && candidate.settings.visibility !== 'VISIBLE') || !candidate.profile || !candidate.faithProfile ||
      this.age(candidate.dateOfBirth) < 18 || !this.eligibleForEachOther(viewer, candidate)) {
      throw new NotFoundException('This member is not available for discovery.');
    }
    const block = await this.prisma.userBlock.findFirst({
      where: { OR: [{ blockerId: userId, blockedId: targetUserId }, { blockerId: targetUserId, blockedId: userId }] },
    });
    if (block) throw new NotFoundException('This member is not available for discovery.');
    const previousSwipe = await this.prisma.swipe.findUnique({
      where: { actorId_targetId: { actorId: userId, targetId: targetUserId } },
    });
    await this.prisma.swipe.upsert({
      where: { actorId_targetId: { actorId: userId, targetId: targetUserId } },
      create: { actorId: userId, targetId: targetUserId, type: action as SwipeType },
      update: { type: action as SwipeType },
    });
    if (action !== SwipeAction.LIKE) return { action, matched: false };
    if (previousSwipe?.type !== 'LIKE') {
      try {
        await this.notifications?.createForUser(
          targetUserId,
          NotificationType.LIKE,
          'Someone likes your profile',
          'A Covenant member has liked your profile.',
          { memberId: userId },
        );
      } catch {
        // A notification failure must not undo a persisted swipe.
      }
    }
    const reciprocal = await this.prisma.swipe.findUnique({
      where: { actorId_targetId: { actorId: targetUserId, targetId: userId } },
    });
    if (reciprocal?.type !== 'LIKE') return { action, matched: false };
    const [memberAId, memberBId] = [userId, targetUserId].sort();
    try {
      const match = await this.prisma.match.upsert({
        where: { memberAId_memberBId: { memberAId, memberBId } },
        create: { memberAId, memberBId },
        update: {},
      });
      await Promise.allSettled([
        this.notifications?.createForUser(
          userId,
          NotificationType.MATCH,
          'You have a new match',
          'You and ' + (candidate.profile.fullName ?? 'another member') + ' liked each other.',
          { matchId: match.id },
        ),
        this.notifications?.createForUser(
          targetUserId,
          NotificationType.MATCH,
          'You have a new match',
          'You and ' + (viewer.profile?.fullName ?? 'another member') + ' liked each other.',
          { matchId: match.id },
        ),
      ]);
      return { action, matched: true, match };
    } catch (error) {
      if ((error as { code?: string }).code === 'P2002') throw new ConflictException('Match already exists.');
      throw error;
    }
  }

  async listMatches(userId: string) {
    await this.context(userId);
    const blocks = await this.prisma.userBlock.findMany({ where: { OR: [{ blockerId: userId }, { blockedId: userId }] }, select: { blockerId: true, blockedId: true } });
    const blockedIds = new Set(blocks.map((b) => b.blockerId === userId ? b.blockedId : b.blockerId));
    const rows = await this.prisma.match.findMany({
      where: { OR: [{ memberAId: userId }, { memberBId: userId }] },
      orderBy: { createdAt: 'desc' },
      include: { memberA: { include: { profile: true, faithProfile: true } }, memberB: { include: { profile: true, faithProfile: true } } },
    });
    return rows.filter((match) => {
      const other = match.memberAId === userId ? match.memberB : match.memberA;
      return other.status === 'ACTIVE' && !blockedIds.has(other.id);
    }).map((match) => {
      const other = match.memberAId === userId ? match.memberB : match.memberA;
      return { id: match.id, createdAt: match.createdAt, member: { id: other.id, dateOfBirth: other.dateOfBirth, age: this.age(other.dateOfBirth), profile: other.profile, faithProfile: other.faithProfile } };
    });
  }
}