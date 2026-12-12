import Foundation

struct MotivationalMessage: Identifiable, Equatable {
    let id: Int
    let text: String
    let emoji: String
    let category: Category
    /// Short attribution shown under the text (surah and verse, hadith collection, or author).
    let source: String?

    init(id: Int, text: String, emoji: String, category: Category, source: String? = nil) {
        self.id = id
        self.text = text
        self.emoji = emoji
        self.category = category
        self.source = source
    }

    enum Category: String, CaseIterable {
        case original
        case health
        case spirituality
        case productivity
    }

    static let catalog: [MotivationalMessage] = [
        // --- الأصلية ---
        MotivationalMessage(id: 0, text: "العمل يمكن أن ينتظر قليلاً، صحة ظهرك لا تنتظر", emoji: "💪", category: .original),
        MotivationalMessage(id: 1, text: "العمل لا ينتهي، قم وحرّك جسدك قليلاً", emoji: "🚶", category: .original),
        MotivationalMessage(id: 2, text: "اقرأ بعض صفحات القرآن فهو أهم من العمل والدنيا وما فيها", emoji: "📖", category: .original),
        MotivationalMessage(id: 3, text: "اذكر ربك، ولا تكن من الغافلين", emoji: "🤲", category: .original),
        MotivationalMessage(id: 4, text: "التخطيط والتفكير والعمل بذكاء أهم من العمل بجد طوال اليوم بدون نتيجة", emoji: "🧠", category: .original),

        // --- صحة وحركة ---
        MotivationalMessage(id: 5, text: "قم واشرب ماءً، جسدك أمانة فحافظ عليها", emoji: "💧", category: .health),
        MotivationalMessage(id: 6, text: "ظهرك يحملك طوال اليوم، أعطه دقائق راحة يستحقها", emoji: "🪑", category: .health),
        MotivationalMessage(id: 7, text: "مدّ جسمك قليلاً، العضلات المتيبسة عدوّ الإنتاجية", emoji: "🔄", category: .health),
        MotivationalMessage(id: 8, text: "انظر بعيداً عن الشاشة، عيناك تستحقان استراحة", emoji: "👀", category: .health),
        MotivationalMessage(id: 9, text: "تنفّس بعمق وأرخِ كتفيك، التوتر يتراكم بدون أن تشعر", emoji: "🧘", category: .health),
        MotivationalMessage(id: 10, text: "قم وامشِ ولو خطوات قليلة، الجلوس الطويل يضرّ أكثر مما تظن", emoji: "🚶", category: .health),
        MotivationalMessage(id: 11, text: "استقم في جلستك وأرح رقبتك، حافظ على جسدك", emoji: "🙆", category: .health),
        MotivationalMessage(id: 12, text: "غيّر وضعية جلوسك، جسدك يضره الثبات لساعات طويلة", emoji: "🔄", category: .health),
        MotivationalMessage(id: 13, text: "حرّك معصميك وأصابعك، يداك تعملان بلا توقف وتحتاجان راحة", emoji: "✋", category: .health),

        // --- روحانية وذكر ---
        MotivationalMessage(id: 14, text: "سبحان الله وبحمده، سبحان الله العظيم", emoji: "📿", category: .spirituality),
        MotivationalMessage(id: 15, text: "صلِّ على النبي ﷺ", emoji: "✨", category: .spirituality),
        MotivationalMessage(id: 16, text: "هل أديت الصلاة على وقتها؟ لا تؤخرها من أجل عمل فانٍ", emoji: "🕌", category: .spirituality),
        MotivationalMessage(id: 17, text: "استغفر الله، فالاستغفار يفتح أبواباً لا تخطر على بالك", emoji: "🤍", category: .spirituality),
        MotivationalMessage(id: 18, text: "ادعُ الله في هذه اللحظة، فهو المجيب الكريم سبحانه", emoji: "🌙", category: .spirituality),
        MotivationalMessage(id: 19, text: "قل لا حول ولا قوة إلا بالله، فهي كنز من كنوز الجنة", emoji: "💎", category: .spirituality, source: "متفق عليه"),
        MotivationalMessage(id: 20, text: "توكّل على الله وأحسن الظن به، فهو خير معين", emoji: "🕊️", category: .spirituality),
        MotivationalMessage(id: 21, text: "﴿واذكر ربك في نفسك تضرعا وخيفة ودون الجهر من القول بالغدو والآصال ولا تكن من الغافلين﴾", emoji: "🤲", category: .spirituality, source: "الأعراف: 205"),
        MotivationalMessage(id: 22, text: "﴿واذكر اسم ربك بكرة وأصيلا﴾", emoji: "🌅", category: .spirituality, source: "الإنسان: 25"),
        MotivationalMessage(id: 23, text: "﴿وسبح بحمد ربك قبل طلوع الشمس وقبل غروبها﴾", emoji: "🌄", category: .spirituality, source: "طه: 130"),
        MotivationalMessage(id: 24, text: "﴿فسبح بحمد ربك واستغفره إنه كان توابا﴾", emoji: "🤲", category: .spirituality, source: "النصر: 3"),
        MotivationalMessage(id: 25, text: "سبحان الله عدد خلقه، ورضا نفسه، وزنة عرشه، ومداد كلماته", emoji: "📿", category: .spirituality),
        MotivationalMessage(id: 26, text: "﴿لا إله إلا أنت سبحانك إني كنت من الظالمين﴾", emoji: "🤍", category: .spirituality, source: "الأنبياء: 87"),
        MotivationalMessage(id: 27, text: "سبحان الله وبحمده", emoji: "📿", category: .spirituality),
        MotivationalMessage(id: 28, text: "سبحان الله والحمد لله ولا إله إلا الله والله أكبر", emoji: "📿", category: .spirituality),
        MotivationalMessage(id: 29, text: "ردّد أذكار الصباح أو المساء إن فاتتك، خير من ألف مهمة عمل", emoji: "🌅", category: .spirituality),
        MotivationalMessage(id: 37, text: "تذكّر نعم الله عليك واشكره", emoji: "🌸", category: .spirituality),

        // --- إنتاجية وتفكير ---
        MotivationalMessage(id: 30, text: "الاستراحة ليست كسلاً، بل وقود للإنتاجية القادمة", emoji: "⚡", category: .productivity),
        MotivationalMessage(id: 31, text: "فكّر: هل ما تعمل عليه الآن هو فعلاً الأهم؟", emoji: "🎯", category: .productivity),
        MotivationalMessage(id: 32, text: "أحياناً أفضل حل يأتي بعد ابتعادك عن المشكلة قليلاً", emoji: "💡", category: .productivity),
        MotivationalMessage(id: 33, text: "راجع أولوياتك، لا تغرق في التفاصيل وتنسَ الصورة الكبيرة", emoji: "🗺️", category: .productivity),
        MotivationalMessage(id: 34, text: "العمل المتواصل بلا راحة تقلّ جودته مع الوقت، خذ راحة", emoji: "📉", category: .productivity),
        MotivationalMessage(id: 35, text: "دقائق الراحة توفّر عليك ساعات من العمل المشتّت", emoji: "🔋", category: .productivity),
        MotivationalMessage(id: 36, text: "رتّب مكتبك وصفِّ ذهنك، البيئة النظيفة تصنع تفكيراً صافياً", emoji: "🧹", category: .productivity),

        // --- تحفيز عام (مدمجة مع الأصلية) ---
        MotivationalMessage(id: 38, text: "لا تنسَ أن تبتسم، فالابتسامة صدقة", emoji: "😊", category: .original),
        MotivationalMessage(id: 39, text: "اتصل بأهلك أو أرسل لهم رسالة", emoji: "📱", category: .original),
        MotivationalMessage(id: 40, text: "كافئ نفسك على ما أنجزت، ولا تسعَ وراء الكمال دائماً", emoji: "🏆", category: .original),

        // --- آيات قرآنية ---
        MotivationalMessage(id: 41, text: "﴿ألا بذكر الله تطمئن القلوب﴾", emoji: "🤍", category: .spirituality, source: "الرعد: 28"),
        MotivationalMessage(id: 42, text: "﴿فاذكروني أذكركم واشكروا لي ولا تكفرون﴾", emoji: "📿", category: .spirituality, source: "البقرة: 152"),
        MotivationalMessage(id: 43, text: "﴿فإذا فرغت فانصب ۝ وإلى ربك فارغب﴾", emoji: "🎯", category: .productivity, source: "الشرح: 7–8"),
        MotivationalMessage(id: 44, text: "﴿فإن مع العسر يسرا ۝ إن مع العسر يسرا﴾", emoji: "🌱", category: .original, source: "الشرح: 5–6"),
        MotivationalMessage(id: 45, text: "﴿والعصر ۝ إن الإنسان لفي خسر﴾", emoji: "⏳", category: .productivity, source: "العصر: 1–2"),
        MotivationalMessage(id: 46, text: "﴿وهو الذي جعل الليل والنهار خلفة لمن أراد أن يذكر أو أراد شكورا﴾", emoji: "🌗", category: .spirituality, source: "الفرقان: 62"),
        MotivationalMessage(id: 47, text: "﴿لا يكلف الله نفسا إلا وسعها﴾", emoji: "🫶", category: .health, source: "البقرة: 286"),
        MotivationalMessage(id: 48, text: "﴿يريد الله بكم اليسر ولا يريد بكم العسر﴾", emoji: "🌿", category: .health, source: "البقرة: 185"),
        MotivationalMessage(id: 49, text: "﴿وكلوا واشربوا ولا تسرفوا﴾", emoji: "🍎", category: .health, source: "الأعراف: 31"),
        MotivationalMessage(id: 50, text: "﴿وابتغ فيما آتاك الله الدار الآخرة ولا تنس نصيبك من الدنيا﴾", emoji: "⚖️", category: .original, source: "القصص: 77"),
        MotivationalMessage(id: 51, text: "﴿ومن يتوكل على الله فهو حسبه﴾", emoji: "🕊️", category: .spirituality, source: "الطلاق: 3"),
        MotivationalMessage(id: 52, text: "﴿ومن يتق الله يجعل له مخرجا﴾", emoji: "🚪", category: .spirituality, source: "الطلاق: 2"),
        MotivationalMessage(id: 53, text: "﴿وما توفيقي إلا بالله عليه توكلت وإليه أنيب﴾", emoji: "🤲", category: .productivity, source: "هود: 88"),
        MotivationalMessage(id: 54, text: "﴿رب اشرح لي صدري ۝ ويسر لي أمري﴾", emoji: "🤲", category: .productivity, source: "طه: 25–26"),
        MotivationalMessage(id: 55, text: "﴿وقل رب زدني علما﴾", emoji: "📚", category: .productivity, source: "طه: 114"),
        MotivationalMessage(id: 56, text: "﴿يا أيها الذين آمنوا اذكروا الله ذكرا كثيرا ۝ وسبحوه بكرة وأصيلا﴾", emoji: "📿", category: .spirituality, source: "الأحزاب: 41–42"),
        MotivationalMessage(id: 57, text: "﴿لئن شكرتم لأزيدنكم﴾", emoji: "🌾", category: .original, source: "إبراهيم: 7"),
        MotivationalMessage(id: 58, text: "﴿وإن تعدوا نعمة الله لا تحصوها﴾", emoji: "🌸", category: .health, source: "النحل: 18"),
        MotivationalMessage(id: 59, text: "﴿واستعينوا بالصبر والصلاة﴾", emoji: "🕌", category: .spirituality, source: "البقرة: 45"),
        MotivationalMessage(id: 60, text: "﴿إن الصلاة كانت على المؤمنين كتابا موقوتا﴾", emoji: "🕌", category: .spirituality, source: "النساء: 103"),
        MotivationalMessage(id: 61, text: "﴿إن الله لا يضيع أجر المحسنين﴾", emoji: "✨", category: .productivity, source: "التوبة: 120"),
        MotivationalMessage(id: 62, text: "﴿وقولوا للناس حسنا﴾", emoji: "💬", category: .original, source: "البقرة: 83"),

        // --- أحاديث نبوية ---
        MotivationalMessage(id: 63, text: "قال ﷺ: «يا حنظلة، ساعة وساعة»", emoji: "⏰", category: .original, source: "رواه مسلم"),
        MotivationalMessage(id: 64, text: "قال ﷺ: «نعمتان مغبون فيهما كثير من الناس: الصحة والفراغ»", emoji: "⚖️", category: .health, source: "رواه البخاري"),
        MotivationalMessage(id: 65, text: "قال ﷺ: «إن الدين يسر... فسددوا وقاربوا وأبشروا، واستعينوا بالغدوة والروحة وشيء من الدلجة»", emoji: "🧭", category: .productivity, source: "رواه البخاري"),
        MotivationalMessage(id: 66, text: "قال ﷺ: «أحب الأعمال إلى الله أدومها وإن قل»", emoji: "🔁", category: .productivity, source: "متفق عليه"),
        MotivationalMessage(id: 67, text: "قال ﷺ: «إن الله يحب إذا عمل أحدكم عملا أن يتقنه»", emoji: "🛠️", category: .productivity, source: "رواه البيهقي"),
        MotivationalMessage(id: 68, text: "قال ﷺ: «احرص على ما ينفعك، واستعن بالله ولا تعجز»", emoji: "🎯", category: .productivity, source: "رواه مسلم"),
        MotivationalMessage(id: 69, text: "قال ﷺ: «المؤمن القوي خير وأحب إلى الله من المؤمن الضعيف، وفي كل خير»", emoji: "💪", category: .health, source: "رواه مسلم"),
        MotivationalMessage(id: 70, text: "قال ﷺ: «اغتنم خمسا قبل خمس: شبابك قبل هرمك، وصحتك قبل سقمك، وغناك قبل فقرك، وفراغك قبل شغلك، وحياتك قبل موتك»", emoji: "⏳", category: .health, source: "رواه الحاكم"),
        MotivationalMessage(id: 71, text: "قال ﷺ: «ما ملأ آدمي وعاء شرا من بطن»", emoji: "🍽️", category: .health, source: "رواه الترمذي"),
        MotivationalMessage(id: 72, text: "قال ﷺ: «كلمتان خفيفتان على اللسان، ثقيلتان في الميزان، حبيبتان إلى الرحمن: سبحان الله وبحمده، سبحان الله العظيم»", emoji: "📿", category: .spirituality, source: "متفق عليه"),
        MotivationalMessage(id: 73, text: "قال ﷺ: «لأن أقول سبحان الله، والحمد لله، ولا إله إلا الله، والله أكبر، أحب إلي مما طلعت عليه الشمس»", emoji: "🌅", category: .spirituality, source: "رواه مسلم"),
        MotivationalMessage(id: 74, text: "قال ﷺ: «من صلى علي صلاة صلى الله عليه بها عشرا»", emoji: "✨", category: .spirituality, source: "رواه مسلم"),
        MotivationalMessage(id: 75, text: "قال ﷺ: «لا يزال لسانك رطبا من ذكر الله»", emoji: "📿", category: .spirituality, source: "رواه الترمذي"),
        MotivationalMessage(id: 76, text: "قال ﷺ: «مثل الذي يذكر ربه والذي لا يذكر ربه مثل الحي والميت»", emoji: "🌱", category: .spirituality, source: "رواه البخاري"),
        MotivationalMessage(id: 77, text: "قال ﷺ: «سبق المفردون»، قيل: وما المفردون؟ قال: «الذاكرون الله كثيرا والذاكرات»", emoji: "🏁", category: .spirituality, source: "رواه مسلم"),
        MotivationalMessage(id: 78, text: "قال ﷺ: «والله إني لأستغفر الله وأتوب إليه في اليوم أكثر من سبعين مرة»", emoji: "🤍", category: .spirituality, source: "رواه البخاري"),
        MotivationalMessage(id: 79, text: "قال ﷺ: «الدعاء هو العبادة»", emoji: "🌙", category: .spirituality, source: "رواه أبو داود والترمذي"),
        MotivationalMessage(id: 80, text: "«اللهم أعني على ذكرك وشكرك وحسن عبادتك»", emoji: "🤲", category: .spirituality, source: "رواه أبو داود والنسائي"),
        MotivationalMessage(id: 81, text: "«اللهم إني أعوذ بك من الهم والحزن، والعجز والكسل»", emoji: "🤲", category: .productivity, source: "رواه البخاري"),
        MotivationalMessage(id: 82, text: "قال ﷺ: «يسروا ولا تعسروا، وبشروا ولا تنفروا»", emoji: "😊", category: .original, source: "متفق عليه"),
        MotivationalMessage(id: 83, text: "قال ﷺ: «الكلمة الطيبة صدقة»", emoji: "💬", category: .original, source: "متفق عليه"),

        // --- أقوال السلف والعلماء ---
        MotivationalMessage(id: 84, text: "«نفسك إن لم تشغلها بالحق شغلتك بالباطل»", emoji: "🧭", category: .spirituality, source: "الإمام الشافعي"),
        MotivationalMessage(id: 85, text: "«يا ابن آدم، إنما أنت أيام، كلما ذهب يوم ذهب بعضك»", emoji: "⏳", category: .productivity, source: "الحسن البصري"),
        MotivationalMessage(id: 86, text: "«إضاعة الوقت أشد من الموت؛ لأن إضاعة الوقت تقطعك عن الله والدار الآخرة، والموت يقطعك عن الدنيا وأهلها»", emoji: "⏳", category: .spirituality, source: "ابن القيم"),
        MotivationalMessage(id: 87, text: "«ينبغي للإنسان أن يعرف شرف زمانه وقدر وقته، فلا يضيع منه لحظة في غير قربة»", emoji: "⌛", category: .productivity, source: "ابن الجوزي"),
        MotivationalMessage(id: 88, text: "«ما عالجت شيئا أشد علي من نيتي»", emoji: "🤍", category: .spirituality, source: "سفيان الثوري"),
    ]
}
