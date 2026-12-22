import { NightTimeChangeRequestDto } from '@application/dtos/NightTimeChangeRequestDto';
export interface CreateNightTimeRequestInputPort {
  execute(body: NightTimeChangeRequestDto): Promise<void>;
}
