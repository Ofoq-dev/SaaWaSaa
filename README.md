<p align="center">
  <img src="screenshots/icon.png" width="128" alt="SaaWaSaa Icon">
</p>

<h1 align="center">ساعة وساعة (SaaWaSaa)</h1>

<div dir="rtl">

تطبيق macOS من [Ofoq.dev](https://ofoq.dev) يعمل من شريط القوائم لتذكيرك بأخذ استراحات منتظمة للحفاظ على صحتك الجسدية.

بدلاً من الإشعارات الصغيرة التي يسهل تجاهلها، يعرض التطبيق **شاشة كاملة** بعبارات تحفيزية عربية وتذكير بالله والأذكار مع عدّاد تنازلي.

جاءت فكرة التطبيق بسبب العمل من المنزل لساعات طويلة دون حركة، وقد جربنا التطبيقات التي تقوم بعمل منبه لكننا كنا نؤجلها كل مرة بسبب أهمية ما نعمل عليه، ولذلك قمنا ببناء هذا التطبيق عبر [Claude Code](https://claude.ai/code) مع خيار في الإعدادات يمنع تأجيل أو إيقاف الاستراحة بحيث تصبح إجبارية وهذا ما نستخدمه حالياً، حيث نضع فترة العمل المناسبة وفترة الاستراحة الإجبارية المناسبة.

</div>

<p align="center">
  <img src="screenshots/overlay.jpeg" width="700" alt="شاشة الاستراحة">
</p>

<p align="center">
  <img src="screenshots/menubar.jpeg" width="280" alt="شريط القوائم">
  &nbsp;&nbsp;&nbsp;
  <img src="screenshots/settings.jpeg" width="280" alt="الإعدادات">
</p>

<div dir="rtl">

## المميزات

- شاشة استراحة كاملة بخلفية متدرجة متحركة
- 41 عبارة تحفيزية عربية (صحية، روحانية، إنتاجية)
- عدّاد تنازلي مع حلقة تقدم
- تخصيص فترة العمل (15-120 دقيقة) ومدة الاستراحة (1-30 دقيقة)
- إمكانية التخطي والتأجيل
- دعم الشاشات المتعددة
- مقاوم للسكون — يعمل بشكل صحيح بعد استيقاظ الجهاز
- وضع ليلي / نهاري
- تشغيل عند بدء الجهاز
- بدون أيقونة في الـ Dock — يعمل من شريط القوائم فقط

## التحميل والتثبيت

1. حمّل ملف `SaaWaSaa.zip` من [صفحة الإصدارات](https://github.com/Ofoq-dev/SaaWaSaa/releases/latest)
2. فك الضغط عن الملف
3. انقل `SaaWaSaa.app` إلى مجلد التطبيقات (Applications)
4. عند الفتح لأول مرة: انقر بالزر الأيمن على التطبيق ← Open ← Open

> **ملاحظة:** التطبيق غير موقّع بشهادة Apple حالياً، لذلك سيطلب macOS تأكيدك عند أول تشغيل.

## المتطلبات

- macOS 13.0 أو أحدث

## البناء من المصدر (للمطورين)

- Swift 6.2+ (Command Line Tools)
- **لا يحتاج Xcode**

</div>

```bash
make build        # بناء المشروع
make run          # بناء + تشغيل مباشر
make bundle       # بناء + إنشاء SaaWaSaa.app
make run-bundle   # بناء + إنشاء + فتح التطبيق
make clean        # تنظيف ملفات البناء
```

<div dir="rtl">

## البنية العامة

**النمط**: MVVM + طبقة خدمات، يتم ربطها في `AppDelegate`.

```
Sources/SaaWaSaa/
├── App/            # نقطة الدخول، AppDelegate، AppState
├── Models/         # BreakConfiguration، MotivationalMessage
├── ViewModels/     # BreakTimer، Overlay، Settings
├── Views/          # MenuBar، Settings، Overlay + Components
├── Services/       # Timer، Overlay، MenuBar، Settings، Message
└── Utilities/      # Constants، Extensions
```

## المساهمة

المساهمات مرحّب بها. افتح Issue لمناقشة التغييرات الكبيرة قبل إرسال Pull Request.

## الرخصة

هذا المشروع مرخّص تحت [GPL v3](LICENSE).

---

<p align="center">
  <a href="https://ofoq.dev">أفق</a> — تقنية تخدم الإنسان المسلم
</p>

</div>
