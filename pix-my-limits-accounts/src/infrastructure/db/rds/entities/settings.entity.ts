import { Settings } from '@domain/entities/Settings';
import { Column, Entity } from 'typeorm';
import BaseEntity from './base.entity';

@Entity('settings')
export default class SettingsEntity extends BaseEntity implements Settings {
  @Column({ type: 'varchar' })
  public key: string;

  @Column({ type: 'varchar' })
  public value: string;
}
