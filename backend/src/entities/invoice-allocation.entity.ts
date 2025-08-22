import { Entity, PrimaryGeneratedColumn, Column } from 'typeorm';
@Entity({ name: 'invoice_allocations' })
export class InvoiceAllocation {
  @PrimaryGeneratedColumn('uuid') id!: string;
  @Column('uuid') invoice_id!: string;
  @Column('uuid') po_line_id!: string;
  @Column({ type:'numeric', precision:18, scale:4 }) amount!: string;
}