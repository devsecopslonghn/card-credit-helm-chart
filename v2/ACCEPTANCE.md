# Nghiệm thu Card Credit v2 ngày 26/12/2026

Phạm vi là sổ cá nhân VND và lịch nhắc theo Asia/Ho_Chi_Minh. Chỉ dùng dữ liệu tổng hợp.
Mỗi hàng dưới đây yêu cầu tất cả hành vi trong hàng cùng đạt. Các bước kiểm tra
thủ công và mô phỏng hạ tầng được phân biệt với các bài kiểm tra có trong Git.

| Yêu cầu | Hành vi mong đợi | Bằng chứng | Kết quả |
| --- | --- | --- | --- |
| Tổng quan | Tách số dư tháng khỏi mọi tháng, cộng đủ các thẻ trùng hạn, tách quá hạn, chuyển năm, hiển thị trạng thái trống và đã trả | [Kiểm thử số dư](https://github.com/devsecopslonghn/card-credit-fe/blob/213b53ec9eaf959941eecc036816dd9e8878fa46/tests/e2e/ledger.spec.ts) và [luồng chính](https://github.com/devsecopslonghn/card-credit-fe/blob/213b53ec9eaf959941eecc036816dd9e8878fa46/tests/e2e/flows.spec.ts) | Đạt |
| Bố cục | Số tiền không tràn, focus thấy được, trạng thái có chữ, thao tác chính cao ít nhất 44 px | Chromium 320, 390, 768, 1024 và 1440 px với [kiểm tra bố cục](https://github.com/devsecopslonghn/card-credit-fe/blob/213b53ec9eaf959941eecc036816dd9e8878fa46/tests/e2e/design.spec.ts) và tên dài, giá trị lớn trong ledger.spec.ts | Đạt |
| Nhập nguồn | Văn bản, EML và PDF chỉ tạo nháp. Đối chiếu, sửa và xác nhận mới ghi số tiền. Không cộng trùng khi gửi lại hoặc chuyển dư nợ | [Kiểm thử nghiệp vụ](https://github.com/devsecopslonghn/card-credit-be/blob/5a2b7432ad852ae1da7990517396c58066067531/tests/domain.test.ts) và hai lần xác nhận đồng thời qua API | Đạt |
| Tệp lỗi và thiếu dữ liệu | Từ chối PDF hỏng hoặc sai mật khẩu. Mở đúng mật khẩu, không lưu mật khẩu. PDF ảnh báo thiếu OCR và để trống số tiền | Thử multipart qua Nginx và Chromium 320 px, kiểm tra bản nháp, phản hồi, trường mật khẩu và SQLite. Tải lại cùng PDF giữ nguyên số nháp | Đạt |
| Ghi sổ | 3.000.000 trừ 1.200.000 còn 1.800.000. Mất phản hồi rồi thử lại giữ 1.800.000. Trả đủ còn 0, hoàn tác khoản cuối trở về 1.800.000 | [API và transaction](https://github.com/devsecopslonghn/card-credit-be/blob/5a2b7432ad852ae1da7990517396c58066067531/tests/api.test.ts), ledger.spec.ts, đối chiếu riêng UI, API, SQLite trên 390 và 1440 px | Đạt |
| Nhận thư | Báo lỗi tìm thư, không tiến con trỏ, đọc lại sau khởi động, bỏ qua thư trùng | Máy chủ IMAP TLS trên loopback từ chối SEARCH, sau đó cho đọc lại. Một nháp, không có khoản phải trả trước xác nhận | Đạt |
| Nhắc hạn | Bắt đầu lúc 09:00 giờ Việt Nam theo các mốc 7/3/1/0 và hằng ngày quá hạn. Đọc lại số còn thiếu, dừng khi tắt hoặc trả đủ | [Kiểm thử lịch](https://github.com/devsecopslonghn/card-credit-be/blob/5a2b7432ad852ae1da7990517396c58066067531/tests/reminders.test.ts) và SMTP TLS giả lập qua giao thừa. Thử 08:59 và 09:00, nhận 6 thư cho 4 mốc và 2 ngày quá hạn | Đạt |
| Lỗi gửi | Phân biệt đang chờ, máy chủ nhận, hủy và hết lượt thử. Giữ mã thư khi thử lại | SMTP TLS trả 451. Sau khi mở lại SQLite, lần gửi kế tiếp dùng 1.800.000. Kịch bản khác dừng sau 5 lần lỗi. Khoản trả đủ khi chờ bị loại | Đạt |
| Quyền | Đăng nhập, thoát và vào lại. Truy cập công khai độc lập demo. Chặn Origin khác và giới hạn tần suất | Hai Fastify riêng qua Nginx. Kiểm tra session, health, 401, 403 và 429 qua bộ kiểm tra API | Đạt |
| Lưu bền | Sao lưu trực tuyến, khởi động lại, phục hồi sang tệp mới có cùng số dư và lịch sử | SQLite integrity_check trả ok. So sánh 4 sao kê, 5 dòng thanh toán và lịch sử gửi giữa bản sao và dữ liệu thử, đối chiếu lại API | Đạt |
| Hợp đồng và proxy | FE dùng cùng shared/domain.ts với BE, gọi /api qua Nginx | [CI FE](https://github.com/devsecopslonghn/card-credit-fe/actions/runs/51936450259), [CI BE](https://github.com/devsecopslonghn/card-credit-be/actions/runs/51935932042), Node 24.24.0, 13 ca Chromium và 40 ca BE. Luồng Nginx riêng có bật và tắt nhắc hạn | Đạt |
| Chart và phiên bản | Render root và v2, mặc định có mật khẩu, hồ sơ production giữ publicAccess, không bật demo hoặc seed, một BE Recreate, PVC riêng có keep, đúng upstream | [Gate chart](../.agent/gates/verify.sh), lint, template và dry-run phía client. So sánh hai SHA và digest với release-metadata của hai CI trên | Đạt |

## Kiểm tra bản phát hành

Đã kiểm tra 12/12 hàng trên. Bản thử chạy bản dựng từ hai commit đã gộp,
với nhãn bản thử và nút điền dữ liệu giả. Đối chiếu nội dung các tệp tĩnh
và mã máy chủ với lớp image linux/amd64 theo digest trong [values.yaml](values.yaml).
Đã chạy riêng Nginx và Fastify từ hai hệ thống tệp image đã xác minh, trong
user namespace với UID 101 và 1000, cổng loopback riêng, SQLite mới. Chromium
390 px đã nhập PDF mã hóa, xác nhận, ghi một phần và hoàn tác. Phép thử này
không bao gồm entrypoint của container, volume hay ingress Kubernetes.

## Giới hạn và quay lui

- Chromium mô phỏng kích thước và thao tác chạm. Chưa thử điện thoại vật lý.
- Chỉ máy chủ thử nhận thư. SMTP xác nhận tiếp nhận, thư vẫn có thể bị lặp nếu lỗi sau khi máy chủ đã nhận. Chưa xác minh hộp thư thật hoặc tài liệu ngân hàng thật.
- [Ứng dụng Argo đã được gỡ](https://github.com/devsecopslonghn/k8s-namepsace-chart/commit/d58fcb84aaabe03717c7af2a756870275458122d). Khi kiểm tra không có namespace, ingress hay ứng dụng Argo tương ứng. Đường health cũ trả HTTP 404. Không thực hiện sync, đổi ingress, migration, reset hoặc ghi sổ trên hệ thống thật.
- Để quay lui cặp image trong Git, tạo PR khôi phục riêng hai tag v2 từ [699ec8d](https://github.com/devsecopslonghn/card-credit-helm-chart/blob/699ec8d3f6210c162b220e19a99d5c9f4cc9895b/v2/values.yaml). Giữ dữ liệu, PVC và chart gốc. Không chuyển sang Mongo hoặc tái tạo ứng dụng Argo khi quay lui tag.
