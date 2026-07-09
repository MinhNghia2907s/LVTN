import jwt from 'jsonwebtoken';
import { env } from '../config/env.js';
import { findUserById } from '../models/userModel.js';
import { ApiError } from '../utils/apiError.js';

export async function authenticate(req, res, next) {
  console.log('================ AUTH =================');
  console.log('URL:', req.originalUrl);
  console.log('Authorization:', req.headers.authorization);

  const authorization = req.headers.authorization || '';
  const [scheme, token] = authorization.split(' ');

  console.log('Scheme:', scheme);
  console.log('Token:', token);

  if (scheme !== 'Bearer' || !token) {
    console.log('>>> KHÔNG CÓ TOKEN');
    return next(new ApiError(401, 'Bạn cần đăng nhập để sử dụng tính năng này.'));
  }

  try {
    const payload = jwt.verify(token, env.jwtSecret);
    console.log('JWT Payload:', payload);

    const user = await findUserById(payload.userId);
    console.log('User:', user);

    if (!user) {
      console.log('>>> KHÔNG TÌM THẤY USER');
      return next(new ApiError(401, 'Tài khoản không tồn tại hoặc đã hết hiệu lực.'));
    }

    if (user.status === 'blocked') {
      console.log('>>> USER BLOCKED');
      return next(new ApiError(403, 'Tài khoản đã bị khóa.'));
    }

    if (user.status !== 'active') {
      console.log('>>> USER KHÔNG ACTIVE:', user.status);
      return next(new ApiError(403, 'Tài khoản hiện không ở trạng thái hoạt động.'));
    }

    console.log('>>> AUTH SUCCESS');

    req.user = user;
    next();
  } catch (error) {
    console.log('JWT ERROR:', error);
    return next(new ApiError(401, 'Token không hợp lệ hoặc đã hết hạn.'));
  }
}