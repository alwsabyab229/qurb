import { HealthController } from './health.controller';

describe('HealthController', () => {
  it('returns the API health payload', () => {
    const controller = new HealthController();
    expect(controller.getHealth()).toEqual({
      status: 'ok',
      service: 'qurb-api',
      version: '0.1.0',
    });
  });
});
