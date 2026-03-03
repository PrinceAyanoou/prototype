import {
  ExceptionFilter,
  Catch,
  ArgumentsHost,
  HttpException,
  HttpStatus,
} from '@nestjs/common';
import { Response } from 'express';

@Catch()
export class HttpExceptionFilter implements ExceptionFilter {
  catch(exception: unknown, host: ArgumentsHost) {
    const ctx = host.switchToHttp();
    const response = ctx.getResponse<Response>();
    const request = ctx.getRequest();

    let status = HttpStatus.INTERNAL_SERVER_ERROR;
    let message = 'Erreur interne du serveur';
    let error = 'INTERNAL_SERVER_ERROR';

    if (exception instanceof HttpException) {
      status = exception.getStatus();
      const exceptionResponse = exception.getResponse();
      
      if (typeof exceptionResponse === 'object') {
        const { message: msg, error: err } = exceptionResponse as any;
        message = msg || message;
        error = err || error;
      } else {
        message = exceptionResponse.toString();
      }
    } else if (exception instanceof Error) {
      const maybePrismaError = exception as Error & {
        code?: string;
        meta?: { target?: string[] };
      };

      if (maybePrismaError.code === 'P2002') {
        status = HttpStatus.CONFLICT;
        error = 'CONFLICT';

        const target = maybePrismaError.meta?.target?.join(', ');
        if (target?.includes('email')) {
          message = 'Cet email existe déjà dans votre école';
        } else if (target) {
          message = `Valeur déjà utilisée pour: ${target}`;
        } else {
          message = 'Cette donnée existe déjà';
        }
      } else if (maybePrismaError.code === 'P2003') {
        status = HttpStatus.BAD_REQUEST;
        error = 'BAD_REQUEST';
        message = 'Référence invalide dans les données envoyées';
      } else if (maybePrismaError.code === 'P2025') {
        status = HttpStatus.NOT_FOUND;
        error = 'NOT_FOUND';
        message = 'Ressource introuvable';
      } else {
        message = exception.message;
        error = exception.name;
      }
    }

    response.status(status).json({
      statusCode: status,
      error,
      message,
      path: request.url,
      timestamp: new Date().toISOString(),
    });
  }
}
