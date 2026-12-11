import { UnauthorizedException } from '@nestjs/common';
import { ExecutionContext } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { AccountStatus } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { AccessTokenGuard } from './access-token.guard';

describe('AccessTokenGuard', () => {
  const request: any = { headers: { authorization: 'Bearer access-token' } };
  const context = {
    switchToHttp: () => ({ getRequest: () => request }),
  } as ExecutionContext;
  const jwt = { verifyAsync: jest.fn() };
  const prisma = { user: { findUnique: jest.fn() } };

  beforeEach(() => {
    request.headers.authorization = 'Bearer access-token';
    request.user = undefined;
    jest.clearAllMocks();
  });

  it('allows an active account and attaches its identity', async () => {
    jwt.verifyAsync.mockResolvedValue({ sub: 'member-id', email: 'member@example.com', type: 'access' });
    prisma.user.findUnique.mockResolvedValue({ id: 'member-id', status: AccountStatus.ACTIVE });
    const guard = new AccessTokenGuard(jwt as unknown as JwtService, prisma as unknown as PrismaService);

    await expect(guard.canActivate(context)).resolves.toBe(true);
    expect(request.user).toEqual({ id: 'member-id', email: 'member@example.com' });
  });

  it('rejects a valid token belonging to a deletion-requested account', async () => {
    jwt.verifyAsync.mockResolvedValue({ sub: 'member-id', type: 'access' });
    prisma.user.findUnique.mockResolvedValue({ id: 'member-id', status: AccountStatus.DELETION_REQUESTED });
    const guard = new AccessTokenGuard(jwt as unknown as JwtService, prisma as unknown as PrismaService);

    await expect(guard.canActivate(context)).rejects.toBeInstanceOf(UnauthorizedException);
  });

  it('rejects requests without a bearer token', async () => {
    request.headers.authorization = undefined;
    const guard = new AccessTokenGuard(jwt as unknown as JwtService, prisma as unknown as PrismaService);
    await expect(guard.canActivate(context)).rejects.toBeInstanceOf(UnauthorizedException);
  });
});
