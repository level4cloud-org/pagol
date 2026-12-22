import { Log } from '../entities/Log';
import { LogIsNotEmptyServiceInterface } from './LogIsNotEmptyServiceInterface';

export class LogIsNotEmptyService implements LogIsNotEmptyServiceInterface {
  execute(log: Log): boolean {
    return log.accountId != null;
  }
}
