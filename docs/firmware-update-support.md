# Firmware update and factory-reset support logs

The app retains the latest eight update/recheck/reset attempts, capped at 300 events per attempt. Reports include UTC timestamps, the device identifier, target firmware hash/version, image slot flags, Bluetooth verification failures, live-reading availability, and final outcomes. App release and current Shorebird patch are included when available. Download URLs and local file paths are redacted from exception details. No automatic upload occurs.

Ask the customer to install the app patch, fully close/reopen the app when no device update is running, and reproduce the issue once. Then select **Share update log** in the failure dialog or app **Settings**. The JSON export works without Bluetooth and survives app restarts. The existing **Export Diagnostics** additionally reads the Slim's retained sensor/restart journal, but requires a connection. Logs cannot reconstruct attempts made before logging was installed. A session without a terminal success/failure event may have been interrupted.

Slim reset requests must be `FF AA FA 00 A3`. The legacy Screen request `FF AA FA 01 01 A5` is ignored by Slim's empty-payload gate. A successful BLE write is never treated as reset success: local readings/settings are cleared only after a valid Slim success acknowledgement. A timeout means an unknown outcome and preserves local data.

Firmware 0.22.9's signed image was verified against the production key and the hardware-tested image digest `45878bd76ce8cb9213c8d5731a3d7b28d5c8728f194985d7ac43e11f4c6cae93`. Its recovery-aware confirmation fix is separate from the app's factory-reset packet fix.
