import { select, execute } from '../config/database.js';
import { toNumber } from '../utils/dbHelpers.js';

/**
 * Map SQL -> Object
 */
function mapPromotionRow(row) {
  if (!row) return null;

  return {
    id: toNumber(row.id),
    code: row.code,
    name: row.name,
    discountType: row.discount_type,
    discountValue: toNumber(row.discount_value),
    minTravelers: toNumber(row.min_travelers),
    status: row.status,
    startsAt: row.starts_at,
    endsAt: row.ends_at,
    createdAt: row.created_at,
    updatedAt: row.updated_at,
  };
}

/**
 * Danh sách khuyến mãi
 */
export async function findAllPromotions() {
  const rows = await select(`
        SELECT *
        FROM promotions
        ORDER BY created_at DESC
    `);

  return rows.map(mapPromotionRow);
}

/**
 * Lấy theo ID
 */
export async function getById(id) {
  const rows = await select(
    `SELECT *
     FROM promotions
     WHERE id=?`,
    [id]
  );

  if (!rows.length) return null;

  const promotion = mapPromotionRow(rows[0]);

  const tours = await select(
    `SELECT tour_id
     FROM promotion_tours
     WHERE promotion_id=?`,
    [id]
  );

  promotion.tourIds = tours.map(x => Number(x.tour_id));

  return promotion;
}

/**
 * Lấy theo code (booking dùng)
 */
export async function findActivePromotionByCode(code, connection = null) {
  const normalizedCode = String(code || '').trim().toUpperCase();

  if (!normalizedCode) return null;

  const rows = await select(
    `SELECT *
     FROM promotions
     WHERE code=?
     AND status='active'
     AND (starts_at IS NULL OR starts_at<=CURRENT_TIMESTAMP)
     AND (ends_at IS NULL OR ends_at>=CURRENT_TIMESTAMP)
     LIMIT 1`,
    [normalizedCode],
    connection
  );

  return mapPromotionRow(rows[0]);
}

/**
 * Thêm mới
 */
export async function createPromotion(data) {
  const {
    code,
    name,
    discountType,
    discountValue,
    minTravelers,
    status,
    startsAt,
    endsAt,
    tourIds = [],
  } = data;

  const result = await execute(
    `INSERT INTO promotions
    (
        code,
        name,
        discount_type,
        discount_value,
        min_travelers,
        status,
        starts_at,
        ends_at
    )
    VALUES (?,?,?,?,?,?,?,?)`,
    [
      code.toUpperCase(),
      name,
      discountType,
      discountValue,
      minTravelers || 1,
      status || 'active',
      startsAt || null,
      endsAt || null,
    ]
  );

  const promotionId = result.insertId;

  if (Array.isArray(tourIds)) {
    for (const tourId of tourIds) {
      await execute(
        `INSERT INTO promotion_tours
        (promotion_id,tour_id)
        VALUES (?,?)`,
        [promotionId, tourId]
      );
    }
  }

  return getById(promotionId);
}

/**
 * Cập nhật
 */
export async function updatePromotion(id, data) {
  const {
    code,
    name,
    discountType,
    discountValue,
    minTravelers,
    status,
    startsAt,
    endsAt,
    tourIds = [],
  } = data;

  await execute(
    `UPDATE promotions
     SET
        code=?,
        name=?,
        discount_type=?,
        discount_value=?,
        min_travelers=?,
        status=?,
        starts_at=?,
        ends_at=?
     WHERE id=?`,
    [
      code.toUpperCase(),
      name,
      discountType,
      discountValue,
      minTravelers,
      status,
      startsAt || null,
      endsAt || null,
      id,
    ]
  );

  await execute(
    `DELETE FROM promotion_tours
     WHERE promotion_id=?`,
    [id]
  );

  if (Array.isArray(tourIds)) {
    for (const tourId of tourIds) {
      await execute(
        `INSERT INTO promotion_tours
        (promotion_id,tour_id)
        VALUES (?,?)`,
        [id, tourId]
      );
    }
  }

  return getById(id);
}

/**
 * Xóa
 */
export async function deletePromotion(id) {
  await execute(
    `DELETE FROM promotion_tours
     WHERE promotion_id=?`,
    [id]
  );

  await execute(
    `DELETE FROM promotions
     WHERE id=?`,
    [id]
  );

  return true;
}

/**
 * Alias
 */
export const findById = getById;
export const findAll = findAllPromotions;
export const create = createPromotion;
export const update = updatePromotion;
export const remove = deletePromotion;