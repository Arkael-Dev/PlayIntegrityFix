![Arkael Integrity Fix](https://raw.githubusercontent.com/Arkael-Dev/PlayIntegrityFix/inject_s/webui/public/icon.jpg)

# Arkael Integrity Fix

Fork of [KOWX712/PlayIntegrityFix](https://github.com/KOWX712/PlayIntegrityFix) (branch `inject_s`), originally by **chiteroman** and **KOWX712**, maintained by **Arkael**.

This module spoofs a Pixel fingerprint so Play Integrity verdicts and Play Protect certification can pass on rooted devices. It does not hide root and is not made to avoid detection in other apps.

## What this fork adds

- **Real-time Play Protect certification status in the WebUI** — open the module WebUI and it reads the certification status straight from Play Store data on the device: **Device is certified** / **Device is not certified**. No checker app needed.
- **Check in Play Store button** — opens Play Store so you can verify yourself in Settings > About > Play Protect certification.
- **Import PIF from the WebUI** — import `pif.prop` or `pif.json`; JSON is converted to the proven `pif.prop` format and installed right away, no reboot needed.
- **Action button** — reinstalls the embedded fingerprint and keybox in one tap, no reboot needed.
- **Clear Play Store data button** — clears Play Store data only (`com.android.vending`). Google Play services data is never cleared.
- **Auto language** — the WebUI follows the phone system language (Indonesian / English).
- Embedded Pixel fingerprint and keybox, installed automatically to:
  - `/data/adb/modules/playintegrityfix/pif.prop`
  - `/data/adb/tricky_store/keybox.xml`

## Requirements

- Root with Zygisk: Magisk built-in Zygisk, [ZygiskNext](https://github.com/Dr-TSNG/ZygiskNext), [NeoZygisk](https://github.com/JingMatrix/NeoZygisk), or [ReZygisk](https://github.com/PerformanC/ReZygisk). KernelSU / APatch supported.
- [TrickyStore](https://github.com/5ec1cff/TrickyStore) for the keybox.

## Install

1. Flash the module ZIP in your root manager.
2. Run the module **Action** once to install the embedded fingerprint and keybox.
3. Open the module **WebUI** to see the real-time Play Protect certification status.
4. No reboot needed.

To use a different fingerprint, import a `pif.prop` / `pif.json` from the WebUI, or edit `/data/adb/modules/playintegrityfix/pif.prop` manually.

## Options (`pif.prop`)

- **spoofBuild**: spoof fingerprint field, enabled by default.
- **spoofProps**: spoof props when GMS reads system props, enabled by default.
- **spoofProvider**: custom keystore provider, enable when not using TrickyStore.
- **spoofSignature**: spoof ROM signature, enable when your ROM is signed by testkey.
- **spoofVendingSdk / spoofVendingFinger**: spoof SDK/fingerprint to Play Store. Disabled by default in this fork.

## Credits

- **chiteroman** — original Play Integrity Fix.
- **KOWX712** — inject-s fork this project is based on.
- **Arkael** — this fork: real-time certification status, PIF import, Action/WebUI flow.
- [kdrag0n](https://github.com/kdrag0n/safetynet-fix) & [Displax](https://github.com/Displax/safetynet-fix) for the original idea.
- [osm0sis](https://github.com/osm0sis) for autopif2.sh, improved by [backslashxx](https://github.com/backslashxx) & [KOWX712](https://github.com/KOWX712).

## License

GPL-3.0, same as the upstream project.
