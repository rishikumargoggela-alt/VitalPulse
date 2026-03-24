# VitalPulse

VitalPulse is a Flutter-based Android health monitoring application for ESP32-powered patient telemetry.

## Highlights

- BLE device discovery and connection flow for ESP32 devices
- Live heart-rate and temperature dashboard
- Patient management with local SQLite persistence
- Session history, graphs, and auto-generated health reports
- Testing mode with simulated sensor data
- PDF export for reports

## Expected ESP32 Payload

```text
HEART:78,TEMP:36.7
```

## Run

1. Install Flutter 3.22+ and Android toolchain.
2. If Flutter asks for missing generated platform files, run `flutter create .` inside this folder once.
3. Run `flutter pub get`.
4. Launch with `flutter run`.

## GitHub APK Release

1. Create a GitHub repository and push this project.
2. Push a tag like `v1.0.0`.
3. GitHub Actions will build `VitalPulse` and publish the APK in the GitHub Release assets.
4. Open the Release page on your phone and download the attached APK.

The workflow file is [android-release.yml](/C:/Users/Rishikumar/OneDrive/VISUAL%20STUDIO/VitalPulse/.github/workflows/android-release.yml).

If you only want a downloadable build artifact without making a Release, run the workflow manually from the GitHub Actions tab and download the `vitalpulse-apk` artifact.

## Notes

- The BLE listener subscribes to the first notifying characteristic discovered on the selected device.
- If your ESP32 firmware uses a fixed service/characteristic UUID, update `BluetoothMonitoringService` accordingly for stricter pairing.
