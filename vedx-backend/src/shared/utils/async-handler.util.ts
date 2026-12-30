import { Request, Response, NextFunction, RequestHandler } from 'express';

export const asyncHandlerUtil = <Req extends Request = Request>(
  fn: (req: Req, res: Response, next: NextFunction) => Promise<any>,
): RequestHandler => {
  return (req: Request, res: Response, next: NextFunction) => {
    Promise.resolve(fn(req as Req, res, next)).catch(next);
  };
};

export default asyncHandlerUtil;
