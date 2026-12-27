# CargoFlow

Гадаадаас ирж буй ачааг бүртгэх, хянах Flutter/Dart мобайл апп.

- **Оюутны код:** 23B1NUM1791
- **Тариф:** 2600 ₮/кг
- **Хамгийн бага үнэ:** 3000 ₮

## Нэвтрэх хоёр горим

| | Local (SQLite) | Firebase |
|---|---|---|
| Нэвтрэлт | SQLite, PBKDF2 hash | Firebase Authentication |
| Ачааны мэдээлэл | Төхөөрөмжийн SQLite | Firestore + SQLite cache |
| Интернэтгүй ашиглах | Тийм (Android, Local) | Үгүй |
| Өөр төхөөрөмжөөс харах | Үгүй | Тийм |
| Админ | SQLite анх үүсэхэд seed | Firebase Console-д бэлдэх |

Анх нээхэд Local горим сонгогдоно. Сонгосон горимоо хадгална.
Горим солихдоо эхлээд бүртгэлээс гарах шаардлагатай. Session болон ачааны
өгөгдлийг горимоор тусгаарласан. Өмнөх SQLite ачаанууд Local горимд үргэлжлэн
харагдана; Firebase рүү автоматаар шилжихгүй.

## Туршилтын админ

| Талбар | Утга |
|---|---|
| Утас | 99000000 |
| Нууц үг | CargoAdmin26 |
| Роль | admin |

Local горимд админ SQLite дээр бэлэн үүснэ. Firebase горимд доорх тохиргоог
хийх шаардлагатай. Энэ нь сургалтын демо бүртгэл бөгөөд production нууц үг биш.

## Ажиллуулах (Android)

Татсан шинэчилсэн ZIP нь эх кодын багц юм. Одоо байгаа Flutter төслийн
үндсэн хавтас руу задална. `.git`, Android платформын төсөл болон
өмнөх Git commit-уудаа устгахгүй.

PowerShell дээр төслийн root-оос:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\setup_android.ps1
flutter pub get
flutter analyze
flutter test
flutter emulators --launch Flutter_Pixel_API_36
flutter devices
flutter run -d emulator-5554
```

Emulator ID өөр байвал `flutter devices`-ийн үр дүнг ашиглана.
Android тохиргооны script нь INTERNET permission болон
`kotlin.incremental=false`-г шалгаж нэмнэ. Firebase config,
Android app ID, signing тохиргоог өөрчлөхгүй.

## Firebase тохиргоо

Одоогийн Firebase төслийн тохиргоо `lib/firebase_options.dart`-д хадгалагдсан.
Өөрийн төсөлтэй дахин холбоход:

```powershell
flutterfire configure --project=cargo-mobile-uliral --platforms=android
```

Firebase Console:

1. Authentication → Sign-in method → Email/Password идэвхжүүлнэ.
2. Firestore Database үүсгэн, `firestore.rules`-ийн бүх кодыг Rules хэсэгт
   хуулж Publish дарна. Эсвэл Firebase CLI ашиглаж:
   ```powershell
   firebase deploy --config firebase.rules.json --only firestore:rules --project cargo-mobile-uliral
   ```
3. Authentication → Users → Add user:
   - Email: `99000000@cargoflow.example`
   - Password: `CargoAdmin26`
4. Firestore → `users` collection дотор Document ID-г админы Authentication
   UID болгож, дараах **string** талбаруудыг үүсгэнэ:
   - `name`: Карго админ
   - `phone`: 99000000
   - `role`: admin

Жич: Аппын Firebase горим утасны дугаарыг дотоод email identifier болгон
ашигладаг; бодит SMS/OTP баталгаажуулалт байхгүй. Аппаас үүссэн Firebase
бүртгэл зөвхөн customer рольтой. Firebase admin role-ийг клиент апп
өөрөө нэмэх, засах боломжгүй.

## Үндсэн боломжууд

**Хэрэглэгч:** Бүртгүүлэх, нэвтрэх, өөрийн ачааг нэмэх, хянах, бүртгүүлсэн
төлөвт засах/устгах, төлөвийн түүх, жин, үнэ, нийт төлөх дүн.

**Админ:** Бүх ачаа, нэр болон утас, хайлт, төлөвийн шүүлтүүр, тоо,
жинлэх, үнэ бодох, дараагийн төлөвт шилжүүлэх, ачаа олгох.

## Бизнес дүрэм

Бүртгүүлсэн → Агуулахад ирсэн → Тээвэрлэж байна → УБ-д ирсэн → Олгосон.

- Зөвхөн дараагийн төлөвт шилжинэ.
- Жин: 0 < жин ≤ 1000 кг, зөвхөн агуулахад ирсэн үед.
- Жингүй ачааг тээвэрлэх төлөвт оруулахгүй.
- Tracking код: 8–20 латин үсэг/тоо, том үсгээр, давхардахгүй.
- Утас: 8 цифр, 6–9-өөр эхэлнэ. Нууц үг: 6+ тэмдэгт.
- Үнэ = max(3000, round(жин × 2600)).
- Нийт төлбөрт олгосон ачааг оруулахгүй.

| Жин | Үнэ |
|---:|---:|
| 0.5 кг | 3,000 ₮ |
| 1.234 кг | 3,208 ₮ |
| 2.5 кг | 6,500 ₮ |
| 5 кг | 13,000 ₮ |

## Архитектур

```text
Screen / Widget
       ↓
Provider / ChangeNotifier
       ↓
Repository → AppMode
      ├─ Local     → CargoDao / AdminCargoDao → SQLite
      └─ Firebase  → CloudCargoRepository → Firestore
                                            ↓
                                      SQLite cache
```

Өгөгдлийн SQL query-г параметрчилж, төлөв болон түүхийг SQLite transaction-д
хадгална. Firebase дээр статус ба түүхийг нэг transaction-аар шинэчилнэ.
Router redirect болон repository эрх шалгалтаар UI-гаас зугтахыг хязгаарлаж,
Firebase Security Rules нь серверийн зөвшөөрлийг хариуцна.

## Хавтасны бүтэц

```text
lib/
├── core/             # Горим, theme, router, validator, тариф, дүрэм
├── data/
│   ├── firebase/     # Firebase Auth, Firestore repository
│   ├── local/        # SQLite, DAO, cache, token storage
│   ├── auth_repository.dart
│   ├── cargo_repository.dart
│   └── admin_cargo_repository.dart
├── models/
├── providers/
├── screens/
├── widgets/
├── app.dart
├── main.dart
└── firebase_options.dart
test/
├── core_test.dart
├── dual_mode_test.dart
├── widget_test.dart
└── auth_ui_test.dart
scripts/
└── setup_android.ps1
firestore.rules
firebase.rules.json
```

## Тест

```powershell
flutter analyze
flutter test
```

- 27 unit test: тариф, validator, статус, router, горим, формат.
- 2 widget test: ачааны карт ба нэвтрэх горимын UI.
- SQLite схемийн нэмэлт шалгалтын үр дүн `VERIFICATION.md`-д бий.

Эдгээр тестийг шинэ хувилбар дээр оюутны Flutter орчинд дахин ажиллуулах
шаардлагатай. Firebase Rules-ийг бодит төсөл эсвэл Emulator Suite-д
publish/test хийх шаардлагатай.

## Дэлгэцийн зураг

Emulator дээр бодитоор авсан 4–6 зураг `screenshots/` хавтас руу оруулна.
Дараах жишээ замуудыг ашиглана. Зураг аваагүй бол хуурамч зураг оруулахгүй.

1. `screenshots/01-login.png` — Local / Firebase сонголт
2. `screenshots/02-customer.png` — Хэрэглэгчийн нүүр
3. `screenshots/03-add-cargo.png` — Ачаа бүртгэх
4. `screenshots/04-admin.png` — Админы самбар
5. `screenshots/05-weight.png` — Ачаа жинлэх
6. `screenshots/06-history.png` — Ачааны түүх

## Release APK

```powershell
flutter build apk --release
explorer build\app\outputs\flutter-apk
```

Файл: `build/app/outputs/flutter-apk/app-release.apk`.
Emulator дээр APK-г чирж оруулан суулгах эсвэл:

```powershell
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" -s emulator-5554 install -r "build\app\outputs\flutter-apk\app-release.apk"
```

## Хөгжүүлэлтийн явц

- Day 1: Төслийн бүтэц, SQLite, нэвтрэлт.
- Day 2: Хэрэглэгчийн ачааны удирдлага.
- Day 3: Админ самбар, жин, үнэ, төлөвийн түүх.
- Day 4: Firebase, Security Rules, тест, хоёр горим, release бэлтгэл.

## Хязгаарлалт ба үлдсэн ажил

- Firebase горимд ինտэрнэт шаардлагатай; offline write sync байхгүй.
- Өмнөх Local ачааг автоматаар cloud руу шилжүүлэхгүй.
- Firebase-д утасны OTP баталгаажуулалт, push notification хийгдээгүй.
- Firebase Rules-ийн automated integration test нэмэх боломжтой.
- Бодит Firebase тохиргоо, шинэ хувилбарын analyze/test, APK build,
  4–6 зураг болон 10–15 минутын бичлэгийг төхөөрөмж дээр баталгаажуулна.

## AI ашигласан тухай

ChatGPT-г архитектур төлөвлөх, Dart код боловсруулах, алдаа засах,
UI, тест, README болон Android build тохиргоог бэлтгэхэд ашигласан.
Оюутан төслийн ажиллагаа болон кодын шийдлээ хамгаалалт дээр тайлбарлана.
