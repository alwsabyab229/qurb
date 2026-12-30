import { ServiceUnavailableException } from '@nestjs/common';
import { HealthController } from './health.controller';
import { DatabaseService } from '../database/database.service';

describe('HealthController', () => {
  const database = {
    ping: jest.fn(),
    isConfigured: jest.fn(),
  } as unknown as DatabaseService;

  const controller = new HealthController(database);

  beforeEach(() => jest.clearAllMocks());

  it('returns the API health payload', () => {
    expect(controller.getHealth()).toEqual({
      status: 'ok',
      service: 'qurb-api',
      version: '0.1.0',
    });
  });

  it('reports readiness when PostgreSQL responds', async () => {
    jest.mocked(database.ping).mockResolvedValue(true);
    await expect(controller.getReadiness()).resolves.toEqual({
      status: 'ready',
      database: 'connected',
    });
  });

  it('fails readiness when PostgreSQL is not configured', async () => {
    jest.mocked(database.ping).mockResolvedValue(false);
    jest.mocked(database.isConfigured).mockReturnValue(false);
    await expect(controller.getReadiness()).rejects.toBeInstanceOf(ServiceUnavailableException);
  });

  it('fails readiness when PostgreSQL is unavailable', async () => {
    jest.mocked(database.ping).mockResolvedValue(false);
    jest.mocked(database.isConfigured).mockReturnValue(true);
    await expect(controller.getReadiness()).rejects.toBeInstanceOf(ServiceUnavailableException);
  });
});
