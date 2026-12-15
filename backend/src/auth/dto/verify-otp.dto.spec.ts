import { validate } from 'class-validator';
import { VerifyOtpDto } from './verify-otp.dto';

describe('VerifyOtpDto', () => {
  const challengeId = '22222222-2222-4222-8222-222222222222';

  it('accepts the five-digit temporary OTP', async () => {
    const dto = Object.assign(new VerifyOtpDto(), { challengeId, code: '11112' });
    await expect(validate(dto)).resolves.toHaveLength(0);
  });

  it('continues to accept normal six-digit production OTPs', async () => {
    const dto = Object.assign(new VerifyOtpDto(), { challengeId, code: '123456' });
    await expect(validate(dto)).resolves.toHaveLength(0);
  });

  it('rejects OTPs outside five or six digits', async () => {
    const dto = Object.assign(new VerifyOtpDto(), { challengeId, code: '1234' });
    await expect(validate(dto)).resolves.not.toHaveLength(0);
  });
});
