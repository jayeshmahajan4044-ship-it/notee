import { asyncHandler } from '../utils/asyncHandler.js';
import { sendSuccess } from '../utils/apiResponse.js';
import * as authService from '../services/authService.js';

export const register = asyncHandler(async (req, res) => {
  const { user, token } = await authService.registerUser(req.validated.body);
  return sendSuccess(res, {
    statusCode: 201,
    message: 'Account created successfully',
    data: { user, token },
  });
});

export const login = asyncHandler(async (req, res) => {
  const { user, token } = await authService.loginUser(req.validated.body);
  return sendSuccess(res, {
    statusCode: 200,
    message: 'Signed in successfully',
    data: { user, token },
  });
});

export const logout = asyncHandler(async (_req, res) => {
  return sendSuccess(res, {
    statusCode: 200,
    message: 'Signed out successfully',
    data: null,
  });
});

export const getMe = asyncHandler(async (req, res) => {
  const user = await authService.getAuthenticatedUser(req.user.id);
  return sendSuccess(res, {
    statusCode: 200,
    message: 'Authenticated user retrieved',
    data: { user },
  });
});
