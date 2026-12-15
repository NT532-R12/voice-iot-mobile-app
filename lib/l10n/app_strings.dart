/// Lightweight bilingual (Vietnamese / English) UI copy helper.
class S {
  const S(this.vi);
  final bool vi;

  String t(String vietnamese, String english) => vi ? vietnamese : english;

  String get appTitle => 'Smart Room';
  String get cancel => t('Hủy', 'Cancel');
  String get save => t('Lưu', 'Save');
  String get clear => t('Xóa', 'Clear');
  String get logout => t('Đăng xuất', 'Log out');

  // Navigation
  String get navVoice => t('Nhận diện', 'Voice');
  String get navRecorder => t('Ghi âm', 'Recorder');
  String get navRoom => t('Phòng thông minh', 'Smart Room');
  String get navSettings => t('Cài đặt', 'Settings');

  // Home / AppBar
  String get wsConnected => t('Đã kết nối WebSocket', 'WebSocket connected');
  String get wsDisconnected => t('Mất kết nối WebSocket', 'WebSocket disconnected');
  String get toggleTheme => t('Đổi giao diện sáng/tối', 'Toggle theme');
  String get logoutTitle => t('Đăng xuất?', 'Log out?');
  String get logoutConfirm => t('Kết thúc phiên làm việc hiện tại?', 'End this session?');

  // Auth screen
  String get createAccount => t('Tạo tài khoản', 'Create account');
  String get welcomeTitle => t('Chào mừng đến Smart Room', 'Welcome to Smart Room');
  String get username => t('Tên người dùng', 'Username');
  String get enterUsername => t('Vui lòng nhập tên người dùng', 'Enter a username');
  String get email => 'Email';
  String get enterEmail => t('Vui lòng nhập email hợp lệ', 'Enter an email');
  String get password => t('Mật khẩu', 'Password');
  String get passwordTooShort => t('Dùng ít nhất 8 ký tự', 'Use at least 8 characters');
  String get confirmPassword => t('Xác nhận mật khẩu', 'Confirm Password');
  String get passwordMismatch => t('Mật khẩu không khớp', 'Passwords do not match');
  String get pleaseWait => t('Vui lòng đợi…', 'Please wait…');
  String get signUp => t('Đăng ký', 'Sign up');
  String get login => t('Đăng nhập', 'Login');
  String get haveAccount => t('Đã có tài khoản? Đăng nhập', 'Already have an account? Login');
  String get noAccount => t('Chưa có tài khoản? Đăng ký', "Don't have an account? Sign up");
  String get forgotPassword => t('Quên mật khẩu?', 'Forgot your password?');
  String get resetPassword => t('Đặt lại mật khẩu', 'Reset password');
  String get send => t('Gửi', 'Send');
  String get resetSent => t('Đã gửi yêu cầu đặt lại mật khẩu.', 'Password reset email requested.');
  String get continueLocal => t('Tiếp tục với chế độ Backend nội bộ', 'Continue with Local Backend Mode');

  // Voice screen
  String get voiceResults => t('Kết quả nhận diện giọng nói', 'Voice results');
  String get noVoiceResult => t('Chưa có kết quả giọng nói', 'No voice result yet');
  String get noVoiceSubtitle => t('Gửi lệnh văn bản hoặc thu âm một đoạn thoại.', 'Send a text command or record a clip.');
  String get translate => t('Dịch', 'Translate');
  String get originalText => t('Bản gốc', 'Original');
  String get missingGeminiKey => t('Vui lòng nhập Gemini API key trong mục Cài đặt.', 'Set your Gemini API key in Settings.');
  String get quickTextCommand => t('Lệnh văn bản nhanh', 'Quick text command');
  String get history => t('Lịch sử', 'History');
  String get clearHistoryTooltip => t('Xóa danh sách hiển thị', 'Clear visible history');
  String get clearHistoryTitle => t('Xóa danh sách hiển thị?', 'Clear visible history?');
  String get clearHistoryBody => t(
        'Thao tác này chỉ xóa danh sách trong phiên hiện tại. Backend không hỗ trợ API xóa nên kéo làm mới sẽ tải lại.',
        'This only clears the list in this session. The backend does not provide a delete endpoint, so refreshing restores it.',
      );
  String get noHistory => t('Chưa có lịch sử để hiển thị.', 'No history to display.');

  String languageName(String key) => switch (key) {
        'Vietnamese' => t('Tiếng Việt', 'Vietnamese'),
        'English' => t('Tiếng Anh', 'English'),
        'Japanese' => t('Tiếng Nhật', 'Japanese'),
        _ => key,
      };

  // Recorder screen
  String get voiceRecorder => t('Thu âm giọng nói', 'Voice recorder');
  String get micPermissionError => t(
        'Cần cấp quyền Micro. Vui lòng bật trong Cài đặt hệ thống.',
        'Microphone permission is required. Enable it in system settings.',
      );
  String get emptyRecordingError => t('Bản ghi âm bị trống. Vui lòng thử lại.', 'Recording is empty. Please try again.');
  String get stop => t('Dừng', 'Stop');
  String get record => t('Ghi âm', 'Record');
  String get playRecording => t('Nghe lại bản ghi', 'Play recording');
  String get languageHint => t('Gợi ý ngôn ngữ (tùy chọn)', 'Language hint (optional)');
  String get automatic => t('Tự động', 'Automatic');
  String get uploadCommand => t('Gửi lệnh âm thanh', 'Upload command');

  // Room screen
  String get smartRoom => t('Phòng thông minh', 'Smart room');
  String get temperatureUnknown => t('Nhiệt độ —', 'Temperature —');
  String get humidityUnknown => t('Độ ẩm —', 'Humidity —');
  String get lightUnknown => t('Ánh sáng —', 'Light —');
  String get online => t('Trực tuyến', 'Online');
  String get offline => t('Ngoại tuyến', 'Offline');
  String get fan => t('Quạt', 'Fan');
  String get led => t('Đèn LED', 'LED');
  String get autoMode => t('Chế độ tự động', 'Auto Mode');
  String get commandSentMqtt => t(
        'Đã gửi lệnh; đang chờ thiết bị phản hồi.',
        'Command sent; waiting for device acknowledgement.',
      );
  String get commandQueuedOffline => t(
        'Lệnh đã lưu ở hàng đợi ngoại tuyến; có thể chưa tới được thiết bị.',
        'Command logged as queued offline; it may not reach the device.',
      );
  String get automationRules => t('Quy tắc tự động hóa', 'Automation rules');
  String get unavailable => t('Chưa có dữ liệu', 'Unavailable');
  String get recentCommands => t('Lệnh gần đây', 'Recent commands');
  String get noCommands => t('Chưa có lệnh nào.', 'No commands yet.');
  String get benchmarkTitle => t('Benchmark • độ trễ suy luận trung bình', 'Benchmark • average inference latency');
  String get noSamples => t('Chưa có mẫu', 'No samples');
  String get edge => t('Biên (Edge)', 'Edge');
  String get server => t('Máy chủ (Server)', 'Server');
  String get enabled => t('Kích hoạt', 'Enabled');
  String get rulesRangeError => t(
        'Kiểm tra khoảng giá trị và đảm bảo ngưỡng thấp nhỏ hơn ngưỡng cao.',
        'Check ranges and ensure each low value is below its high value.',
      );
  List<String> get ruleLabels => vi
      ? const [
          'Nhiệt độ thấp °C (5–55)',
          'Nhiệt độ cao °C (10–60)',
          'Ánh sáng thấp lux (0–50000)',
          'Ánh sáng cao lux (0–50000)',
        ]
      : const [
          'Temperature low °C (5–55)',
          'Temperature high °C (10–60)',
          'Light low lux (0–50000)',
          'Light high lux (0–50000)',
        ];

  // Settings screen
  String get settings => t('Cài đặt', 'Settings');
  String get backendUrl => t('Địa chỉ Backend (URL)', 'Backend URL');
  String get backendUrlHelper => t(
        'Dùng IP mạng LAN hoặc DNS ALB khi chạy trên điện thoại thật',
        'Use a LAN address or ALB DNS on a physical device',
      );
  String get deviceId => t('Mã thiết bị (Device ID)', 'Device ID');
  String get geminiApiKey => 'Gemini API key';
  String get testConnection => t('Kiểm tra kết nối', 'Test Connection');
  String get settingsSaved => t('Đã lưu cài đặt.', 'Settings saved.');
  String get vietnameseUi => t('Giao diện Tiếng Việt', 'Vietnamese UI');
  String get darkTheme => t('Giao diện tối', 'Dark theme');
}
