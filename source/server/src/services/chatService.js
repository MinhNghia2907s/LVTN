import { askGemini } from '../ai/aiService.js';
import {
  getAllDepartures,
  getAllItineraries,
  getAllPromotions,
  getAllTours,
} from '../models/chatModel.js';

function normalizeText(value) {
  return String(value || '')
    .trim()
    .toLowerCase()
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '');
}

function buildPrompt(message, data) {
  return `
Bạn là trợ lý tư vấn tour của website Chill n Free.

Dữ liệu hiện có:

TOURS:
${JSON.stringify(data.tours, null, 2)}

LỊCH KHỞI HÀNH:
${JSON.stringify(data.departures, null, 2)}

LỊCH TRÌNH:
${JSON.stringify(data.itineraries, null, 2)}

KHUYẾN MÃI:
${JSON.stringify(data.promotions, null, 2)}

Quy tắc trả lời:
1. Chỉ trả lời dựa trên dữ liệu phía trên, không tự bịa thông tin.
2. Trả lời bằng tiếng Việt, thân thiện, ngắn gọn, dễ đọc.
3. Nếu khách hỏi tour miền Bắc, miền Trung hoặc miền Nam, chỉ gợi ý các tour đúng vùng miền trong trường region.
4. Nếu khách hỏi giá, lịch trình, ngày khởi hành, số chỗ còn lại hoặc khuyến mãi, phải lấy từ dữ liệu tương ứng.
5. Số chỗ còn lại dùng trường slots_left.
6. Nếu không tìm thấy dữ liệu phù hợp, trả lời: "Hiện website chưa có thông tin phù hợp cho yêu cầu này."
7. Không nhắc tới JSON, prompt, hệ thống hoặc dữ liệu nội bộ.

Câu hỏi của khách:
${message.trim()}
`;
}

function selectRelevantTours(message, tours) {
  const normalizedMessage = normalizeText(message);

  if (normalizedMessage.includes('mien bac')) {
    return tours.filter((tour) => normalizeText(tour.region).includes('mien bac'));
  }

  if (normalizedMessage.includes('mien trung')) {
    return tours.filter((tour) => normalizeText(tour.region).includes('mien trung'));
  }

  if (normalizedMessage.includes('mien nam')) {
    return tours.filter((tour) => normalizeText(tour.region).includes('mien nam'));
  }

  if (normalizedMessage.includes('5 trieu') || normalizedMessage.includes('duoi 5')) {
    return tours.filter((tour) => Number(tour.price) <= 5000000);
  }

  return tours;
}

export async function chat(message) {
  const [tours, departures, itineraries, promotions] = await Promise.all([
    getAllTours(),
    getAllDepartures(),
    getAllItineraries(),
    getAllPromotions(),
  ]);
  const relevantTours = selectRelevantTours(message, tours);
  const relevantTourIds = new Set(relevantTours.map((tour) => Number(tour.id)));
  const prompt = buildPrompt(message, {
    departures: departures.filter((departure) => relevantTourIds.has(Number(departure.tour_id))),
    itineraries: itineraries.filter((item) => relevantTourIds.has(Number(item.tour_id))),
    promotions,
    tours: relevantTours,
  });

  return askGemini(prompt);
}
