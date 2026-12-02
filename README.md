# OrangeFox Recovery for Samsung Galaxy Tab S8+ 5G

**Thiết bị:** Samsung Galaxy Tab S8+ 5G · **Model:** `SM-X806B` · **Codename:** `gts8p` · **CSC:** `XXV`

> [!WARNING]
> Đây là bản port không chính thức, chỉ dành cho **SM-X806B**. Không flash lên SM-X800, SM-X806N, SM-X808U hoặc thiết bị khác. Bootloader phải được mở khóa. Flash sai image có thể làm máy không khởi động; mở khóa bootloader có thể xóa dữ liệu và làm mất trạng thái bảo hành Knox.

## Thông tin nhanh

| | |
|---|---|
| Recovery | OrangeFox R12.0 Unofficial |
| Nền mã nguồn | OrangeFox 12.1 · Android 16.1 recovery tree |
| Firmware dùng cho device files | `X806BXXS9CYB1` · Android 14 |
| Kernel / DTB / DTBO / module | Trích từ firmware stock của SM-X806B |
| Cảm ứng | Đã được xác nhận hoạt động trên SM-X806B |
| Thẻ microSD | Đã nhận diện và truy cập được |
| Giải mã `/data` | Chủ thiết bị xác nhận giải mã thành công bằng mật khẩu màn hình ở bản v1.1 |

Device tree này được phát triển từ cây gts8wifi và điều chỉnh cho Galaxy Tab S8+ 5G. Xem [credits và nguồn thành phần](CREDITS.md), [thông tin build và checksum](BUILD_INFO.md), cùng [tình trạng port](PORT_STATUS.md).

## Tải recovery

Các artifact có tên:

- `OrangeFox-R12.0-Unofficial-gts8p.tar` — gói dành cho Odin trên Windows.
- `OrangeFox-R12.0-Unofficial-gts8p.img` — image recovery thô, chỉ dùng theo quy trình riêng đã xác nhận cho thiết bị.
- `OrangeFox-R12.0-Unofficial-gts8p.zip` — cài hoặc cập nhật từ một recovery tương thích.

Tải artifact từ [OrangeFox v1.1 Release](https://github.com/honhan0904/orangefox_device_samsung_gts8p/releases/tag/v1.1) và kiểm tra checksum trong [BUILD_INFO.md](BUILD_INFO.md) trước khi flash.

## Thay đổi ở v1.1

- Sửa khởi tạo khóa FBE DE để recovery nhận đúng user và giải mã `/data` bằng thông tin khóa màn hình.
- Bỏ tạo khóa wrapped `per-boot` tạm mà Samsung KeyMint không hỗ trợ trong recovery; giảm chậm lúc khởi động mà vẫn giữ giải mã thủ công.
- Sửa nhận diện và mount microSD exFAT qua `/dev/block/mmcblk1p1`.
- Giữ nguyên mapping cảm ứng đã được xác nhận hoạt động.

## Build từ source

### Yêu cầu

- Ubuntu trên WSL2 hoặc Linux, đã cài các gói phụ thuộc Android build thông dụng và `git`.
- Đủ dung lượng trống cho Android/OrangeFox source và output build.
- Script sẽ đồng bộ OrangeFox 12.1 vào `FOX_ROOT` nếu source tree chưa có sẵn.

### Các bước

Trong WSL/Linux, clone device tree và chạy helper:

```bash
git clone --branch main https://github.com/honhan0904/orangefox_device_samsung_gts8p.git "$HOME/device_samsung_gts8p"

PORT_SRC="$HOME/device_samsung_gts8p" \
FOX_ROOT="$HOME/fox_12.1" \
ARTIFACT_DIR="$HOME/build_gts8p" \
bash "$HOME/device_samsung_gts8p/build_orangefox_gts8p.sh"
```

`FOX_ROOT` là thư mục source OrangeFox; `PORT_SRC` là device tree; `ARTIFACT_DIR` là nơi chép artifact sau build. Đổi các giá trị nếu dùng đường dẫn khác. Helper tự chọn `orangefox_gts8p-userdebug`, chạy `mka recoveryimage`, kiểm tra thư viện input trước khi đóng gói và tạo TAR có `recovery.img` bên trong.

Artifact được tạo trong `$ARTIFACT_DIR`:

```text
OrangeFox-R12.0-Unofficial-gts8p.img
OrangeFox-R12.0-Unofficial-gts8p.tar
OrangeFox-R12.0-Unofficial-gts8p.zip
```

Log nằm tại `$FOX_ROOT/out/logs/gts8p-recovery-build.log`. Nếu script báo lỗi, giữ nguyên toàn bộ log; không flash artifact cũ với kỳ vọng đã chứa thay đổi mới.

## Flash bằng Odin (Windows)

Dùng cách này cho file `.tar`. OrangeFox thường khuyến nghị cài ZIP từ recovery hoặc dùng đúng phương thức flash riêng của thiết bị; **không nạp ZIP vào Odin và không dùng `fastboot flash` cho gói ZIP**. Xem [hướng dẫn cài OrangeFox](https://wiki.orangefox.tech/guides/installing_orangefox).

1. Xác nhận trong **Settings → About tablet** rằng model là `SM-X806B`. Sao lưu dữ liệu quan trọng. Bản v1.1 đã được chủ thiết bị xác nhận giải mã `/data` thành công; hãy nhập đúng PIN/mật khẩu màn hình nếu recovery hỏi.
2. Tắt máy. Mở Odin trên Windows và kết nối máy ở Download Mode bằng tổ hợp phím Samsung: giữ **Volume Up + Volume Down** khi cắm cáp USB vào PC, rồi xác nhận màn hình Download Mode.
3. Trong Odin, chọn `OrangeFox-R12.0-Unofficial-gts8p.tar` ở ô **AP**. Không nạp file `.img` hoặc `.zip` vào ô AP. Để các tùy chọn phân vùng khác ở mặc định; không bật **Re-Partition**.
4. Nhấn **Start** và chờ Odin báo **PASS**. Ngay khi màn hình tắt để máy khởi động lại, giữ **Volume Up + Side/Power** đến khi OrangeFox xuất hiện. Nếu máy vẫn ở Download Mode vì đã tắt Auto Reboot, giữ **Volume Down + Side/Power** đến lúc màn hình tắt rồi chuyển sang giữ **Volume Up + Side/Power**. Tránh để máy boot Android bình thường trước lần vào recovery đầu tiên, vì hệ thống stock có thể khôi phục recovery stock.
5. Khi OrangeFox mở lên, kiểm tra cảm ứng và các chức năng cơ bản. Không format hoặc wipe dữ liệu để xử lý lỗi giải mã.

Tên menu hoặc thời điểm giữ phím có thể khác theo phiên bản Odin/bootloader. Tổ hợp vào Recovery trên dòng Tab S8 là **Volume Up + Power/Side**; tham khảo thêm [hỗ trợ Samsung](https://www.samsung.com/uk/support/mobile-devices/how-do-i-perform-factory-reset-on-my-mobile-device/).

## Cài ZIP từ recovery

Nếu đã có OrangeFox hoặc recovery TWRP tương thích, chép file `OrangeFox-R12.0-Unofficial-gts8p.zip` vào máy, chọn **Install**, chọn ZIP rồi vuốt xác nhận. Chỉ dùng ZIP trên đúng `SM-X806B`. Không cài ZIP bằng Odin hoặc fastboot. Hướng dẫn OrangeFox nêu ZIP phải được cài từ recovery và không cần flash DFE/Multi Disabler chỉ để cài OrangeFox.

## Giới hạn đã biết

- Giải mã `/data` đã được xác nhận trên máy SM-X806B của tác giả; kết quả có thể phụ thuộc firmware và cấu hình thiết bị.
- Bản build dành cho một thiết bị cụ thể và chưa được kiểm thử rộng. Hãy giữ sẵn firmware stock đúng model để khôi phục nếu cần.
- Không dùng image của model khác, không repartition, và không flash file ZIP qua Odin/fastboot.

## Tài liệu

- [Build info và checksum](BUILD_INFO.md)
- [Tình trạng port](PORT_STATUS.md)
- [Credits và nguồn](CREDITS.md)
- [OrangeFox installation guide](https://wiki.orangefox.tech/guides/installing_orangefox)


