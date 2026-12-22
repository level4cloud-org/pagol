import { HttpErrorKeys } from '@application/enums/HTTPCodeEnum';

export class CustomError extends Error {
  statusCode: number;

  key?: HttpErrorKeys;

  constructor(
    message: string,
    statusCode: number,
    name: string,
    key = HttpErrorKeys.PIX_LIMIT_INTERNAL_SERVER_ERROR
  ) {
    super(message);
    this.name = name;
    this.statusCode = statusCode;
    this.key = key;
  }
}
