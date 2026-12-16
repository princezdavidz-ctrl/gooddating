import { Test, TestingModule } from '@nestjs/testing';
import { AuthController } from './auth.controller';
import { AuthService } from './auth.service';
import { JwtService } from '@nestjs/jwt';
import { AccessTokenGuard } from './access-token.guard';
import { PrismaService } from '../prisma/prisma.service';

describe('AuthController', () => {
  let controller: AuthController;
  const auth = {
    register: jest.fn(), login: jest.fn(), resendOtp: jest.fn(), verifyOtp: jest.fn(),
    refresh: jest.fn(), logout: jest.fn(), me: jest.fn(), requestPasswordReset: jest.fn(),
    confirmPasswordReset: jest.fn(), requestAccountDeletion: jest.fn(),
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [AuthController],
      providers: [
        { provide: AuthService, useValue: auth },
        { provide: JwtService, useValue: { verifyAsync: jest.fn() } },
        { provide: PrismaService, useValue: {} },
        { provide: AccessTokenGuard, useValue: { canActivate: jest.fn().mockResolvedValue(true) } },
      ],
    }).compile();
    controller = module.get(AuthController);
    jest.clearAllMocks();
  });

  it('forwards registration requests', async () => {
    const dto = { email: 'member@example.com', password: 'secure-password', dateOfBirth: '1990-01-01', termsAccepted: true, privacyAccepted: true };
    auth.register.mockResolvedValue({ challengeId: 'challenge' });
    await expect(controller.register(dto)).resolves.toEqual({ challengeId: 'challenge' });
    expect(auth.register).toHaveBeenCalledWith(dto);
  });

  it('forwards password reset requests', async () => {
    auth.requestPasswordReset.mockResolvedValue({ message: 'If an active account exists, a code has been sent.' });
    await expect(controller.requestPasswordReset({ email: 'member@example.com' })).resolves.toEqual({ message: 'If an active account exists, a code has been sent.' });
  });

  it('forwards password reset confirmation', async () => {
    auth.confirmPasswordReset.mockResolvedValue({ message: 'Password reset successful.' });
    const dto = { challengeId: '00000000-0000-4000-8000-000000000001', code: '123456', newPassword: 'new-secure-password' };
    await expect(controller.confirmPasswordReset(dto)).resolves.toEqual({ message: 'Password reset successful.' });
  });

  it('forwards OTP resend requests', async () => {
    auth.resendOtp.mockResolvedValue({ challengeId: 'next-challenge' });
    await expect(controller.resendOtp({ challengeId: '00000000-0000-4000-8000-000000000001' })).resolves.toEqual({ challengeId: 'next-challenge' });
  });

  it('forwards OTP verification', async () => {
    const dto = { challengeId: '00000000-0000-4000-8000-000000000001', code: '123456' };
    auth.verifyOtp.mockResolvedValue({ accessToken: 'access' });
    await expect(controller.verifyOtp(dto)).resolves.toEqual({ accessToken: 'access' });
  });

  it('forwards the authenticated account deletion request', async () => {
    auth.requestAccountDeletion.mockResolvedValue({ message: 'Account deletion requested.' });
    const req = { user: { id: 'member-id' } } as any;
    await expect(controller.requestAccountDeletion(req)).resolves.toEqual({ message: 'Account deletion requested.' });
    expect(auth.requestAccountDeletion).toHaveBeenCalledWith('member-id');
  });
});
