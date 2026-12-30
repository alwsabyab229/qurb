import { ServiceUnavailableException } from '@nestjs/common';
import { CatalogService } from './catalog.service';
import { DatabaseService } from '../database/database.service';

describe('CatalogService', () => {
  const database = {
    isConfigured: jest.fn(),
    query: jest.fn(),
  } as unknown as DatabaseService;
  const service = new CatalogService(database);

  beforeEach(() => jest.clearAllMocks());

  it('returns active categories from the database', async () => {
    jest.mocked(database.isConfigured).mockReturnValue(true);
    jest.mocked(database.query).mockResolvedValue([{ id: 'c1', name: 'مطاعم' }]);
    await expect(service.categories()).resolves.toEqual([{ id: 'c1', name: 'مطاعم' }]);
  });

  it('does not expose catalog when database is not configured', async () => {
    jest.mocked(database.isConfigured).mockReturnValue(false);
    await expect(service.stores()).rejects.toBeInstanceOf(ServiceUnavailableException);
  });

  it('uses a parameterized branch id for product queries', async () => {
    jest.mocked(database.isConfigured).mockReturnValue(true);
    jest.mocked(database.query).mockResolvedValue([]);
    await service.products('00000000-0000-4000-8000-000000000001');
    expect(database.query).toHaveBeenCalledWith(expect.any(String), ['00000000-0000-4000-8000-000000000001']);
  });
});
