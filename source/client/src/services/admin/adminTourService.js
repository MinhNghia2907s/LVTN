import { apiRequest } from '../user/apiClient.js';
import { getAccessToken } from '../user/authStorage.js';

/**
 * Lấy danh sách tour cho khu vực quản trị.
 */
export function getAdminTours() {
  return apiRequest('/admin/tours');
}

/**
 * Lấy chi tiết một tour theo id.
 */
export function getAdminTourDetail(tourId) {
  return apiRequest(`/admin/tours/${tourId}`);
}

/**
 * Tạo tour mới từ form quản trị.
 */
export function createAdminTour(payload) {
  return apiRequest('/admin/tours', {
    body: JSON.stringify(payload),
    method: 'POST',
  });
}

/**
 * Tải file Excel mẫu từ backend. Dùng fetch riêng vì response là blob, không phải JSON.
 */
export async function downloadTourImportTemplate() {
  const response = await fetch(`${__API_BASE_URL__}/admin/tours/import/template`, {
    headers: {
      Authorization: `Bearer ${getAccessToken()}`,
    },
  });

  if (!response.ok) {
    const errorData = await response.json().catch(() => ({ message: 'Không thể tải file mẫu.' }));
    throw new Error(errorData.message || 'Không thể tải file mẫu.');
  }

  return response.blob();
}

/**
 * Upload file Excel import tour. Backend nhận field `file` trong FormData.
 */
export function importAdminToursFromExcel(file) {
  const formData = new FormData();
  formData.append('file', file);

  return apiRequest('/admin/tours/import', {
    body: formData,
    method: 'POST',
  });
}

/**
 * Cập nhật toàn bộ thông tin tour.
 */
export function updateAdminTour(tourId, payload) {
  return apiRequest(`/admin/tours/${tourId}`, {
    body: JSON.stringify(payload),
    method: 'PUT',
  });
}

/**
 * Đổi nhanh trạng thái tour qua endpoint lifecycle riêng.
 */
export function updateAdminTourStatus(tourId, status) {
  return apiRequest(`/admin/tours/${tourId}/status`, {
    body: JSON.stringify({ status }),
    method: 'PATCH',
  });
}

/**
 * Tạm ẩn tour khỏi phía khách hàng.
 */
export function hideAdminTour(tourId) {
  return apiRequest(`/admin/tours/${tourId}/hide`, {
    method: 'PATCH',
  });
}

/**
 * Mở bán lại tour đang nháp hoặc tạm ẩn.
 */
export function showAdminTour(tourId) {
  return apiRequest(`/admin/tours/${tourId}/show`, {
    method: 'PATCH',
  });
}

/**
 * Khôi phục tour đã xóa mềm.
 */
export function restoreAdminTour(tourId) {
  return apiRequest(`/admin/tours/${tourId}/restore`, {
    method: 'PATCH',
  });
}

/**
 * Xóa mềm tour.
 */
export function softDeleteAdminTour(tourId) {
  return apiRequest(`/admin/tours/${tourId}`, {
    method: 'DELETE',
  });
}

/**
 * Xóa mềm hoặc khôi phục tour tùy theo trạng thái hiện tại.
 */
export function toggleAdminTourDeleteFlag(tourId, currentTour = null) {
  return currentTour?.deleteFlg ? restoreAdminTour(tourId) : softDeleteAdminTour(tourId);
}

export const adminTourService = {
  getTours: getAdminTours,
  getTour: getAdminTourDetail,
  createTour: createAdminTour,
  updateTour: updateAdminTour,
  updateTourStatus: updateAdminTourStatus,
  hideTour: hideAdminTour,
  showTour: showAdminTour,
  restoreTour: restoreAdminTour,
  softDeleteTour: softDeleteAdminTour,
  toggleDeleteFlag: toggleAdminTourDeleteFlag,
  downloadTemplate: downloadTourImportTemplate,
  importTours: importAdminToursFromExcel,
};
