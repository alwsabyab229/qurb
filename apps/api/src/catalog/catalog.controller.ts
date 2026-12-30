import { Controller, Get, Param, ParseUUIDPipe } from '@nestjs/common';
import { ApiOperation, ApiTags } from '@nestjs/swagger';
import { CatalogService } from './catalog.service';

@ApiTags('Catalog')
@Controller('catalog')
export class CatalogController {
  constructor(private readonly catalog: CatalogService) {}

  @Get('categories')
  @ApiOperation({ summary: 'عرض تصنيفات المتاجر النشطة' })
  categories() {
    return this.catalog.categories();
  }

  @Get('stores')
  @ApiOperation({ summary: 'عرض المتاجر والفروع المتاحة للتوصيل' })
  stores() {
    return this.catalog.stores();
  }

  @Get('branches/:branchId/products')
  @ApiOperation({ summary: 'عرض المنتجات المتاحة في فرع متجر' })
  products(@Param('branchId', new ParseUUIDPipe()) branchId: string) {
    return this.catalog.products(branchId);
  }
}
