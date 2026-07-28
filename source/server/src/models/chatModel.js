import { select } from '../config/database.js';

export async function getAllTours() {
  return select(`
    SELECT
      id,
      title,
      location,
      region,
      category,
      price,
      duration_label,
      description
    FROM tours
    WHERE status = 'published'
      AND delete_flg = 0
    ORDER BY rating DESC, review_count DESC, id ASC
    LIMIT 30
  `);
}

export async function getAllDepartures() {
  return select(`
    SELECT
      t.id AS tour_id,
      t.title,
      d.departure_date,
      d.departure_code,
      d.slots_total,
      d.slots_booked,
      (d.slots_total - d.slots_booked) AS slots_left,
      d.price,
      d.label_text,
      d.status
    FROM tour_departures d
    INNER JOIN tours t
      ON t.id = d.tour_id
      AND t.status = 'published'
      AND t.delete_flg = 0
    WHERE d.status IN ('open', 'nearly_full')
      AND d.departure_date >= CURDATE()
    ORDER BY d.departure_date ASC, d.id ASC
    LIMIT 80
  `);
}

export async function getAllItineraries() {
  return select(`
    SELECT
      t.id AS tour_id,
      t.title AS tour_title,
      i.day_number,
      i.title,
      i.description
    FROM tour_itineraries i
    INNER JOIN tours t
      ON t.id = i.tour_id
      AND t.status = 'published'
      AND t.delete_flg = 0
    ORDER BY t.id ASC, i.day_number ASC
    LIMIT 160
  `);
}

export async function getAllPromotions() {
  return select(`
    SELECT
      code,
      name,
      discount_type,
      discount_value,
      min_travelers,
      starts_at,
      ends_at
    FROM promotions
    WHERE status = 'active'
      AND (starts_at IS NULL OR starts_at <= NOW())
      AND (ends_at IS NULL OR ends_at >= NOW())
    ORDER BY id ASC
    LIMIT 30
  `);
}
