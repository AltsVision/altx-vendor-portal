import { Entity, PrimaryGeneratedColumn, Column } from 'typeorm';
@Entity({ name: 'funds' })
export class Fund { @PrimaryGeneratedColumn('uuid') id!: string; @Column('uuid') org_id!: string; @Column('text') name!: string; @Column({ type:'char', length:3, default:'USD' }) currency!: string; }