# KAIZEN.GM1.0 v2 - Android/iOS

Ứng dụng mã nguồn Expo + Supabase cho quản lý máy móc thiết bị, sửa chữa, bảo hành.

## Thiết lập
1. Tạo dự án Supabase của bạn. Mở SQL Editor, chạy `schema.sql` trên dự án MỚI.
2. Trong Supabase Authentication, bật đăng nhập Email. Nếu bật xác nhận email, xác nhận trước khi đăng nhập.
3. Sao chép `.env.example` thành `.env`, thay URL và publishable key. **KHÔNG bao giờ dùng secret/service_role key trong app.**
4. Cài Node.js LTS; chạy `npm install`, sau đó `npx expo install --fix` để đồng bộ dependency với Expo SDK, rồi `npx expo start`.
5. Đăng ký người dùng bằng email trong app. Mọi tài khoản tự đăng ký đều là **khách hàng**. Trong SQL Editor quản trị, cấp vai trò quản lý và kỹ thuật viên theo hướng dẫn cuối `schema.sql`. Không cho người dùng tự chọn vai trò đặc quyền.
6. Android: `npm install -g eas-cli`, `eas login`, `eas build:configure`, `eas build --platform android --profile preview`.
7. iOS: `eas build --platform ios --profile preview`; cần tài khoản Apple Developer và cấu hình ký ứng dụng/thiết bị thử nghiệm.

## Đã triển khai trong mã nguồn
- Đăng ký/đăng nhập email + mật khẩu qua Supabase Auth; phiên đăng nhập được lưu trên điện thoại.
- Ba vai trò; quyền truy cập dữ liệu kiểm soát ở PostgreSQL bằng RLS và trigger.
- Khách hàng tạo yêu cầu, theo dõi, xác nhận; quản lý phân công và xem thống kê; kỹ thuật viên cập nhật tiến độ, kết quả.
- CSDL PostgreSQL và đăng ký sự kiện realtime để làm mới danh sách giữa các điện thoại.

## Giới hạn quan trọng
- **Chưa có tài khoản Supabase thực tế, chưa chạy SQL lên máy chủ, chưa build APK/IPA và chưa kiểm thử trên thiết bị.** Phải cấu hình trước khi dùng.
- Đây là mã nguồn nền tảng, chưa phải sản phẩm triển khai thương mại: chưa có ảnh thiết bị, tệp bảo hành, thông báo đẩy, nhật ký kiểm toán, quy trình khôi phục dữ liệu, thử nghiệm bảo mật, reset mật khẩu trong giao diện.
- Màn hình quản lý hiện cấp quyền tài khoản bằng SQL Editor, chưa có UI quản lý tài khoản. Cần bổ sung API quản trị an toàn để làm chức năng đó.
- Đối với môi trường sản xuất cần kiểm thử chính sách RLS/trigger và luồng chuyển trạng thái, sao lưu và giám sát.
