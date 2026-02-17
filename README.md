<div dir="rtl">

# ساعة وساعة (SaaWaSaa)

تطبيق macOS يعمل من شريط القوائم لتذكيرك بأخذ استراحات منتظمة للحفاظ على صحتك الجسدية والنفسية والروحية.

بدلاً من الإشعارات الصغيرة التي يسهل تجاهلها، يعرض التطبيق **شاشة كاملة** بعبارات تحفيزية عربية مع عدّاد تنازلي.

<!-- ![لقطة شاشة](screenshots/preview.png) -->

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

## المتطلبات

- macOS 13.0 أو أحدث
- Swift 6.2+ (Command Line Tools)
- **لا يحتاج Xcode**

## البناء والتشغيل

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
