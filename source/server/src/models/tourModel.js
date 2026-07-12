import { execute, select } from '../config/database.js';
import { parseJsonValue, toNumber } from '../utils/dbHelpers.js';
import { getTourRegionSearchValues, normalizeTourRegion } from '../utils/tourRegions.js';

/**
 * Tour summary là format chung cho card/listing và cũng là nền của trang chi tiết.
 */
function mapTourSummary(row) {
  return {
    category: row.category,
    region: normalizeTourRegion(row.region) || row.region,
    departurePoint: row.departure_point,
    description: row.description,
    duration: row.duration_label,
    id: toNumber(row.id, null),
    image: row.image_url,
    inclusions: parseJsonValue(row.inclusions_json, []),
    highlights: parseJsonValue(row.highlights_json, []),
    location: row.location,
    price: toNumber(row.price),
    rating: toNumber(row.rating),
    reviewCount: toNumber(row.review_count),
    title: row.title,

    promotion: row.promotion_id
      ? {
        id: row.promotion_id,
        code: row.code,
        name: row.name,
        discountType: row.discount_type,
        discountValue: toNumber(row.discount_value),
        minTravelers: toNumber(row.min_travelers),
      }
      : null,
  };
}

/**
 * Đổi `day_number` trong DB thành nhãn "Ngày X" để frontend render trực tiếp.
 */
function mapItineraryRow(row) {
  return {
    day: `Ngày ${row.day_number}`,
    description: row.description,
    title: row.title,
  };
}

/**
 * Đổi row lịch khởi hành sang format frontend, đồng thời tính số chỗ còn lại từ `slots_total - slots_booked`.
 */
function mapDepartureRow(row, includeInternal = false) {
  const mappedDeparture = {
    date: row.departure_date,
    id: row.departure_code,
    label: row.label_text,
    price: toNumber(row.price),
    slots: toNumber(row.slots_total) - toNumber(row.slots_booked),
    status: row.status,
  };

  if (includeInternal) {
    mappedDeparture._departureDbId = toNumber(row.id, null);
    mappedDeparture._tourDbId = toNumber(row.tour_id, null);
  }

  return mappedDeparture;
}

/**
 * Query danh sách tour với bộ lọc từ frontend, filter được đẩy xuống SQL thay vì lọc trong RAM.
 */
export async function findAllTours(filters = {}, connection = null) {
  const conditions = [`t.status = 'published'`, `t.delete_flg = 0`];
  const params = [];

  const normalizedKeyword = String(filters.keyword || '').trim().toLowerCase();
  const normalizedLocation = String(filters.location || '').trim().toLowerCase();

  if (normalizedKeyword) {
    const likeKeyword = `%${normalizedKeyword}%`;
    conditions.push(`
      (
        LOWER(t.title) LIKE ?
        OR LOWER(t.location) LIKE ?
        OR LOWER(t.description) LIKE ?
      )
    `);
    params.push(likeKeyword, likeKeyword, likeKeyword);
  }

  if (filters.category && filters.category !== 'all') {
    conditions.push('t.category = ?');
    params.push(filters.category);
  }
  if (filters.region && filters.region !== 'all') {
    const regionValues = getTourRegionSearchValues(filters.region);

    if (!regionValues.length) {
      conditions.push('1 = 0');
    } else {
      conditions.push(`t.region IN (${regionValues.map(() => '?').join(', ')})`);
      params.push(...regionValues);
    }
  }

  if (normalizedLocation) {
    conditions.push('LOWER(t.location) LIKE ?');
    params.push(`%${normalizedLocation}%`);
  }

  if (filters.minPrice) {
    conditions.push('t.price >= ?');
    params.push(Number(filters.minPrice));
  }

  if (filters.maxPrice) {
    conditions.push('t.price <= ?');
    params.push(Number(filters.maxPrice));
  }

  if (filters.minDays) {
    conditions.push('t.duration_days >= ?');
    params.push(Number(filters.minDays));
  }

  if (filters.maxDays) {
    conditions.push('t.duration_days <= ?');
    params.push(Number(filters.maxDays));
  }

  const rows = await select(
    `
    SELECT
      t.id,
      t.title,
      t.location,
      t.region,
      t.departure_point,
      t.category,
      t.duration_label,
      t.price,
      t.rating,
      t.review_count,
      t.image_url,
      t.description,
      t.highlights_json,
      t.inclusions_json,

      p.id AS promotion_id,
      p.code,
      p.name,
      p.discount_type,
      p.discount_value,
      p.min_travelers

    FROM tours t

    LEFT JOIN (
      SELECT
        pt.tour_id,
        MIN(pt.promotion_id) AS promotion_id
      FROM promotion_tours pt
      GROUP BY pt.tour_id
    ) x
      ON x.tour_id = t.id

    LEFT JOIN promotions p
      ON p.id = x.promotion_id
      AND p.status = 'active'
      AND (p.starts_at IS NULL OR p.starts_at <= NOW())
AND (p.ends_at IS NULL OR p.ends_at >= NOW())

    WHERE ${conditions.join(' AND ')}

    ORDER BY t.created_at DESC, t.id DESC
    `,
    params,
    connection,
  );

  return rows.map(mapTourSummary);
}

/**
 * Lấy nhóm tour nổi bật cho trang chủ theo tiêu chí rating và review_count.
 */
export async function findFeaturedTours(limit = 3, connection = null) {
  const normalizedLimit = Number.isInteger(Number(limit)) && Number(limit) > 0 ? Number(limit) : 3;
  const rows = await select(
    `
      SELECT
        id,
        title,
        location,
        region,
        departure_point,
        category,
        duration_label,
        price,
        rating,
        review_count,
        image_url,
        description,
        highlights_json,
        inclusions_json
      FROM tours
      WHERE status = 'published' AND delete_flg = 0
      ORDER BY rating DESC, review_count DESC, id ASC
      -- MySQL ở môi trường local hiện tại báo lỗi với prepared placeholder trong LIMIT.
      -- Sau khi ép kiểu chặt về số nguyên dương, có thể nội suy trực tiếp mà vẫn an toàn.
      LIMIT ${normalizedLimit}
    `,
    [],
    connection,
  );

  return rows.map(mapTourSummary);
}

/**
 * Landing page dùng reviews nổi bật, được map về shape `name/role/content` mà UI đang đọc.
 */
export async function findFeaturedReviews(connection = null) {
  const rows = await select(
    `
      SELECT
        r.id,
        COALESCE(NULLIF(u.full_name, ''), u.username) AS user_name,
        COALESCE(NULLIF(r.title, ''), t.title) AS role_label,
        r.content
      FROM reviews r
      INNER JOIN users u
        ON u.id = r.user_id
        AND u.delete_flg = 0
      INNER JOIN tours t
        ON t.id = r.tour_id
        AND t.delete_flg = 0
        AND t.status = 'published'
      WHERE TRIM(r.content) <> ''
      ORDER BY r.is_featured DESC, r.rating DESC, r.created_at DESC, r.id DESC
      LIMIT 6
    `,
    [],
    connection,
  );

  return rows.map((row) => ({
    content: row.content,
    id: `review-${row.id}`,
    name: row.user_name,
    role: row.role_label,
  }));
}

/**
 * Lấy một tour chi tiết kèm itinerary và departures từ DB thật.
 */
export async function findTourById(tourId, connection = null) {
  const normalizedTourId = Number(tourId);

  if (!Number.isInteger(normalizedTourId) || normalizedTourId < 1) {
    return null;
  }

  const tourRows = await select(
    `
 SELECT
    t.id,
    t.title,
    t.location,
    t.region,
    t.departure_point,
    t.category,
    t.duration_label,
    t.price,
    t.rating,
    t.review_count,
    t.image_url,
    t.description,
    t.highlights_json,
    t.inclusions_json,

    p.id AS promotion_id,
    p.code,
    p.name,
    p.discount_type,
    p.discount_value,
    p.min_travelers

FROM tours t

LEFT JOIN (
    SELECT
        pt.tour_id,
        MIN(pt.promotion_id) AS promotion_id
    FROM promotion_tours pt
    GROUP BY pt.tour_id
) x
ON x.tour_id = t.id

LEFT JOIN promotions p
ON p.id = x.promotion_id
AND p.status='active'
AND (p.starts_at IS NULL OR p.starts_at <= NOW())
AND (p.ends_at IS NULL OR p.ends_at >= NOW())

WHERE t.id=?
AND t.status='published'
AND t.delete_flg = 0
LIMIT 1
    `,
    [normalizedTourId],
    connection,
  );

  const tourRow = tourRows[0];

  if (!tourRow) {
    return null;
  }

  const itineraryRows = await select(
    `
      SELECT day_number, title, description
      FROM tour_itineraries
      WHERE tour_id = ?
      ORDER BY day_number ASC
    `,
    [normalizedTourId],
    connection,
  );

  const departureRows = await select(
    `
      SELECT id, tour_id, departure_code, departure_date, slots_total, slots_booked, price, label_text, status
      FROM tour_departures
      WHERE tour_id = ?
      ORDER BY departure_date ASC, id ASC
    `,
    [normalizedTourId],
    connection,
  );

  return {
    ...mapTourSummary(tourRow),

    promotion: tourRow.promotion_id
      ? {
        id: tourRow.promotion_id,
        code: tourRow.code,
        name: tourRow.name,
        discountType: tourRow.discount_type,
        discountValue: toNumber(tourRow.discount_value),
        minTravelers: toNumber(tourRow.min_travelers),
      }
      : null,

    departures: departureRows.map((row) => mapDepartureRow(row)),
    itinerary: itineraryRows.map(mapItineraryRow),
  };
}

/**
 * Tìm một lịch khởi hành cụ thể theo `tour + departure_code` để tạo booking.
 */
export async function findDepartureById(tourId, departureId, connection = null) {
  const normalizedTourId = Number(tourId);
  const normalizedDepartureId = String(departureId || '').trim();

  if (!Number.isInteger(normalizedTourId) || normalizedTourId < 1 || !normalizedDepartureId) {
    return null;
  }

  const rows = await select(
    `
      SELECT id, tour_id, departure_code, departure_date, slots_total, slots_booked, price, label_text, status
      FROM tour_departures
      WHERE tour_id = ? AND departure_code = ?
      LIMIT 1
    `,
    [normalizedTourId, normalizedDepartureId],
    connection,
  );

  return rows[0] ? mapDepartureRow(rows[0], true) : null;
}

/**
 * Giữ chỗ theo số lượng khách; điều kiện `slots` trong `WHERE` giúp tránh overbooking khi nhiều request đến cùng lúc.
 */
export async function reserveDepartureSlots(tourId, departureId, travelerCount, connection = null) {
  const result = await execute(
    `
      UPDATE tour_departures
      SET slots_booked = slots_booked + ?
      WHERE tour_id = ?
        AND departure_code = ?
        AND status = 'open'
        AND (slots_total - slots_booked) >= ?
    `,
    [travelerCount, Number(tourId), String(departureId || '').trim(), travelerCount],
    connection,
  );

  return result.affectedRows > 0;
}

/**
 * Trả lại số chỗ khi booking bị hủy.
 */
export async function releaseDepartureSlots(tourId, departureId, travelerCount, connection = null) {
  const result = await execute(
    `
      UPDATE tour_departures
      SET slots_booked = CASE
        WHEN slots_booked >= ? THEN slots_booked - ?
        ELSE 0
      END
      WHERE tour_id = ? AND departure_code = ?
    `,
    [travelerCount, travelerCount, Number(tourId), String(departureId || '').trim()],
    connection,
  );

  return result.affectedRows > 0;
}
