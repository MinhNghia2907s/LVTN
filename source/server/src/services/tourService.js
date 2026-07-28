import {
  findAllTours,
  findFeaturedTours,
  findFeaturedReviews,
  findTourById,
} from '../models/tourModel.js';
import { ApiError } from '../utils/apiError.js';
import { normalizeTourRegion } from '../utils/tourRegions.js';

function normalizeTourFilters(filters = {}) {
  const normalizedFilters = { ...filters };

  if (filters.region && filters.region !== 'all') {
    const normalizedRegion = normalizeTourRegion(filters.region);

    if (!normalizedRegion) {
      throw new ApiError(400, 'Vùng miền tour không hợp lệ.');
    }

    normalizedFilters.region = normalizedRegion;
  }

  return normalizedFilters;
}

/**
 * Service tour chỉ đóng vai trò điều phối, để bộ lọc SQL nằm ở model.
 */
export async function getTours(filters) {
  return findAllTours(normalizeTourFilters(filters));
}

/**
 * Lấy tour nổi bật cho trang chủ.
 */
export async function getFeaturedTours(limit) {
  return findFeaturedTours(limit ? Number(limit) : 3);
}

/**
 * Lấy reviews nổi bật cho landing page.
 */
export async function getLandingReviews() {
  return findFeaturedReviews();
}

/**
 * Báo lỗi 404 nếu id tour không tồn tại trong DB.
 */
export async function getTourDetail(tourId) {
  const tour = await findTourById(tourId);

  if (!tour) {
    throw new ApiError(404, 'Không tìm thấy tour.');
  }

  return tour;
}
