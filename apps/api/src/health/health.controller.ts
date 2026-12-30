import { Controller, Get, ServiceUnavailableException } from '@nestjs/common';
import { ApiOperation, ApiTags } from '@nestjs/swagger';
import { DatabaseService } from '../database/database.service';

@ApiTags('Health')
@Controller('health')
export class HealthController {
  constructor(private readonly database: DatabaseService) {}

  @Get()
  @ApiOperation({ summary: 'فحص تشغيل واجهة قُرْب' })
  getHealth(): { status: string; service: string; version: string } {
    return { status: 'ok', service: 'qurb-api', version: '0.1.0' };
  }

  @Get('readiness')
  @ApiOperation({ summary: 'فحص جاهزية قاعدة البيانات' })
  async getReadiness(): Promise<{ status: string; database: string }> {
    const connected = await this.database.ping();
    if (!connected) {
      throw new ServiceUnavailableException({
        status: 'not_ready',
        database: this.database.isConfigured() ? 'unavailable' : 'not_configured',
      });
    }
    return { status: 'ready', database: 'connected' };
  }
}
