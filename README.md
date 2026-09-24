# Ứng dụng Voice IoT Mobile

Ứng dụng Flutter dùng để giám sát và điều khiển prototype **Smart Room** sử dụng Raspberry Pi. Ứng dụng hiện dùng dữ liệu minh họa, được thiết kế để sau này kết nối Firebase, REST API hoặc MQTT.

## 1. Chức năng hiện có

### 1.1. Smart Room

- Hiển thị nhiệt độ phòng, độ ẩm và cường độ ánh sáng.
- Hiển thị trạng thái quạt, đèn và điều hòa.
- Bật/tắt quạt, đèn và điều hòa trực tiếp trên giao diện mẫu.

### 1.2. Quản lý Raspberry Pi

- Danh sách nhiều Pi, trạng thái Online/Offline/Pairing và Room tương ứng.
- Thêm Pi mới bằng biểu mẫu tên Pi và Room.
- Xem chi tiết CPU usage, RAM usage, CPU temperature, Disk usage, uptime, IP và hostname.
- Làm mới dữ liệu bằng nút Refresh hoặc thao tác kéo xuống.


## 2. Cấu trúc mã nguồn

```text
lib/
├── main.dart                         # Giao diện dashboard Flutter
├── models/
│   └── smart_room_snapshot.dart      # Model Smart Room và Raspberry Pi
└── data/
    └── smart_room_repository.dart    # Nguồn dữ liệu và điểm tích hợp backend
```

`PreviewSmartRoomRepository` đang cung cấp dữ liệu mẫu để phát triển giao diện. Khi backend đã sẵn sàng, thay lớp này bằng repository gọi Firebase, REST API hoặc MQTT; giao diện không cần thay đổi đáng kể.

## 3. Yêu cầu

- Flutter SDK tương thích Dart `^3.5.0`.
- Android Studio hoặc thiết bị Android đã bật Developer options và USB debugging.

## 4. Cài Flutter và Android tooling (Debian/Ubuntu)

Môi trường phát triển hiện tại là Debian 13; các lệnh dưới đây cũng phù hợp với Ubuntu/Debian. Chỉ chạy phần này nếu máy chưa có Flutter.

```bash
sudo apt-get update
sudo apt-get install -y curl git unzip xz-utils zip libglu1-mesa openjdk-21-jdk adb

mkdir -p "$HOME/develop"
git clone https://github.com/flutter/flutter.git -b stable --depth 1 "$HOME/develop/flutter"
echo 'export PATH="$HOME/develop/flutter/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc

flutter --version
flutter doctor
```

Nếu chưa có Android Studio, cách nhanh trên Debian/Ubuntu là cài qua Snap:

```bash
sudo apt-get install -y snapd
sudo snap install android-studio --classic
```

Mở Android Studio, vào **More Actions → SDK Manager** và cài các thành phần: Android SDK Platform (API mới nhất), Android SDK Build-Tools, Android SDK Command-line Tools, Android SDK Platform-Tools và Android Emulator. Sau đó chấp nhận license và kiểm tra lại:

```bash
flutter doctor --android-licenses
flutter doctor
flutter devices
```

## 5. Chạy ứng dụng Android

Sau khi cài Flutter và chuẩn bị emulator hoặc thiết bị Android, chạy trong thư mục dự án:

```bash
flutter pub get
flutter run
```

Để kiểm tra mã nguồn:

```bash
flutter analyze
flutter test
```

## 6. Hướng tích hợp hệ thống

```text
Raspberry Pi → MQTT/HTTPS → Backend hoặc Firebase → Flutter app
```

Raspberry Pi gửi dữ liệu cảm biến, trạng thái GPIO và tài nguyên hệ thống lên backend. Ứng dụng Flutter đọc dữ liệu đó để hiển thị dashboard; các lệnh bật/tắt thiết bị sẽ được gửi ngược về Pi thông qua backend hoặc MQTT.
