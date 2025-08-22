import { Controller, Get } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { PurchaseOrder } from './entities/po.entity';
@Controller('api/pos')
export class POsController {
  constructor(@InjectRepository(PurchaseOrder) private repo: Repository<PurchaseOrder>) {}
  @Get() async list(){ return await this.repo.find({ take: 50 }); }
}