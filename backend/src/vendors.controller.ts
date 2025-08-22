import { Controller, Get, Post, Body } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Vendor } from './entities/vendor.entity';
@Controller('api/vendors')
export class VendorsController {
  constructor(@InjectRepository(Vendor) private repo: Repository<Vendor>) {}
  @Get() async list(){ return await this.repo.find({ take: 50 }); }
  @Post() async create(@Body() body: Partial<Vendor>){ const v=this.repo.create(body as any); return await this.repo.save(v); }
}