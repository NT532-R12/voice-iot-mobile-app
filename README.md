# NT532 Smart Room mobile client

Flutter client for the sibling `voice-iot-backend`: voice recognition in Vietnamese, English and Japanese, backend-managed accounts, and optional Gemini translation.

## Setup and run

Install a current Flutter SDK with Android tooling (and Xcode/CocoaPods on macOS for iOS). The Android and iOS platform scaffolding is included. Then run:

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```

Verify that the resulting Android manifest retains microphone, internet, network-state permissions and cleartext traffic, and that the iOS plist and Podfile retain microphone permission and the local HTTP setting. Android uses API 23 or newer; iOS uses 13.0 or newer. Production releases require your own application ID, signing configuration, and appropriate transport security policy.

For the existing Windows setup, Flutter is installed locally under `.tooling` (not committed). Use `.\.tooling\flutter\bin\flutter.bat` in place of `flutter`. Gradle 9.5 requires a compatible JDK; the installed Android Studio JDK is used on this machine.

To start the backend in the existing Conda environment from the sibling backend directory:

```powershell
conda run --no-capture-output -n nt532-project python -m uvicorn app.main:app --host 0.0.0.0 --port 8000
```

Register or log in using the backend URL shown on the login screen. The backend URL defaults to `http://10.0.2.2:8000` for the Android emulator and `http://localhost:8000` otherwise. On a physical phone, `localhost` means the phone: set the backend URL to the computer's LAN IP, e.g. `http://192.168.1.10:8000`, or a reachable NodePort/ALB. **Continue with Local Backend Mode** bypasses login for local testing. A WebSocket cloud icon reports the live connection independently of device online status.

## Backend accounts

The mobile and web apps use the same SQLite accounts and revocable sessions from the backend. Sessions are stored in platform secure storage on mobile. Existing Firebase accounts are not migrated, and email password reset is not available. The user database lives on the backend data volume; back it up before modifying storage.

## Notes

- The Gemini key is entered in Settings and stored in SharedPreferences on the device. It is sent directly to Google's Gemini API. SharedPreferences is not a secrets vault; for production use a server-side proxy or secure credential design, restrict the key, and use HTTPS.
- Voice/room HTTP and WebSocket endpoints still have no authorization, and voice history is shared by device ID rather than private per account. Local mode bypasses login. Use only on a trusted network until authorization, rate limiting and TLS are implemented; account login does not protect these endpoints.
- The backend has no voice-history delete endpoint. Clear removes the visible session list only; refresh reloads server history. Backend logs are not deleted.
- Control commands are asynchronous; the UI waits for edge status/ack events instead of claiming a switch has changed when a request is accepted.
- WAV recordings are temporary local files. Upload uses 16 kHz mono WAV, and the language hint can be left automatic.
- Results inferred on the Pi in edge mode are published through `/api/voice/results`; server-offloaded results are already published by `/api/voice/command`. Reopening the app restores the most recent stored result for the selected device.
