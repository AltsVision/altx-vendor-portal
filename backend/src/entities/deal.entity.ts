import { Entity, PrimaryGeneratedColumn, Column } from 'typeorm';
@Entity({ name: 'deals' })
export class Deal { @PrimaryGeneratedColumn('uuid') id!: string; @Column('uuid') org_id!: string; @Column('uuid') fund_id!: string; @Column('text') name!: string; @Column({ type:'text', default:'Active' }) status!: string; @Column({ type:'char', length:3, default:'USD' }) currency!: string; }