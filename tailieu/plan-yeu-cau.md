# Plan triển khai yêu cầu từ `tailieu/yêu cầu.docx`

## 1. Tóm tắt yêu cầu đã đọc từ tài liệu

Tài liệu yêu cầu các nhóm việc chính:

1. Chia tour theo vùng miền: miền Bắc, miền Trung, miền Nam.
2. Sửa UI liên quan Bắc/Trung/Nam và hiển thị lại tour theo từng vùng.
3. Sửa lỗi thêm, xóa, sửa, khôi phục, tạm ẩn trong khu vực quản trị.
4. Thêm/kiểm tra AI chatbot dùng Gemini.
5. Thêm/kiểm tra nút Messenger và Zalo.
6. Xuất bill gửi qua Gmail theo form mẫu trong tài liệu.

Mẫu bill trong file DOCX gồm các thông tin: tiêu đề đơn hàng/tour, trạng thái thanh toán, mã booking, khách hàng, số khách, ngày khởi hành, phương thức thanh toán, tạm tính, khuyến mãi, tổng thanh toán, lời nhắc xem lịch sử booking và link quay lại chi tiết tour.

## 2. Nguyên tắc triển khai

- Không hard-code API key, link Messenger/Zalo, Gmail credential hoặc business rule trong component.
- Backend tách rõ route, controller, service, model/repository, middleware, utils.
- Frontend ưu tiên UI sạch, hiện đại, có trạng thái loading, empty, error, disabled.
- Dùng `mysql2` cho truy cập MySQL.
- Không để lại file tạm, console/debug log, code chết.
- Các thay đổi cần giữ backward compatibility nếu database hiện tại đã có dữ liệu.
- Với key AI đã được cung cấp trong tài liệu, không đưa trực tiếp vào source code hoặc plan chi tiết; chỉ cấu hình qua `.env`.

## 3. Phase 0 - Audit hiện trạng và khoanh vùng lỗi

Mục tiêu:

- Kiểm tra schema DB, seed data, routes/API hiện có.
- Xác định chính xác lỗi CRUD/tạm ẩn/khôi phục đang nằm ở frontend, backend hay dữ liệu.
- Kiểm tra luồng PayOS/payment/booking hiện tại để gắn email bill đúng thời điểm.

Module cần rà soát:

- Backend:
  - `source/server/src/routes/adminRoutes.js`
  - `source/server/src/controllers/adminController.js`
  - `source/server/src/services/adminService.js`
  - `source/server/src/models/adminModel.js`
  - `source/server/src/models/tourModel.js`
  - `source/server/src/services/paymentService.js`
  - `source/server/src/services/bookingService.js`
- Frontend:
  - `source/client/src/pages/admin/AdminTourListPage.jsx`
  - `source/client/src/pages/admin/AdminTourFormPage.jsx`
  - `source/client/src/services/admin/adminTourService.js`
  - `source/client/src/pages/user/TourListPage.jsx`
  - `source/client/src/pages/user/HomePage.jsx`
  - `source/client/src/components/TourCard.jsx`

Output:

- Danh sách root cause cho từng lỗi.
- Danh sách API hoặc field cần bổ sung.
- Xác nhận bảng `tours` đã có field `region` hay chưa, nếu chưa thì thêm migration/alter an toàn.

## 4. Phase 1 - Chia tour miền Bắc, Trung, Nam

Mục tiêu:

- Tour được phân vùng chuẩn theo 3 nhóm: `north`, `central`, `south`.
- User có thể xem/lọc tour theo miền Bắc, miền Trung, miền Nam.
- Admin có thể tạo/sửa vùng miền của tour.

Backend:

- Chuẩn hóa field `region` trong tour.
- Nếu DB chưa có field:
  - Thêm migration hoặc SQL alter cho `tours.region`.
  - Dùng enum mềm bằng validator/service thay vì hard-code rải rác.
- API danh sách tour hỗ trợ filter `region`.
- API admin create/update tour validate `region`.
- Seed data cập nhật region cho tour cũ.

Frontend user:

- Trang danh sách tour có bộ lọc vùng miền dạng segmented control/tab rõ ràng.
- Trang home có thể chia section theo miền nếu dữ liệu đủ.
- Empty state riêng khi chọn một miền nhưng chưa có tour.

Frontend admin:

- Form tour có select vùng miền.
- Bảng tour hiển thị vùng miền.
- Filter/search admin hỗ trợ vùng miền nếu phù hợp.

Tiêu chí nghiệm thu:

- Chọn miền Bắc chỉ hiển thị tour miền Bắc.
- Chọn miền Trung chỉ hiển thị tour miền Trung.
- Chọn miền Nam chỉ hiển thị tour miền Nam.
- Tạo/sửa tour bắt buộc có region hợp lệ.
- Tour cũ không bị mất dữ liệu sau migration.

## 5. Phase 2 - Sửa thêm, xóa, sửa, khôi phục, tạm ẩn

Mục tiêu:

- Admin quản lý tour ổn định, rõ trạng thái.
- Phân biệt đúng giữa xóa mềm, khôi phục, tạm ẩn/hiện lại.

Thiết kế trạng thái đề xuất:

- `delete_flg` hoặc field tương đương: xóa mềm/khôi phục.
- `status`: trạng thái nghiệp vụ của tour, ví dụ `active`, `hidden`, `draft` nếu dự án đã có.
- Không dùng chung một field cho cả "đã xóa" và "tạm ẩn".

Backend:

- Route admin rõ ràng:
  - create tour
  - update tour
  - soft delete tour
  - restore tour
  - hide tour
  - show tour
- Service xử lý business rule:
  - Không cho user thấy tour đã xóa/tạm ẩn.
  - Admin vẫn thấy tour đã tạm ẩn và có thể khôi phục tour đã xóa mềm.
  - Validate payload trước khi ghi DB.
- Model dùng query có điều kiện rõ ràng, tránh lọc sai `delete_flg/status`.

Frontend:

- Nút hành động hiển thị đúng theo trạng thái hiện tại.
- Có confirm modal/confirm action cho xóa, khôi phục, tạm ẩn.
- Sau thao tác, reload hoặc cập nhật optimistic state an toàn.
- Error message rõ nếu backend từ chối thao tác.

Tiêu chí nghiệm thu:

- Tạo tour mới thành công và xuất hiện trong admin.
- Sửa tour lưu đúng dữ liệu.
- Tạm ẩn tour thì user không thấy, admin vẫn thấy trạng thái ẩn.
- Hiện lại tour thì user thấy lại.
- Xóa mềm tour thì không xuất hiện với user.
- Khôi phục tour đã xóa mềm thành công.
- Không còn lỗi do payload thiếu field khi update.

## 6. Phase 3 - AI chatbot Gemini

Mục tiêu:

- Chatbot trả lời bằng tiếng Việt rõ ràng, dựa trên dữ liệu tour/khuyến mãi/lịch trình thật.
- API key Gemini chỉ lấy từ `.env`.
- Model dùng cấu hình linh hoạt, mặc định chọn model tốt và tối ưu cho chatbot.

Model đề xuất:

- Mặc định production: `gemini-3.5-flash` nếu tài khoản/API hỗ trợ, ưu tiên chất lượng trả lời và khả năng suy luận.
- Fallback tiết kiệm/low-latency: `gemini-2.5-flash`.
- Cấu hình bằng `GEMINI_MODEL`, không hard-code trong service.

Backend:

- Sửa `source/server/src/ai/aiService.js`:
  - Lấy model từ env.
  - Bỏ `console.log` response.
  - Bắt lỗi có kiểm soát, không lộ key/stack trace cho client.
  - Có timeout/fallback message.
- Sửa `source/server/src/services/chatService.js`:
  - Chuẩn hóa prompt tiếng Việt đúng encoding.
  - Giới hạn dữ liệu đưa vào prompt, ưu tiên chỉ lấy tour liên quan nếu query có keyword/region.
  - Thêm rule trả lời theo miền Bắc/Trung/Nam.
  - Không bịa dữ liệu khi không tìm thấy.
- Kiểm tra key Gemini:
  - Nếu key không hợp lệ hoặc không thuộc Gemini API, báo để cấp lại key đúng.

Frontend:

- Sửa text bị lỗi encoding nếu có.
- Bỏ emoji trong UI chatbot, dùng icon/image hiện có hoặc ký tự text sạch.
- Thêm gợi ý nhanh: Tour miền Bắc, Tour miền Trung, Tour miền Nam, Tour dưới 5 triệu, Khuyến mãi.
- Loading state gọn, không spam request khi đang gửi.

Tiêu chí nghiệm thu:

- Chatbot trả lời được giá tour, lịch trình, số chỗ còn lại, khuyến mãi.
- Hỏi "tour miền Bắc/Trung/Nam" trả lời đúng nhóm tour.
- Hỏi ngoài dữ liệu thì trả lời không có thông tin.
- Lỗi Gemini/API không làm crash UI.

## 7. Phase 4 - Messenger và Zalo

Mục tiêu:

- Nút Messenger/Zalo hoạt động, không để placeholder.
- UI floating contact không che nội dung quan trọng trên desktop/mobile.

Backend/Config:

- Thêm cấu hình link qua env hoặc frontend config:
  - `VITE_MESSENGER_URL`
  - `VITE_ZALO_URL`
- Không hard-code `TEN_PAGE_FACEBOOK` hoặc `SODIENTHOAI`.

Frontend:

- Kiểm tra `source/client/src/components/ChatBot.jsx` hoặc tách thành component `FloatingContact`.
- Validate link trước khi render; nếu chưa cấu hình thì ẩn hoặc disable có tooltip phù hợp.
- Đảm bảo `target="_blank"` có `rel="noreferrer"`.
- Kiểm tra responsive vị trí với chatbot.

Tiêu chí nghiệm thu:

- Click Messenger mở đúng trang/page.
- Click Zalo mở đúng link Zalo.
- Trên mobile không che nút gửi/chat.

## 8. Phase 5 - Xuất bill gửi Gmail theo form mẫu

Mục tiêu:

- Sau khi booking/thanh toán thành công, khách nhận email bill theo form mẫu trong DOCX.
- Nội dung email có đầy đủ thông tin booking và link quay lại hệ thống.

Backend:

- Thêm email service, ví dụ:
  - `source/server/src/services/emailService.js`
  - `source/server/src/services/billEmailService.js`
  - `source/server/src/utils/emailTemplates.js`
- Cấu hình env:
  - `MAIL_HOST`
  - `MAIL_PORT`
  - `MAIL_USER`
  - `MAIL_PASS`
  - `MAIL_FROM`
  - `CLIENT_BASE_URL`
- Với Gmail, dùng App Password hoặc OAuth, không dùng mật khẩu Gmail thường.
- Gửi bill khi:
  - PayOS webhook xác nhận payment paid, hoặc
  - endpoint sync payment chuyển trạng thái sang paid.
- Chống gửi trùng:
  - Thêm flag `bill_email_sent_at` nếu DB cho phép, hoặc kiểm tra payment event id/trạng thái.

Email template:

- Header đơn hàng.
- Tên tour và tổng tiền.
- Badge trạng thái thanh toán.
- Mã booking.
- Khách hàng.
- Số khách.
- Ngày khởi hành.
- Phương thức thanh toán gần nhất.
- Tạm tính.
- Khuyến mãi.
- Tổng thanh toán.
- Link xem lịch sử booking.
- Link quay lại chi tiết tour.

Tiêu chí nghiệm thu:

- Thanh toán thành công gửi email một lần.
- Email hiển thị tốt trên Gmail desktop/mobile.
- Nếu gửi email lỗi, payment/booking không rollback sai trạng thái.
- Log lỗi email có mục đích, không lộ credential.

## 9. Phase 6 - Test và regression

Backend test:

- Test tour region filter.
- Test admin create/update/delete/restore/hide/show.
- Test chat service khi Gemini lỗi hoặc không có dữ liệu.
- Test email bill template data mapping.

Frontend test/manual:

- User tour list lọc Bắc/Trung/Nam.
- Home page hiển thị đúng nhóm tour.
- Admin tour form/list thao tác đủ CRUD.
- Chatbot gửi câu hỏi, loading, lỗi API.
- Messenger/Zalo link.
- Payment success gửi bill.

Lệnh kiểm tra dự kiến:

- `npm run build`
- `npm run check`
- `npm test` nếu project có test script phù hợp.

## 10. Thứ tự triển khai đề xuất

1. Audit DB/API và xác định lỗi CRUD hiện tại.
2. Sửa model/service/admin tour để trạng thái tour ổn định.
3. Thêm/chỉnh region Bắc/Trung/Nam từ DB tới API.
4. Sửa UI user/admin cho vùng miền.
5. Sửa chatbot Gemini, prompt và config model.
6. Sửa Messenger/Zalo config.
7. Thêm email bill Gmail theo mẫu.
8. Chạy regression, dọn file tạm/log/debug.

## 11. Rủi ro cần kiểm tra trước khi code

- Key AI trong tài liệu có thể không đúng định dạng Gemini API hoặc đã hết quyền; cần test bằng request thật.
- Gmail cần App Password/OAuth, tài khoản Gmail thường có thể bị chặn nếu dùng password trực tiếp.
- Nếu DB đã có dữ liệu tour cũ, migration `region` cần default an toàn.
- Nếu PayOS webhook và sync payment cùng cập nhật trạng thái, cần chống gửi email bill trùng.
- Một số file hiện tại có thể đang bị lỗi encoding tiếng Việt; cần sửa tập trung, tránh chỉnh lan man.

## 12. Chiến lược branch theo từng phase

Phase 0 và Phase 1 dùng branch hiện tại `dev-bac-trung-nam` để audit, tạo plan ban đầu và triển khai chia tour Bắc/Trung/Nam. Từ Phase 2 trở đi, mỗi phase sẽ triển khai trên một branch riêng để dễ review, test và rollback nếu cần. Branch sau nên được tạo từ branch đã merge của phase trước, không gom nhiều phase vào cùng một branch.

Quy ước branch:

- Phase 0: `dev-bac-trung-nam` (branch hiện tại)
- Phase 1: `dev-bac-trung-nam` (branch hiện tại)
- Phase 2: `codex/phase-2-admin-tour-crud-status`
- Phase 3: `codex/phase-3-gemini-chatbot`
- Phase 4: `codex/phase-4-contact-links`
- Phase 5: `codex/phase-5-gmail-bill`
- Phase 6: `codex/phase-6-regression-cleanup`

Quy trình cho mỗi phase:

1. Tạo branch mới theo đúng tên phase.
2. Chỉ sửa các file thuộc phạm vi phase đó.
3. Chạy test/build liên quan trước khi kết thúc phase.
4. Review lại diff, xóa file tạm/log/debug nếu có.
5. Báo cáo file tạo/sửa/xóa và test đã chạy.
6. Merge phase hiện tại xong mới bắt đầu branch phase tiếp theo.
