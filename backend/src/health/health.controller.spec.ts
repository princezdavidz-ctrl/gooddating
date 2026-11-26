import { Test, TestingModule } from '@nestjs/testing';
import { HealthController } from './health.controller';
import { HealthService } from './health.service';

describe('HealthController', () => {
  let controller: HealthController;
  const healthService = {
    getHealth: jest.fn().mockReturnValue({ status: 'ok', service: 'covenant-api' }),
    getReadiness: jest.fn().mockResolvedValue({ status: 'ready' }),
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [HealthController],
      providers: [{ provide: HealthService, useValue: healthService }],
    }).compile();
    controller = module.get<HealthController>(HealthController);
    jest.clearAllMocks();
  });

  it('returns API liveness', () => {
    expect(controller.getHealth()).toEqual({ status: 'ok', service: 'covenant-api' });
    expect(healthService.getHealth).toHaveBeenCalledTimes(1);
  });

  it('returns database readiness result', async () => {
    await expect(controller.getReadiness()).resolves.toEqual({ status: 'ready' });
    expect(healthService.getReadiness).toHaveBeenCalledTimes(1);
  });
});
