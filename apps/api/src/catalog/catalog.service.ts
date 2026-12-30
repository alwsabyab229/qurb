import { Injectable, ServiceUnavailableException } from '@nestjs/common';
import { QueryResultRow } from 'pg';
import { DatabaseService } from '../database/database.service';

@Injectable()
export class CatalogService {
  constructor(private readonly database: DatabaseService) {}

  private async rows<T extends QueryResultRow>(sql: string, values: unknown[] = []): Promise<T[]> {
    if (!this.database.isConfigured()) {
      throw new ServiceUnavailableException('قاعدة البيانات غير مهيأة حالياً');
    }
    try {
      return await this.database.query<T>(sql, values);
    } catch {
      throw new ServiceUnavailableException('تعذر تحميل البيانات حالياً');
    }
  }

  categories() {
    return this.rows(
      `SELECT id, name_ar AS name, sort_order
       FROM categories WHERE is_active = true ORDER BY sort_order, name_ar`,
    );
  }

  stores() {
    return this.rows(
      `SELECT s.id, s.name, s.description,
              b.id AS branch_id, b.name AS branch_name, b.address_text,
              b.is_open, z.name AS zone_name
       FROM stores s
       JOIN store_branches b ON b.store_id = s.id
       JOIN delivery_zones z ON z.id = b.zone_id
       WHERE s.status = 'active' AND b.is_open = true AND z.is_active = true
       ORDER BY s.name`,
    );
  }

  products(branchId: string) {
    return this.rows(
      `SELECT p.id, p.name_ar AS name, p.description_ar AS description,
              p.price_yer, p.image_key, c.name_ar AS category
       FROM products p
       LEFT JOIN categories c ON c.id = p.category_id
       JOIN store_branches b ON b.id = p.branch_id
       JOIN stores s ON s.id = b.store_id
       WHERE p.branch_id = $1 AND p.is_available = true
         AND s.status = 'active' AND b.is_open = true
       ORDER BY c.sort_order NULLS LAST, p.name_ar`,
      [branchId],
    );
  }
}
