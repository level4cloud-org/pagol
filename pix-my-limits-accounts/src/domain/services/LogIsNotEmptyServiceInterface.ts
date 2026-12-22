import { Log } from '../entities/Log';

export interface LogIsNotEmptyServiceInterface {
  execute(log: Log): boolean;
}
