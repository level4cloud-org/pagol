import { LogIsNotEmptyService } from './LogIsNotEmptyService';
import { Log } from '../entities/Log';
describe('LogIsNotEmptyService', () => {
  it('should return true if accountId is not null', () => {
    const logService = new LogIsNotEmptyService();
    const logWithAccountId = { accountId: '12345' } as Log;

    const result = logService.execute(logWithAccountId);

    expect(result).toBe(true);
  });

  it('should return false if accountId is null', () => {
    const logService = new LogIsNotEmptyService();
    const logWithoutAccountId = { accountId: null } as Log;

    const result = logService.execute(logWithoutAccountId);

    expect(result).toBe(false);
  });
});
