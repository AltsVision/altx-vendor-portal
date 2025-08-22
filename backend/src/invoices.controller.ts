import { Controller, Get, Post, Param, Body } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Invoice } from './entities/invoice.entity';
import { InvoiceAllocation } from './entities/invoice-allocation.entity';
@Controller('api/invoices')
export class InvoicesController {
  constructor(
    @InjectRepository(Invoice) private invRepo: Repository<Invoice>,
    @InjectRepository(InvoiceAllocation) private allocRepo: Repository<InvoiceAllocation>,
  ) {}
  @Get() async list(){ return await this.invRepo.find({ take: 50 }); }
  @Post() async create(@Body() body: any){
    const inv = this.invRepo.create({ org_id: body.org_id || '00000000-0000-0000-0000-000000000001',
      vendor_id: body.vendor_id, invoice_number: body.invoice_number, invoice_date: body.invoice_date,
      currency: body.currency || 'USD', amount_total: body.amount_total, status: 'Draft', } as any);
    const saved = await this.invRepo.save(inv);
    if (Array.isArray(body.allocations)) {
      for (const a of body.allocations) {
        const alloc = this.allocRepo.create({ invoice_id: saved.id, po_line_id: a.po_line_id, amount: a.amount } as any);
        await this.allocRepo.save(alloc);
      }
    }
    return saved;
  }
  @Post(':id/submit') async submit(@Param('id') id: string){
    const inv = await this.invRepo.findOneByOrFail({ id }); inv.status='PendingApproval'; return await this.invRepo.save(inv);
  }
}