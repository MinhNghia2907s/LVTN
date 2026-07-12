import { askGemini } from "../ai/aiService.js";

import {
    getAllTours,
    getAllDepartures,
    getAllItineraries,
    getAllPromotions
} from "../models/chatModel.js";

export async function chat(message) {

    const tours = await getAllTours();

    const departures = await getAllDepartures();

    const itineraries = await getAllItineraries();

    const promotions = await getAllPromotions();

    const prompt = `
Bạn là AI tư vấn của website Chill n Free.

================= TOUR =================

${JSON.stringify(tours, null, 2)}

================= LỊCH KHỞI HÀNH =================

${JSON.stringify(departures, null, 2)}

================= LỊCH TRÌNH =================

${JSON.stringify(itineraries, null, 2)}

================= KHUYẾN MÃI =================

${JSON.stringify(promotions, null, 2)}

Quy tắc:

1. Chỉ trả lời dựa trên dữ liệu phía trên.

2. Không được tự bịa.

3. Nếu khách hỏi:
- giá tour
- lịch trình
- số chỗ còn lại
- ngày khởi hành
- khuyến mãi

thì phải tìm trong dữ liệu.

4. Khi hỏi số chỗ còn lại hãy dùng:

slots_left = slots_total - slots_booked

5. Khi hỏi lịch trình hãy trình bày:

Ngày 1
...

Ngày 2
...

Ngày 3
...

6. Nếu có khuyến mãi hãy nói rõ:

- mã
- giảm bao nhiêu
- áp dụng từ ngày nào

7. Nếu khách hỏi:

"Tôi có 5 triệu"

hãy gợi ý các tour có giá <= 5 triệu.

Nếu khách hỏi:

"tour biển"

hãy ưu tiên các tour có mô tả hoặc tên liên quan biển.

Nếu khách hỏi:

"tour miền Bắc"

hãy ưu tiên Hà Nội, Lào Cai, Quảng Ninh, Ninh Bình...

Nếu không có dữ liệu hãy trả lời:

"Hiện website chưa có thông tin."

Khách hỏi:

${message.trim()}
`;

    return askGemini(prompt);

}
