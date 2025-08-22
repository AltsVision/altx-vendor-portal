import { Entity, PrimaryGeneratedColumn, Column } from 'typeorm';
@Entity({ name: 'purchase_orders' })
export class PurchaseOrder {
  @PrimaryGeneratedColumn('uuid') id!: string;
  @Column('uuid') org_id!: string;
  @Column('uuid') deal_id!: string;
  @Column('uuid') vendor_id!: string;
  @Column('text') po_number!: string;
  @Column({ type:'char', length:3, default:'USD' }) currency!: string;
  @Column({ type:'numeric', precision:18, scale:4 }) total_amount!: string;
  @Column({ type:'int', default:50 }) tolerance_bps!: number;
  @Column({ type:'text', default:'Open' }) status!: string;
}