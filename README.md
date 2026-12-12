<p align="center">
  <img src="screenshots/icon.png" width="128" alt="SaaWaSaa Icon">
</p>

<h1 align="center">ساعة وساعة (SaaWaSaa)</h1>

<div dir="rtl">

تطبيق من [أفق](https://ofoq.dev) لأنظمة **macOS وويندوز ولينكس** يعمل من شريط القوائم (أو منطقة الإشعارات) لتذكيرك بأخذ استراحات منتظمة للحفاظ على صحتك الجسدية.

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
- 89 عبارة عربية: آيات وأحاديث مع مصادرها، وأذكار، وأقوال العلماء، وتذكيرات صحية وإنتاجية
- عدّاد تنازلي مع حلقة تقدم
- تخصيص فترة العمل (15-120 دقيقة) ومدة الاستراحة (1-30 دقيقة)
- إمكانية التخطي والتأجيل
- دعم الشاشات المتعددة
- مقاوم للسكون — يعمل بشكل صحيح بعد استيقاظ الجهاز
- تنبيه في القائمة عند توفر إصدار جديد
- وضع ليلي / نهاري
- تشغيل عند بدء الجهاز
- بدون أيقونة في الـ Dock — يعمل من شريط القوائم فقط

## التحميل والتثبيت

حمّل الملف المناسب لنظامك من [صفحة الإصدارات](https://github.com/Ofoq-dev/SaaWaSaa/releases/latest).

### macOS

1. حمّل [`SaaWaSaa.dmg`](https://github.com/Ofoq-dev/SaaWaSaa/releases/latest/download/SaaWaSaa.dmg) وافتحه
2. اسحب `SaaWaSaa.app` إلى مجلد التطبيقات (Applications)
3. التطبيق غير موقّع بشهادة Apple حالياً، لذلك سيمنع macOS فتحه في المرة الأولى:
   - افتح التطبيق مرة واحدة، ثم اذهب إلى **إعدادات النظام ← الخصوصية والأمان**
   - انزل إلى رسالة SaaWaSaa واضغط **فتح على أي حال (Open Anyway)**

أو من الطرفية (Terminal) بأمر واحد:

</div>

```bash
xattr -dr com.apple.quarantine /Applications/SaaWaSaa.app
```

<div dir="rtl">

### ويندوز

1. حمّل ملف `SaaWaSaa_x.y.z_x64-setup.exe` وشغّله
2. قد يظهر تحذير **"Windows protected your PC"** لأن التطبيق غير موقّع: اضغط **More info ← Run anyway**
3. يظهر التطبيق في منطقة الإشعارات بجانب الساعة

### لينكس

- **Ubuntu / Debian:** حمّل ملف `.deb` وثبّته: `sudo apt install ./SaaWaSaa_*.deb`
- **Fedora:** ملف `.rpm`
- **أي توزيعة:** ملف `.AppImage` (اجعله قابلاً للتنفيذ ثم شغّله)

> على GNOME تحتاج إضافة **AppIndicator** لتظهر أيقونة التطبيق (مثبّتة مسبقاً في Ubuntu).

## المتطلبات

- macOS 13.0 أو أحدث (Apple Silicon و Intel)
- ويندوز 10 أو أحدث
- لينكس مع WebKitGTK 4.1 (Ubuntu 22.04 أو أحدث)

## البناء من المصدر (للمطورين)

- Swift 6.2+ (Command Line Tools)
- **لا يحتاج Xcode**

</div>

```bash
make build        # بناء المشروع
make run          # بناء + تشغيل مباشر
make bundle       # بناء + إنشاء SaaWaSaa.app
make run-bundle   # بناء + إنشاء + فتح التطبيق
make dist         # نسخة Universal + SaaWaSaa.dmg + SaaWaSaa.zip
make clean        # تنظيف ملفات البناء
```

<div dir="rtl">

## نسخة ويندوز ولينكس

موجودة في مجلد [`desktop/`](desktop/README.md) ومبنية بـ Tauri، وتشترك مع نسخة الماك في ملف الرسائل `Shared/messages.json`.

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

المساهمات مرحّب بها.

## الرخصة

هذا المشروع مرخّص تحت [GPL v3](LICENSE).

---

<p align="center">
  <a href="https://ofoq.dev">أفق</a> — تقنية تخدم الإنسان المسلم
</p>

</div>
