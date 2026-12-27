# Шалгалтын тэмдэглэл

## Энэ орчинд бодитоор шалгасан

- Төслийн харьцангуй Dart import/export замууд бүгд байгаа файл руу заасан.
- app_database.dart болон cloud_cargo_cache.dart-ийн CREATE TABLE SQL-г
  Python SQLite-ийн in-memory database дээр ажиллуулж таван хүснэгт үүсгэсэн.
- Утас давхцах, tracking код том/жижиг үсгээр давхцахыг SQLite хориглосон.
- DAO-ийн эзэмшигчийн болон бүртгүүлсэн төлөвийн засах/устгах нөхцөлийг
  SQL дээр туршсан.
- Жингийн хязгаар, үнийн доод хязгаар, 2.5 кг / 6500 ₮ жишээ шалгасан.
- Төлөв ба түүх нэг transaction-д байхад duplicate history алдаа гарвал
  төлөвийн өөрчлөлт rollback болсон. Таван төлөвийн түүх хадгалагдсан.
- Firebase cache-ийн cargo устахад холбоотой cache history устсан бөгөөд
  Local cargo хүснэгт өөрчлөгдөөгүй.

## Одоогоор баталгаажаагүй

Энэ орчинд Flutter SDK, Dart SDK болон Android emulator байхгүй тул шинэчилсэн
аппын flutter analyze, flutter test, бодит UI, APK build болон Firestore
Rules deployment-ийг ажиллуулаагүй. SQLite шалгалт нь схем ба SQL нөхцөлийн
шалгалт болохоос бүрэн Dart integration тест биш.

Оюутны компьютер дээр:
1. flutter analyze — ямар ч error/warning-гүй.
2. flutter test — 29 тест ажиллана (27 unit, 2 widget).
3. Local: бүртгэл, нэвтрэх, ачаа нэмэх, засах, устгах, админ жинлэх,
   төлөв шилжүүлэх, олгох, session сэргээх.
4. Firebase: Rules publish, cloud админ seed, бүртгүүлэх, ачаа нэмэх,
   өөр бүртгэлд ачаа харагдахгүйг шалгах, давхар tracking, жин ба үнэ,
   бүтэн төлөвийн урсгал болон хоёр горимд ялгаатай жагсаалт.
5. Release APK үүсгэж emulator дээр шинэ APK суулгах.
6. Бодит дэлгэцийн зураг ба 10–15 минутын бичлэг авах.
