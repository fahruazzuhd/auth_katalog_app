# Auth-Katalog App

Take-home Flutter: login DummyJSON, token di secure storage, Dio interceptor
(refresh single-flight), katalog produk, Riverpod.

## Cara run

```bash
cd auth_katalog_app
flutter pub get
flutter run
```

Kredensial tes (DummyJSON):

- username: `emilys`
- password: `emilyspass`

API: https://dummyjson.com/docs/auth

Setelah model Freezed ditambah, generate kode dengan:

```bash
dart run build_runner build --delete-conflicting-outputs
```
