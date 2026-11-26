import { Injectable, ServiceUnavailableException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class HealthService {
  constructor(private readonly prisma: PrismaService) {}

  getHealth() {
    return { status: 'ok', service: 'covenant-api', timestamp: new Date().toISOString() };
  }

  async getReadiness() {
    try {
      await this.prisma.$queryRaw`SELECT 1`;
      return { status: 'ready', checks: { database: 'ok' }, timestamp: new Date().toISOString() };
    } catch {
      throw new ServiceUnavailableException({
        status: 'not_ready',
        checks: { database: 'unavailable' },
      });
    }
  }
}
