import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { TypeOrmModule } from '@nestjs/typeorm';
import { HealthController } from './health.controller';
import { VendorsController } from './vendors.controller';
import { InvoicesController } from './invoices.controller';
import { POsController } from './pos.controller';
import { Vendor } from './entities/vendor.entity';
import { PurchaseOrder } from './entities/po.entity';
import { POLine } from './entities/poline.entity';
import { Invoice } from './entities/invoice.entity';
import { InvoiceAllocation } from './entities/invoice-allocation.entity';
import { Deal } from './entities/deal.entity';
import { Fund } from './entities/fund.entity';

@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true }),
    TypeOrmModule.forRootAsync({
      useFactory: () => ({
        type: 'postgres',
        host: process.env.DB_HOST || 'localhost',
        port: parseInt(process.env.DB_PORT || '5432', 10),
        username: process.env.DB_USER || 'altx',
        password: process.env.DB_PASS || 'altx',
        database: process.env.DB_NAME || 'altx',
        entities: [Vendor, PurchaseOrder, POLine, Invoice, InvoiceAllocation, Deal, Fund],
        synchronize: false,
      }),
    }),
    TypeOrmModule.forFeature([Vendor, PurchaseOrder, POLine, Invoice, InvoiceAllocation, Deal, Fund]),
  ],
  controllers: [HealthController, VendorsController, InvoicesController, POsController],
})
export class AppModule {}
