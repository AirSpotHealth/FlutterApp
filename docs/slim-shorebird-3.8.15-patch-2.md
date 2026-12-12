# iOS 3.8.15+163 — Patch 2

Published to Shorebird Stable on 2026-11-10. App ID: `6c351c5c-eab0-4e29-8001-4b559248254e`; release ID: `928844`; patch ID: `793710`. Server readback confirms channel `stable` and `is_rolled_back: false`. No Android patch was published.

Source: working-tree changes on `a04c66a`. The exact source diff is saved in `../diagnostics/mobile-shorebird-2026-11-10/source.patch`, SHA256 `c7a800a09b37c6d1e3604ae3e8a54732b884e0e678cfed69cc6501bacefbdb1f`.

Changes:
- Decode Slim 0.22.11 nPM charger status to distinguish active charging, pad detected without charging, and charger faults; retain older-firmware fallback.
- Show corresponding battery indicators and Slim status guidance.
- Apply the Slim 40% update battery pre-check, using actual charging status when available, and include known battery level in update rejection guidance. Screen retains its 20% threshold.

Validation: changed-file static analysis passed; 211 Flutter tests passed, one existing skip. Tests used the existing macOS IsarPlusCore library. Shorebird dry run and publication passed compatibility checks without native or asset overrides. Source diff hash was unchanged between validation and publication.

Published arm64 payload: 2,610,579 bytes; 92.70% linked code; SHA256 `a99c3c9da63f6a95072295f9d1a74b588a7c42f9c715501f835f082042389f81`. Server readback is saved in `../diagnostics/mobile-shorebird-2026-11-10/published-patches.json`.

Activation: Settings → AirSpot App Updates → download, then fully close and reopen when no device firmware update is running. Activation and UI behavior on a physical phone remain to be verified.
