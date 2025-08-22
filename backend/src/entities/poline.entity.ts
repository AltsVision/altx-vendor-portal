import { Entity, PrimaryGeneratedColumn, Column } from 'typeorm';
@Entity({ name: 'po_lines' })
export class POLine {
  @PrimaryGeneratedColumn('uuid') id!: string;
  @Column('uuid') po_id!: string;
  @Column('text') category!: string;
  @Column({ type:'text', nullable:true }) description!: string | null;
  @Column({ type:'numeric', precision:18, scale:4, default:1 }) qty!: string;
  @Column({ type:'numeric', precision:18, scale:4, default:0 }) unit_price!: string;
}