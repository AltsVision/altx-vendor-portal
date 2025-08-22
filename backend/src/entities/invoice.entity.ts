import { Entity, PrimaryGeneratedColumn, Column } from 'typeorm';
@Entity({ name: 'invoices' })
export class Invoice {
  @PrimaryGeneratedColumn('uuid') id!: string;
  @Column('uuid') org_id!: string;
  @Column('uuid') vendor_id!: string;
  @Column('text') invoice_number!: string;
  @Column('date') invoice_date!: string;
  @Column({ type:'char', length:3, default:'USD' }) currency!: string;
  @Column({ type:'numeric', precision:18, scale:4 }) amount_total!: string;
  @Column({ type:'text', default:'Draft' }) status!: string;
  @Column({ type:'uuid', nullable:true }) created_by!: string | null;
  @Column({ type:'timestamptz', default: () => 'now()' }) created_at!: Date;
}