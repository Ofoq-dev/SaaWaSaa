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

## ⬇️ التحميل

اختر نظام جهازك واضغط على الرابط، وسيبدأ تحميل أحدث نسخة مباشرة:

| جهازك | اضغط للتحميل |
|---|---|
| 🍎 **ماك** (macOS 13 أو أحدث) | [**SaaWaSaa.dmg**](https://github.com/Ofoq-dev/SaaWaSaa/releases/latest/download/SaaWaSaa.dmg) |
| 🪟 **ويندوز** 10 أو 11 | [**SaaWaSaa-Windows-Setup.exe**](https://github.com/Ofoq-dev/SaaWaSaa/releases/latest/download/SaaWaSaa-Windows-Setup.exe) |
| 🐧 **لينكس** Ubuntu أو Debian أو Mint | [**SaaWaSaa-Linux.deb**](https://github.com/Ofoq-dev/SaaWaSaa/releases/latest/download/SaaWaSaa-Linux.deb) |
| 🐧 **لينكس** Fedora | [**SaaWaSaa-Linux.rpm**](https://github.com/Ofoq-dev/SaaWaSaa/releases/latest/download/SaaWaSaa-Linux.rpm) |
| 🐧 **لينكس** أي توزيعة أخرى | [**SaaWaSaa-Linux.AppImage**](https://github.com/Ofoq-dev/SaaWaSaa/releases/latest/download/SaaWaSaa-Linux.AppImage) |

التطبيق مجاني ومفتوح المصدر. كل الإصدارات وما تغيّر فيها موجودة في [صفحة الإصدارات](https://github.com/Ofoq-dev/SaaWaSaa/releases).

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

## 🛠️ التثبيت خطوة بخطوة

### 🍎 ماك

1. افتح الملف `SaaWaSaa.dmg` الذي حمّلته، واسحب أيقونة التطبيق إلى مجلد **Applications**.
2. افتح التطبيق من مجلد التطبيقات. ستظهر رسالة بأن macOS لم يفتحه، لأن التطبيق غير موقّع من Apple حالياً. اضغط **Done**.
3. افتح **إعدادات النظام ← الخصوصية والأمان (Privacy & Security)**، وانزل للأسفل حتى رسالة SaaWaSaa، واضغط **Open Anyway**، ثم أكّد بكلمة سر جهازك.
4. هذه الخطوات مرة واحدة فقط، وبعدها يفتح التطبيق بشكل عادي.

<details>
<summary>طريقة بديلة للمستخدمين المتقدمين (الطرفية)</summary>

</div>

```bash
xattr -dr com.apple.quarantine /Applications/SaaWaSaa.app
```

<div dir="rtl">

</details>

### 🪟 ويندوز

1. افتح الملف `SaaWaSaa-Windows-Setup.exe` الذي حمّلته.
2. إن ظهرت نافذة زرقاء بعنوان **"Windows protected your PC"**، فاضغط **More info** ثم **Run anyway**. يحدث هذا لأن التطبيق جديد وغير موقّع، وليس لأن فيه مشكلة.
3. أكمل التثبيت، وستجد أيقونة الكوب ☕ بجانب الساعة أسفل الشاشة. إن لم تجدها، فاضغط السهم **^** بجانب الساعة.

### 🐧 لينكس

- **Ubuntu و Debian و Mint:** اضغط مرتين على ملف `SaaWaSaa-Linux.deb` ليفتح في متجر التطبيقات، ثم اضغط **تثبيت**. يمكنك أيضاً تثبيته من الطرفية بالأمر `sudo apt install ./SaaWaSaa-Linux.deb`.
- **Fedora:** اضغط مرتين على ملف `SaaWaSaa-Linux.rpm`.
- **أي توزيعة أخرى:** اضغط على ملف `SaaWaSaa-Linux.AppImage` بالزر الأيمن، واختر **خصائص ← السماح بتشغيله كبرنامج**، ثم افتحه.

> إن لم تظهر أيقونة التطبيق في الشريط العلوي على واجهة GNOME، فثبّت إضافة **AppIndicator**. هي مثبّتة مسبقاً في Ubuntu.

## ☕ طريقة الاستخدام

- يعمل التطبيق بهدوء في الخلفية، وتجد أيقونة الكوب في **شريط القوائم أعلى الشاشة** على ماك، أو **بجانب الساعة** على ويندوز ولينكس.
- اضغط الأيقونة لترى الوقت المتبقي حتى الاستراحة القادمة، ومنها تستطيع:
  - **استراحة الآن:** لتبدأ الاستراحة فوراً.
  - **إيقاف مؤقت:** لإيقاف العدّاد أثناء اجتماع مثلاً، ثم **استئناف**.
  - **بدء من جديد:** لإعادة العدّاد من البداية.
  - **الإعدادات** و**إنهاء**.
- عند حلول وقت الاستراحة تظهر شاشة كاملة بعبارة تحفيزية وعدّاد تنازلي، ثم تختفي وحدها عند انتهاء الاستراحة.
- من **الإعدادات** تختار:
  - **مدة التركيز:** كم دقيقة تعمل قبل كل استراحة.
  - **مدة الاستراحة:** كم دقيقة تستريح.
  - **السماح بالتخطي والتأجيل:** أطفئهما لتصبح الاستراحة إجبارية، وهذا ما ننصح به.
  - **الصوت، والعرض على كل الشاشات، والتشغيل عند بدء الجهاز.**
- **في حالة الطوارئ**، اضغط الزر الصغير ⚠ في زاوية شاشة الاستراحة لإغلاقها.
- عند صدور نسخة جديدة يظهر في قائمة التطبيق على ماك **"تحديث متوفر"**.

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
