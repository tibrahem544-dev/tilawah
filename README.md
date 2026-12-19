# تلاوة — Tilawah

النسخة الأولى من تطبيق القرآن الكريم لطارق: قائمة السور، شاشة السورة بنص القرآن،
تلاوة آية آية، اختيار نطاق آيات وتكراره، وحفظ آخر موضع.

## مصادر المحتوى والتراخيص

**نص القرآن** — مشروع تنزيل (Tanzil)، النص العثماني مع علامات الوقف، الإصدار 1.1
(فبراير 2021): https://tanzil.net/download/
نسخة المصدر كما نُزّلت محفوظة في `assets/source/quran-uthmani.txt` و`assets/source/quran-data.xml`،
والتطبيق يستخدم `assets/quran.json` المولّد منها دون أي تغيير في حروف النص.

شروط تنزيل: «يُسمح بنسخ وتوزيع نسخ حرفية من نص القرآن الموجود هنا، ولا يجوز تغيير النص.
يمكن استخدام النص في أي موقع أو تطبيق بشرط ذكر مصدره (مشروع تنزيل) ورابط إلى tanzil.net».

التغيير الوحيد على مستوى العرض: البسملة مكتوبة في المصدر كبادئة للآية الأولى في كل سورة
(ما عدا الفاتحة والتوبة)، فالتطبيق يعرضها مرة واحدة في رأس السورة ويحذف البادئة المطابقة
من الآية الأولى. النص نفسه غير معدّل.

**التلاوة** — أرشيف EveryAyah، ملفات MP3 لكل آية على النمط `SSSAAA.mp3`:
https://everyayah.com/data/Husary_128kbps/ · https://everyayah.com/data/Husary_Muallim_128kbps/ ·
https://everyayah.com/data/Minshawy_Murattal_128kbps/
قائمة القرّاء الرسمية للأرشيف محفوظة في `assets/source/everyayah-recitations.js`.

**الخط** — Amiri Quran، رخصة SIL Open Font License 1.1 (`assets/fonts/AmiriQuran-OFL.txt`).

## البناء

```bash
flutter pub get
flutter test
flutter build apk --release
```

أو من GitHub Actions: كل دفعة على `main` تبني APK وتنشره كإصدار (`Releases`).

## ما ليس في هذه النسخة

أحكام التجويد، المعلم الأونلاين، البحث، والتفسير.
