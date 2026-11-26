import { Injectable, ServiceUnavailableException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import * as nodemailer from 'nodemailer';

@Injectable()
export class EmailOtpService {
  constructor(private readonly config: ConfigService) {}

  async send(destination: string, code: string): Promise<void> {
    const host = this.config.get<string>('SMTP_HOST');
    const user = this.config.get<string>('SMTP_USER');
    const password = this.config.get<string>('SMTP_PASSWORD');
    if (!host || !user || !password) {
      throw new ServiceUnavailableException('Email verification is temporarily unavailable.');
    }

    const port = Number(this.config.get<string>('SMTP_PORT', '587'));
    const transport = nodemailer.createTransport({
      host,
      port,
      secure: this.config.get<string>('SMTP_SECURE', 'false') === 'true',
      auth: { user, pass: password },
    });
    await transport.sendMail({
      from: this.config.get<string>('SMTP_FROM', user),
      to: destination,
      subject: 'Your Covenant verification code',
      text: `Your Covenant verification code is ${code}. It expires in ${this.config.get<string>('OTP_TTL_MINUTES', '10')} minutes. If you did not request this code, you can ignore this email.`,
    });
  }
}
