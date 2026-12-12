# iOS 3.8.15+163 — Patch 1

Published to Shorebird Stable on 2026-10-27. App ID: `6c351c5c-eab0-4e29-8001-4b559248254e`; release ID: `928844`; patch ID: `753743`. Server readback confirms channel `stable` and `is_rolled_back: false`.

Source: `dd9e0ca`, including recovery commit `f9e10f3`. This is a Dart patch to the existing release, not a new app release. No Android patch was published.

Changes:
- Correct Slim factory reset to send `FF AA FA 00 A3`; retain Screen's legacy payload.
- Offer a read-only firmware recheck after unverified installation.
- Retain and share bounded update/reset diagnostic logs, including offline access from Settings.

Validation: 209 Flutter tests passed, one skipped, with the existing macOS Isar native library configured. Changed-file static analysis passed. Shorebird dry run and publication both passed native/asset compatibility checks without overrides. Published arm64 payload: 2,644,331 bytes, 93.58% linked code; artifact SHA256 `f434fce8cb5301809fa705a85a2526acd3b442c667c5fdb58d5709d9d84ddb8a`.

Activation: Settings → AirSpot App Updates → download; fully close and reopen when no device update is running. Reproduce the issue once, then Share update log. Past attempts cannot be reconstructed. Actual patch activation and factory reset on Rob's device remain to be verified.

Firmware handoff: the user elected to upload 0.22.9 personally. The supplied DFU ZIP was checked against the signed production build and previously hardware-tested image. ZIP SHA256 `5299b12aa87020ad30e696eb0fbf559d510112bfd672092d8483488661a052c9`. No firmware admin-site mutation was made in this task.
