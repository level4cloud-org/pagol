import { RequestStatus } from '@application/enums/RequestStatusEnum';
export interface NightTimeChangeRequest {
  accountId: string;
  period: number;
  status: RequestStatus;
}
