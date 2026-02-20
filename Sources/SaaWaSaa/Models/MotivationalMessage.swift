import Foundation

struct MotivationalMessage: Identifiable, Equatable {
    let id: Int
    let text: String
    let emoji: String
    let category: Category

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
        MotivationalMessage(id: 9, text: "تنفّس بعمق وأرخِ كتفيك، التوتر يتراكم بدون أن تشعر", emoji: "💨", category: .health),
        MotivationalMessage(id: 10, text: "قم وامشِ ولو خطوات قليلة، الجلوس الطويل يضرّ أكثر مما تظن", emoji: "🚶", category: .health),
        MotivationalMessage(id: 11, text: "استقم في جلستك وأرح رقبتك، حافظ على جسدك", emoji: "🙆", category: .health),
        MotivationalMessage(id: 12, text: "غيّر وضعية جلوسك، جسدك ليس مصمّماً للثبات ساعات طويلة", emoji: "🔄", category: .health),
        MotivationalMessage(id: 13, text: "حرّك معصميك وأصابعك، يداك تعملان بلا توقف وتحتاجان راحة", emoji: "✋", category: .health),

        // --- روحانية وذكر ---
        MotivationalMessage(id: 14, text: "سبحان الله وبحمده، سبحان الله العظيم", emoji: "📿", category: .spirituality),
        MotivationalMessage(id: 15, text: "صلِّ على النبي ﷺ", emoji: "✨", category: .spirituality),
        MotivationalMessage(id: 16, text: "هل أديت الصلاة على وقتها؟ لا تؤخرها من أجل عمل فانٍ", emoji: "🕌", category: .spirituality),
        MotivationalMessage(id: 17, text: "استغفر الله، فالاستغفار يفتح أبواباً لا تخطر على بالك", emoji: "🤍", category: .spirituality),
        MotivationalMessage(id: 18, text: "ادعُ الله في هذه اللحظة، فالدعاء سلاح المؤمن", emoji: "🌙", category: .spirituality),
        MotivationalMessage(id: 19, text: "قل لا حول ولا قوة إلا بالله، فهي كنز من كنوز الجنة", emoji: "💎", category: .spirituality),
        MotivationalMessage(id: 20, text: "توكّل على الله وأحسن الظن به، فهو خير معين", emoji: "🕊️", category: .spirituality),
        MotivationalMessage(id: 21, text: "واذكر ربك في نفسك تضرعاً وخيفةً ودون الجهر من القول بالغدوّ والآصال ولا تكن من الغافلين", emoji: "🤲", category: .spirituality),
        MotivationalMessage(id: 22, text: "واذكر اسم ربك بكرةً وأصيلاً", emoji: "🌅", category: .spirituality),
        MotivationalMessage(id: 23, text: "وسبّح بحمد ربك قبل طلوع الشمس وقبل غروبها", emoji: "🌄", category: .spirituality),
        MotivationalMessage(id: 24, text: "فسبّح بحمد ربك واستغفره إنه كان تواباً", emoji: "🤲", category: .spirituality),
        MotivationalMessage(id: 25, text: "سبحان الله عدد خلقه، ورضا نفسه، وزنة عرشه، ومداد كلماته", emoji: "📿", category: .spirituality),
        MotivationalMessage(id: 26, text: "لا إله إلا أنت سبحانك إني كنت من الظالمين", emoji: "🤍", category: .spirituality),
        MotivationalMessage(id: 27, text: "سبحان الله وبحمده", emoji: "📿", category: .spirituality),
        MotivationalMessage(id: 28, text: "سبحان الله والحمد لله ولا إله إلا الله والله أكبر", emoji: "📿", category: .spirituality),
        MotivationalMessage(id: 29, text: "ردّد أذكار الصباح أو المساء إن فاتتك، خير من ألف مهمة عمل", emoji: "🌅", category: .spirituality),

        // --- إنتاجية وتفكير ---
        MotivationalMessage(id: 30, text: "الاستراحة ليست كسلاً، بل وقود للإنتاجية القادمة", emoji: "⚡", category: .productivity),
        MotivationalMessage(id: 31, text: "فكّر: هل ما تعمل عليه الآن هو فعلاً الأهم؟", emoji: "🎯", category: .productivity),
        MotivationalMessage(id: 32, text: "أحياناً أفضل حل يأتي بعد ابتعادك عن المشكلة قليلاً", emoji: "💡", category: .productivity),
        MotivationalMessage(id: 33, text: "راجع أولوياتك، لا تغرق في التفاصيل وتنسَ الصورة الكبيرة", emoji: "🗺️", category: .productivity),
        MotivationalMessage(id: 34, text: "العمل المتواصل بلا راحة تقلّ جودته مع الوقت، خذ راحة", emoji: "📉", category: .productivity),
        MotivationalMessage(id: 35, text: "دقائق الراحة توفّر عليك ساعات من العمل المشتّت", emoji: "🔋", category: .productivity),
        MotivationalMessage(id: 36, text: "رتّب مكتبك وصفِّ ذهنك، البيئة النظيفة تصنع تفكيراً صافياً", emoji: "🧹", category: .productivity),
        MotivationalMessage(id: 37, text: "تذكّر نعم الله عليك واشكره", emoji: "📝", category: .productivity),

        // --- تحفيز عام (مدمجة مع الأصلية) ---
        MotivationalMessage(id: 38, text: "لا تنسَ أن تبتسم، فالابتسامة صدقة", emoji: "😊", category: .original),
        MotivationalMessage(id: 39, text: "اتصل بأهلك أو أرسل لهم رسالة", emoji: "📱", category: .original),
        MotivationalMessage(id: 40, text: "كافئ نفسك على ما أنجزت، ولا تسعَ وراء الكمال دائماً", emoji: "🏆", category: .original),
    ]
}
