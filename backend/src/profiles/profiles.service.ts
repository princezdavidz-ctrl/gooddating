import { ConflictException, Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { UpdateProfileDto } from './dto/update-profile.dto';
import { UpdateFaithDto } from './dto/update-faith.dto';
import { UpdatePreferencesDto } from './dto/update-preferences.dto';
import { UpdateSettingsDto } from './dto/update-settings.dto';

@Injectable()
export class ProfilesService {
  constructor(private readonly prisma: PrismaService) {}

  async getMe(userId: string) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      select: { id: true, email: true, phoneNumber: true, dateOfBirth: true, status: true, profile: true, faithProfile: true, preferences: true, settings: true },
    });
    if (!user) throw new NotFoundException('Account not found.');
    const missingFields: string[] = [];
    if (!user.profile?.fullName) missingFields.push('fullName');
    if (!user.profile?.gender) missingFields.push('gender');
    if (!user.profile?.city) missingFields.push('city');
    if (!user.faithProfile?.denomination) missingFields.push('denomination');
    return { ...user, completion: { percent: Math.round(((4 - missingFields.length) / 4) * 100), isComplete: missingFields.length === 0, missingFields } };
  }

  async updateProfile(userId: string, dto: UpdateProfileDto) {
    return this.prisma.profile.upsert({
      where: { userId },
      create: { userId, fullName: dto.fullName.trim(), gender: dto.gender, city: dto.city.trim(), countryCode: (dto.countryCode ?? 'KE').toUpperCase(), bio: dto.bio?.trim() || null },
      update: { fullName: dto.fullName.trim(), gender: dto.gender, city: dto.city.trim(), ...(dto.countryCode ? { countryCode: dto.countryCode.toUpperCase() } : {}), bio: dto.bio?.trim() || null },
    });
  }

  async getFaith(userId: string) {
    const value = await this.prisma.faithProfile.findUnique({ where: { userId } });
    return value ?? { denomination: null, churchAttendance: null, faithValues: [] };
  }
  async updateFaith(userId: string, dto: UpdateFaithDto) {
    return this.prisma.faithProfile.upsert({
      where: { userId },
      create: { userId, denomination: dto.denomination.trim(), churchAttendance: dto.churchAttendance?.trim() || null, faithValues: dto.faithValues ?? [] },
      update: { denomination: dto.denomination.trim(), churchAttendance: dto.churchAttendance?.trim() || null, faithValues: dto.faithValues ?? [] },
    });
  }

  async getPreferences(userId: string) {
    return (await this.prisma.partnerPreference.findUnique({ where: { userId } })) ?? { minimumAge: 18, maximumAge: 80, locationScope: 'COUNTRY', allowLongDistance: false, denominations: [], faithValues: [], relationshipIntent: 'MARRIAGE', marriageTimeline: null, churchImportance: null };
  }
  async updatePreferences(userId: string, dto: UpdatePreferencesDto) {
    const current = await this.prisma.partnerPreference.findUnique({ where: { userId } });
    const minimumAge = dto.minimumAge ?? current?.minimumAge ?? 18;
    const maximumAge = dto.maximumAge ?? current?.maximumAge ?? 80;
    if (minimumAge > maximumAge) throw new BadRequestException('minimumAge must not exceed maximumAge.');
    return this.prisma.partnerPreference.upsert({
      where: { userId },
      create: { userId, ...dto },
      update: { ...dto },
    });
  }

  async getSettings(userId: string) {
    return (await this.prisma.userSettings.findUnique({ where: { userId } })) ?? { visibility: 'VISIBLE', showOnlineStatus: false, readReceipts: true, likesNotifications: true, matchesNotifications: true, messagesNotifications: true };
  }
  async updateSettings(userId: string, dto: UpdateSettingsDto) {
    return this.prisma.userSettings.upsert({ where: { userId }, create: { userId, ...dto }, update: { ...dto } });
  }

  async listBlocks(userId: string) {
    return this.prisma.userBlock.findMany({ where: { blockerId: userId }, orderBy: { createdAt: 'desc' }, select: { blockedId: true, reason: true, createdAt: true, blocked: { select: { profile: { select: { fullName: true, city: true } } } } } });
  }
  async createBlock(userId: string, blockedUserId: string, reason?: string) {
    if (userId === blockedUserId) throw new BadRequestException('You cannot block your own account.');
    const target = await this.prisma.user.findUnique({ where: { id: blockedUserId }, select: { id: true, status: true } });
    if (!target || target.status === 'DELETED') throw new NotFoundException('Member not found.');
    try {
      return await this.prisma.userBlock.create({ data: { blockerId: userId, blockedId: blockedUserId, reason: reason?.trim() || null } });
    } catch (error) {
      if ((error as { code?: string }).code === 'P2002') throw new ConflictException('This member is already blocked.');
      throw error;
    }
  }
  async removeBlock(userId: string, blockedUserId: string) {
    const result = await this.prisma.userBlock.deleteMany({ where: { blockerId: userId, blockedId: blockedUserId } });
    if (!result.count) throw new NotFoundException('Blocked member not found.');
    return { removed: true };
  }
}