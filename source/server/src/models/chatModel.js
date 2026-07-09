import { select } from "../config/database.js";

export async function getAllTours() {

    return await select(`
        SELECT
            id,
            title,
            location,
            price,
            duration_label,
            description
        FROM tours
        WHERE status='published'
    `);

}

export async function getAllDepartures() {

    return await select(`
        SELECT
            t.id,
            t.title,
            d.departure_date,
            d.departure_code,
            d.slots_total,
            d.slots_booked,
            (d.slots_total-d.slots_booked) AS slots_left,
            d.price,
            d.label_text,
            d.status
        FROM tour_departures d
        JOIN tours t
            ON t.id=d.tour_id
        ORDER BY d.departure_date
    `);

}

export async function getAllItineraries() {

    return await select(`
        SELECT
            t.title,
            i.day_number,
            i.title,
            i.description
        FROM tour_itineraries i
        JOIN tours t
            ON t.id=i.tour_id
        ORDER BY t.id,i.day_number
    `);

}

export async function getAllPromotions() {

    return await select(`
        SELECT
            code,
            name,
            discount_type,
            discount_value,
            min_travelers,
            starts_at,
            ends_at
        FROM promotions
        WHERE status='active'
    `);

}