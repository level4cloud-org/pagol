import { Log } from '@domain/entities/Log';

export interface UpdateLogInputPort {
  execute(Log: Log): Promise<void>;
}
