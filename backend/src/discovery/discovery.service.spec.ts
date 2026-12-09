import { PrismaService } from '../prisma/prisma.service';
import { DiscoveryService } from './discovery.service';

describe('DiscoveryService', () => {
  const viewerId = '11111111-1111-4111-8111-111111111111';
  const candidateId = '22222222-2222-4222-8222-222222222222';
  let prisma: any;
  let service: DiscoveryService;

  beforeEach(() => {
    prisma = {
      user: {
        findUnique: jest.fn().mockResolvedValue({
          id: viewerId,
          status: 'ACTIVE',
          emailVerifiedAt: new Date(),
          phoneVerifiedAt: null,
          dateOfBirth: new Date('1995-01-01T00:00:00.000Z'),
          profile: { fullName: 'Viewer' },
          faithProfile: { denomination: 'Anglican', faithValues: ['Prayer'] },
          preferences: null,
          settings: null,
        }),
        findMany: jest.fn().mockResolvedValue([{
          id: candidateId,
          status: 'ACTIVE',
          emailVerifiedAt: new Date(),
          phoneVerifiedAt: null,
          dateOfBirth: new Date('1997-01-01T00:00:00.000Z'),
          profile: { fullName: 'Candidate' },
          faithProfile: { denomination: 'Anglican', faithValues: ['Prayer'] },
          preferences: null,
          settings: null,
        }]),
      },
      userBlock: { findMany: jest.fn().mockResolvedValue([]) },
      swipe: { findMany: jest.fn().mockResolvedValue([]) },
    };
    service = new DiscoveryService(prisma as PrismaService);
  });

  it('includes verified members with no settings row using the default visible state', async () => {
    const result = await service.discover(viewerId);
    expect(result.items).toHaveLength(1);
    expect(result.items[0].id).toBe(candidateId);
    expect(prisma.user.findMany).toHaveBeenCalledWith(expect.objectContaining({
      where: expect.objectContaining({
        OR: expect.arrayContaining([
          { settings: { is: null } },
        ]),
      }),
    }));
  });
});
