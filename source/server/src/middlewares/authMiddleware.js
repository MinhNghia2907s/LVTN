import jwt from 'jsonwebtoken';
import { env } from '../config/env.js';
import { findUserById } from '../models/userModel.js';
import { ApiError } from '../utils/apiError.js';

export async function authenticate(req, res, next) {
  const authorization = req.headers.authorization || '';
  const [scheme, token] = authorization.split(' ');

  if (scheme !== 'Bearer' || !token) {
    return next(new ApiError(401, 'Ban can dang nhap de su dung tinh nang nay.'));
  }

  try {
    const payload = jwt.verify(token, env.jwtSecret);
    const user = await findUserById(payload.userId);

    if (!user) {
      return next(new ApiError(401, 'Tai khoan khong ton tai hoac da het hieu luc.'));
    }

    if (user.status === 'blocked') {
      return next(new ApiError(403, 'Tai khoan da bi khoa.'));
    }

    if (user.status !== 'active') {
      return next(new ApiError(403, 'Tai khoan hien khong o trang thai hoat dong.'));
    }

    req.user = user;
    return next();
  } catch (error) {
    return next(new ApiError(401, 'Token khong hop le hoac da het han.'));
  }
}
