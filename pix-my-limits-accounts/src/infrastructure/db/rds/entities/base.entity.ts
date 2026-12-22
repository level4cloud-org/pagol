import {
  CreateDateColumn,
  PrimaryGeneratedColumn,
  UpdateDateColumn,
  Column,
  DeleteDateColumn,
} from 'typeorm';

export default class Base {
  @PrimaryGeneratedColumn('uuid')
  public id?: string;

  @Column({ type: 'varchar' })
  createdBy?: string;

  @CreateDateColumn({ type: 'timestamptz' })
  createdAt?: Date;

  @UpdateDateColumn({ type: 'timestamptz' })
  updatedAt?: Date;

  @Column({ type: 'varchar' })
  updatedBy?: string;

  @Column({ type: 'varchar' })
  deletedBy?: string;

  @DeleteDateColumn({ type: 'timestamptz' })
  deletedAt?: Date;
}
