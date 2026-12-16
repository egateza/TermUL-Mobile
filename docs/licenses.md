# Lisensi dependensi

Dihasilkan dari `pubspec.lock` pada 2026-10-15. Setiap paket hosted diperiksa dua arah: (1) berkas `LICENSE` di arsip paket, dan (2) tag `license:` dari API pub.dev (`/api/packages/<nama>/score`). Kolom "Cocok" bernilai ya bila keduanya sama. Klasifikasi `LICENSE` memakai pencocokan teks; ini bukan pembacaan hukum.

- Paket hosted diperiksa: **95**; cocok: **95**; tidak cocok atau gagal diambil: **0**.
- Paket berlisensi copyleft (GPL, LGPL, AGPL, MPL): **0**.
- Paket SDK (flutter, flutter_driver, flutter_localizations, flutter_test, flutter_web_plugins, fuchsia_remote_debug_protocol, integration_test, sky_engine) mengikuti lisensi Flutter SDK (BSD-3-Clause); `sky_engine` memuat Apache-2.0.
- `xterm` 4.0.0 (MIT) dipakai, bukan `xterm3` (AGPL-3.0).
- `pinenacl` 0.6.0 (MIT) menjadi dependensi langsung pada 2026-10-18 untuk memverifikasi tanda tangan Ed25519 `manifest.json` rilis (lihat `docs/release.md`). Versinya sama dengan yang sudah dipakai `dartssh2`, jadi `pubspec.lock` tidak menambah paket; lisensi dibaca ulang dari arsip paket (`LICENSE`: MIT).
- Font (dibundel di `assets/fonts`, diambil dari repo google/fonts commit `94301472b4d809299b4775bc6502592b83dd6934`, berkas lisensi dibaca): IBM Plex Sans (`IBMPlexSans-Variable.ttf`, SIL OFL 1.1, hak cipta IBM Corp., nama font cadangan "Plex") dan JetBrains Mono (`JetBrainsMono-Variable.ttf`, SIL OFL 1.1, JetBrains Mono Project Authors). Berkas lisensi: `assets/fonts/OFL-*.txt`. Font dipakai tanpa modifikasi.
  - sha256 `IBMPlexSans-Variable.ttf`: `3b031aa4216174205bd8471f88a49b91f093169e9e87bd5262242bc5967fe2e3`
  - sha256 `JetBrainsMono-Variable.ttf`: `48715a42ec242c21e9f02692891e147d022299a52e48d5e413e1a942193ffeda`
- Ikon (2026-12-16): paket **Termul Line** dari prototipe milik pemilik `termul-icon-pack` (`packs/termul-line.js`), dibuat untuk TermUL; tidak ada dependensi baru (dirender dengan `path_drawing`). Data path dihasilkan oleh `tool/gen_icons.mjs` ke `lib/shared/widgets/termul_icons.g.dart`. Ikon logo OS di paket adalah bentuk sederhana, bukan logo resmi (catatan paket); belum dipakai di layar mana pun.
- Belum diverifikasi: paket yang belum ditambahkan, dan apakah paket platform non-Android ikut masuk APK.
- Perbarui berkas ini setiap `pubspec.lock` berubah.

| Paket | Versi | Jenis | Lisensi (LICENSE) | Lisensi (pub.dev) | Cocok |
|---|---|---|---|---|---|
| `crypto` | 3.0.7 | direct | bsd-3-clause | bsd-3-clause | ya |
| `dartssh2` | 4.1.0 | direct | mit | mit | ya |
| `file_selector` | 1.1.0 | direct | bsd-3-clause | bsd-3-clause | ya |
| `flutter_riverpod` | 3.4.3 | direct | mit | mit | ya |
| `flutter_secure_storage` | 11.2.0 | direct | bsd-3-clause | bsd-3-clause | ya |
| `intl` | 0.20.3 | direct | bsd-3-clause | bsd-3-clause | ya |
| `local_auth` | 3.0.2 | direct | bsd-3-clause | bsd-3-clause | ya |
| `path_drawing` | 1.0.1 | direct | mit | mit | ya |
| `pinenacl` | 0.6.0 | direct | mit | mit | ya |
| `path_provider` | 2.1.6 | direct | bsd-3-clause | bsd-3-clause | ya |
| `uuid` | 4.6.0 | direct | mit | mit | ya |
| `xterm` | 4.0.0 | direct | mit | mit | ya |
| `flutter_lints` | 6.0.0 | dev | bsd-3-clause | bsd-3-clause | ya |
| `args` | 2.7.0 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `asn1lib` | 1.6.5 | transitive | bsd-2-clause | bsd-2-clause | ya |
| `async` | 2.13.1 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `boolean_selector` | 2.1.2 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `characters` | 1.4.1 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `clock` | 1.1.3 | transitive | apache-2.0 | apache-2.0 | ya |
| `code_assets` | 1.2.1 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `collection` | 1.19.1 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `convert` | 3.1.2 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `cross_file` | 0.3.5+5 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `equatable` | 2.1.0 | transitive | mit | mit | ya |
| `fake_async` | 1.3.3 | transitive | apache-2.0 | apache-2.0 | ya |
| `ffi` | 2.2.0 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `ffi_leak_tracker` | 0.1.2 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `file` | 7.0.1 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `file_selector_android` | 0.5.2+11 | transitive | bsd-3-clause, apache-2.0 | apache-2.0, bsd-3-clause | ya |
| `file_selector_ios` | 0.5.3+6 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `file_selector_linux` | 0.9.4+1 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `file_selector_macos` | 0.9.5+1 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `file_selector_platform_interface` | 2.7.0 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `file_selector_web` | 0.9.5 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `file_selector_windows` | 0.9.3+6 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `fixnum` | 1.1.1 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `flutter_plugin_android_lifecycle` | 2.0.35 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `flutter_secure_storage_darwin` | 0.4.3 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `flutter_secure_storage_linux` | 3.0.3 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `flutter_secure_storage_platform_interface` | 2.1.1 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `flutter_secure_storage_web` | 2.1.1 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `flutter_secure_storage_windows` | 4.2.2 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `hooks` | 2.0.2 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `http` | 1.6.0 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `http_parser` | 4.1.2 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `jni` | 1.1.0 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `jni_flutter` | 1.0.4+1 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `jni_util` | 1.0.0 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `leak_tracker` | 11.0.2 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `leak_tracker_flutter_testing` | 3.0.10 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `leak_tracker_testing` | 3.0.2 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `lints` | 6.1.0 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `listen` | 1.0.1 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `local_auth_android` | 2.3.0 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `local_auth_darwin` | 2.0.4 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `local_auth_platform_interface` | 1.1.0 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `local_auth_windows` | 2.0.2 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `logging` | 1.3.0 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `matcher` | 0.12.20 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `material_color_utilities` | 0.13.0 | transitive | apache-2.0 | apache-2.0 | ya |
| `meta` | 1.18.3 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `objective_c` | 9.5.0 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `package_config` | 3.0.0 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `path` | 1.9.1 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `path_parsing` | 1.1.0 | transitive | mit | mit | ya |
| `path_provider_android` | 2.3.1 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `path_provider_foundation` | 2.6.0 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `path_provider_linux` | 2.2.2 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `path_provider_platform_interface` | 2.1.3 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `path_provider_windows` | 2.3.0 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `platform` | 3.2.0 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `plugin_platform_interface` | 2.1.8 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `pointycastle` | 4.0.0 | transitive | mit | mit | ya |
| `process` | 5.0.6 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `pub_semver` | 2.2.1 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `quiver` | 3.2.2 | transitive | apache-2.0 | apache-2.0 | ya |
| `record_use` | 0.6.0 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `riverpod` | 3.4.3 | transitive | mit | mit | ya |
| `source_span` | 1.10.2 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `stack_trace` | 1.12.2 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `state_notifier` | 1.0.0 | transitive | mit | mit | ya |
| `stream_channel` | 2.1.4 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `string_scanner` | 1.4.1 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `sync_http` | 0.3.1 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `term_glyph` | 1.2.2 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `test_api` | 0.7.12 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `typed_data` | 1.4.0 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `vector_math` | 2.4.0 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `vm_service` | 15.3.0 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `web` | 1.1.1 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `webdriver` | 3.2.0 | transitive | apache-2.0 | apache-2.0 | ya |
| `win32` | 6.4.0 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `xdg_directories` | 1.1.0 | transitive | bsd-3-clause | bsd-3-clause | ya |
| `yaml` | 3.1.4 | transitive | mit | mit | ya |
| `zmodem` | 0.0.6 | transitive | mit | mit | ya |
