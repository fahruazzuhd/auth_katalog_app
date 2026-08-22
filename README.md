# Auth-Katalog App

Take-home Flutter: login DummyJSON, token di secure storage, Dio interceptor
(refresh **single-flight**), katalog produk, Riverpod.

## Cara run

```bash
flutter pub get
flutter run
```

Tes:

```bash
flutter test
flutter analyze
```

Model Freezed sudah di-generate (`*.freezed.dart` / `*.g.dart`). Kalau model diubah:

```bash
dart run build_runner build --delete-conflicting-outputs
```

### Kredensial DummyJSON

| | |
|---|---|
| Username | `emilys` |
| Password | `emilyspass` |
| API | https://dummyjson.com/docs/auth |

Login dan refresh memakai `expiresInMins: 1` supaya access token cepat kadaluarsa
(alur refresh mudah dicek).

Cek runtime refresh: login → Home → tunggu **>1 menit** → pull-to-refresh.
Profil tetap muncul tanpa login ulang.

## Single-flight token refresh

Implementasi: `lib/data/network/auth_interceptor.dart`.

1. Setiap request **kecuali** `/auth/login` dan `/auth/refresh` mendapat header
   `Authorization: Bearer <accessToken>` dari `flutter_secure_storage`.
2. Kalau request protected balik **401**, interceptor memanggil
   `POST /auth/refresh` (`refreshToken` + `expiresInMins: 1`), menyimpan
   access/refresh baru, lalu **retry** request asli.
3. **Single-flight:** beberapa 401 bersamaan berbagi satu `Future? _refreshInFlight`.
   Caller pertama yang mengisi field itu yang menembak refresh; yang lain `await`
   Future yang sama. Setelah selesai, field di-null-kan.
   Tanpa ini, N request 401 = N kali refresh (race, token saling timpa).
4. Request yang sudah di-retry ditandai `extra['auth_retried']` agar 401 kedua
   tidak loop.
5. Refresh gagal → storage dikosongkan → `sessionExpiredTickProvider` →
   `AuthNotifier` unauthenticated → layar login.

Bukti tes (mock `HttpClientAdapter`, tanpa DummyJSON):

```bash
flutter test test/auth_interceptor_test.dart
```

Tiga `GET /auth/me` barengan dengan token lama (401) → `/auth/refresh` **tepat 1×**
→ ketiga retry sukses dengan token baru.

## Arsitektur

Karena scope-nya terfokus (auth + katalog), yang paling cocok adalah
**MVVM + repository**: dua layer sesuai requirement, tanpa usecase yang cuma membungkus satu pemanggilan API.

**Data** dan **presentation** sudah dipisah.

```
lib/
  data/           Dio, interceptor, repository, Freezed models, TokenStore
  presentation/   Riverpod Notifier (ViewModel) + screen (View)
  core/           router, theme, format Rupiah, error
```

Alur singkat: layar hanya menampilkan state. Notifier yang memuat data lewat
repository. Repository yang berbicara ke API dan storage.

- Layar tidak memanggil HTTP dan tidak mengurai JSON.
- Notifier mengatur loading, data kosong, error, dan tombol Coba Lagi.
- Session: ada token → Home; tidak ada / logout → Login (`go_router`).

**Kenapa Freezed + json_serializable:** model immutable, `copyWith`/`==` rapi,
parsing DummyJSON (camelCase) tanpa `jsonDecode` di `build()`. Field katalog
sengaja sedikit (`id`, `title`, `price`, …) supaya tidak map seluruh payload.

**Kenapa Riverpod 2.x:** DI + state di satu tempat; interceptor tetap di data layer dan bisa di-unit-test tanpa widget.

**Token:** hanya `flutter_secure_storage`, bukan SharedPreferences.

Harga: `CurrencyFormat.rupiah` (`intl`, locale `id_ID`) + `FontFeature.tabularFigures()`.

## Waktu pengerjaan

Sekitar **2–3 jam efektif** (skeleton → auth/storage → interceptor + tes →
Home/search/detail → dark theme + beda offline/server → README).

Estimasi soal 6–10 jam; lebih cepat karena pola Dio/JWT refresh sudah familiar.

## Kalau ada waktu lebih

- CI GitHub Actions (`flutter analyze` + `flutter test`)
- Persist tema (sekarang reset ke sistem setelah kill app)
- Widget test untuk login error dan empty catalog
- Transisi halaman (`CustomTransitionPage`)
- `connectivity_plus` sebagai sinyal offline tambahan (sekarang dari tipe Dio:
  timeout / connectionError / SocketException vs HTTP 5xx)
