import { Entity, PrimaryGeneratedColumn, Column } from 'typeorm';
@Entity({ name: 'vendors' })
export class Vendor {
  @PrimaryGeneratedColumn('uuid') id!: string;
  @Column('uuid') org_id!: string;
  @Column('text') legal_name!: string;
  @Column({ type:'text', nullable:true }) dba_name!: string | null;
  @Column({ type:'char', length:2, nullable:true }) tax_country!: string | null;
  @Column({ type:'text', default:'Standard' }) risk_tier!: string;
  @Column({ type:'text', default:'Pending' }) status!: string;
  @Column({ type:'timestamptz', default: () => 'now()' }) created_at!: Date;
}