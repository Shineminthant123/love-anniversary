/// ပါးပါး ❤️ ခလေးလေး App အတွက် ကိုယ်ပိုင်အချက်အလက်များကို ဤဖိုင်တွင် အလွယ်တကူ ပြင်ဆင်နိုင်ပါသည်။
/// (App ထဲက Settings ⚙️ မှတစ်ဆင့်လည်း တိုက်ရိုက် ပြင်ဆင်နိုင်ပါသည်)
class LoveConfig {
  static const String appTitle = 'ပါးပါး ❤️ ခလေးလေး';

  // ==================== SUPABASE ONLINE SYNC CONFIG ====================
  // Supabase Project > Settings > API ထဲက Project URL နဲ့ anon public key ကို ဤနေရာတွင် ထည့်ပါ။
  // (App ထဲက Settings ⚙️ မှတစ်ဆင့်လည်း တိုက်ရိုက် ချိတ်ဆက်နိုင်ပါသည်)
  static const String supabaseUrl = 'https://llqqbgvrnjfcadnkaonc.supabase.co';
  static const String supabaseAnonKey =
      'sb_publishable_JBMF_U2ZE6lJa3h52TFIww_nb0E90_R';
  static const String defaultRoomCode = 'PARPAR-1205';

  static bool get hasDefaultSupabase =>
      supabaseUrl.startsWith('https://') && supabaseAnonKey.isNotEmpty;

  // နှစ်ယောက်နာမည် (Default)
  static const String partnerOneName = 'ပါးပါး';
  static const String partnerTwoName = 'ခလေးလေး';

  // ချစ်သူစဖြစ်တဲ့နေ့ (Year, Month, Day, Hour, Minute)
  // App ထဲက Settings ထဲမှာလည်း အလွယ်တကူ ပြန်ပြောင်းလို့ရပါတယ်
  static final DateTime defaultAnniversaryDate = DateTime(2024, 12, 5, 0, 0);

  // Secret Passcode (Default: 1205 — ဖွင့်ထားချင်ရင် Settings ထဲမှာ On လို့ရပါတယ်)
  static const String defaultPasscode = '1205';
  static const String passcodeHint = 'တို့နှစ်ယောက်ရဲ့ အမှတ်တရ ဂဏန်း ၄ လုံး 💕';

  // Home Screen မှာ ပြမယ့် နေ့စဉ် အချစ်စကားလေးများ
  static const List<String> dailyLoveNotes = [
    'ခလေးလေး ပြုံးနေတာလေးက ပါးပါးအတွက် ကမ္ဘာပေါ်မှာ အလှဆုံးပဲ 💕',
    'ဘယ်လောက်ပဲ ပင်ပန်းနေပါစေ ခလေးလေးအသံလေး ကြားလိုက်ရင် အမောပြေသွားတယ် 🫂',
    'ဒီနေ့လည်း မနေ့ကထက် ပိုချစ်တယ်နော် ခလေးလေး ❤️',
    'ခလေးလေး စိတ်ကောက်ရင်တောင် ချစ်စရာလေးမို့ ပါးပါးက အမြဲချော့မှာ 🥺💗',
    'အတူတူ ဖြတ်သန်းမယ့် မနက်ဖြန်တိုင်းက ပျော်စရာတွေချည်းပဲ ဖြစ်စေရမယ် ✨',
    'ခလေးလေးက ပါးပါးရဲ့ အချစ်ဆုံးလေး၊ ဂရုစိုက်ခံချင်ဆုံးလေး 🌷',
    'I may not be perfect, but my love for ခလေးလေး always is. 💘',
    'ဘယ်သွားသွား ဘာလုပ်လုပ် ခလေးလေးနဲ့ အတူတူဆိုရင် အရာရာ ပြည့်စုံတယ် 🏡💞',
  ];

  // စာလွှာလေး (Love Letter)
  static const String letterTitle = 'ခလေးလေးအတွက် ပါးပါးဆီက စာလေး 💌';
  static const String defaultLoveLetter = '''ချစ်ရတဲ့ ခလေးလေးရေ...

ဒီနေ့လေးက တို့နှစ်ယောက်အတွက် အရမ်းအဓိပ္ပာယ်ရှိတဲ့ အမှတ်တရ နေ့လေးတစ်နေ့ပါ။

ခလေးလေးနဲ့ စတွေ့ခဲ့တဲ့နေ့ကစပြီး ပါးပါးရဲ့ နေ့ရက်တိုင်းက ပိုပြီးနွေးထွေးလာတယ်၊ ပိုပြီးပျော်စရာကောင်းလာတယ်။ တစ်ခါတလေ စိတ်ကောက်တတ်တဲ့ ခလေးလေးရော၊ ချွဲတတ်တဲ့ ခလေးလေးရော၊ ရယ်မောနေတတ်တဲ့ ခလေးလေးရော... ခလေးလေးရဲ့ ပုံစံအားလုံးကို ပါးပါးက မြတ်နိုးတယ်။

ရှေ့ဆက်ရမယ့် နေ့ရက်တွေတိုင်းမှာလည်း ခလေးလေးရဲ့ လက်ကို တွဲပြီး ပျော်ရွှင်မှုတွေရော၊ အခက်အခဲတွေရော အတူတူ ဖြတ်ကျော်သွားမယ်နော်။

အမြဲတမ်း ခလေးလေးဘေးမှာ ရှိနေမယ့်
ပါးပါး ❤️''';

  // အမှတ်တရ Timeline (Default Memories — App ထဲမှာလည်း ဓာတ်ပုံနဲ့ ထပ်ထည့်လို့ရပါတယ်)
  static final List<MemoryItem> defaultMemories = [
    MemoryItem(
      id: 'mem_1',
      title: 'စတင်ဆုံတွေ့ခဲ့တဲ့နေ့ ✨',
      dateText: 'First Spark',
      story: 'ခလေးလေးကို စမြင်လိုက်ရတဲ့အချိန်ကစပြီး ပါးပါးရင်ထဲမှာ ထူးခြားတဲ့ ခံစားချက်လေး စဖြစ်ခဲ့တယ်။',
      emoji: '🌸',
    ),
    MemoryItem(
      id: 'mem_2',
      title: 'ပထမဆုံး Date လေး ☕',
      dateText: 'Sweet Beginning',
      story: 'စကားတွေအများကြီး ပြောရင်း အချိန်ကုန်မှန်းမသိ ကုန်သွားခဲ့တဲ့ ပထမဆုံး အတူတူရှိချိန်လေး။',
      emoji: '🧋',
    ),
    MemoryItem(
      id: 'mem_3',
      title: 'ချစ်သူတွေ ဖြစ်ခဲ့ကြတဲ့နေ့ 💘',
      dateText: 'Official Us',
      story: 'ပါးပါးနဲ့ ခလေးလေး တရားဝင် တို့နှစ်ယောက် ဖြစ်သွားတဲ့ ဘဝရဲ့ အပျော်ဆုံးနေ့လေး။',
      emoji: '💍',
    ),
    MemoryItem(
      id: 'mem_4',
      title: 'အမြဲတမ်း အတူတူ 🌈',
      dateText: 'Forever & Always',
      story: 'နောင်နှစ်ပေါင်းများစွာတိုင်အောင် ဒီလိုပဲ ပျော်ပျော်ရွှင်ရွှင် ချစ်နေကြမယ်နော်။',
      emoji: '🏡',
    ),
  ];

  // Love Coupons
  static const List<CouponItem> defaultCoupons = [
    CouponItem(
      id: 'cp_1',
      title: 'မုန့်ဝယ်ကျွေးခွင့်',
      subtitle: 'ခလေးလေး စားချင်တဲ့ မုန့်/Bubble Tea ပါးပါးက ဝယ်ကျွေးမယ် 🧋',
      emoji: '🧋',
    ),
    CouponItem(
      id: 'cp_2',
      title: 'စိတ်ကောက်ပြေခွင့်',
      subtitle: 'ဒီကူပွန်သုံးလိုက်တာနဲ့ ပါးပါးက ချက်ချင်း ချော့ပြီး စိတ်ကောက်ပြေအောင် လုပ်ပေးမယ် 🥺',
      emoji: '🤍',
    ),
    CouponItem(
      id: 'cp_3',
      title: 'တစ်နေ့လုံး ဖက်ထားခွင့်',
      subtitle: 'အားရပါးရ ဖက်ထားပြီး ချွဲလို့ရမယ့် VIP ကူပွန်လေး 🫂',
      emoji: '🫂',
    ),
    CouponItem(
      id: 'cp_4',
      title: 'Movie Date ရွေးချယ်ခွင့်',
      subtitle: 'ခလေးလေး ကြည့်ချင်တဲ့ ဇာတ်ကားကို ပါးပါးနဲ့ အတူတူကြည့်မယ် 🎬',
      emoji: '🎬',
    ),
    CouponItem(
      id: 'cp_5',
      title: 'ခိုင်းသမျှ လုပ်ပေးခွင့်',
      subtitle: 'တစ်ရက်တာ ခလေးလေး ခိုင်းသမျှ ပါးပါးက မညည်းဘဲ လုပ်ပေးမယ် 👑',
      emoji: '👑',
    ),
    CouponItem(
      id: 'cp_6',
      title: 'Midnight Snack ကူပွန်',
      subtitle: 'ညဘက် ဗိုက်ဆာရင် ခလေးလေး စားချင်တာ ဝယ်ပေး/လုပ်ပေးမယ် 🍜',
      emoji: '🍜',
    ),
  ];

  // Date Wheel Options
  static const List<String> wheelOptions = [
    'Bubble Tea Date 🧋',
    'Movie & Cuddles 🎬',
    'Hotpot / BBQ 🍲',
    'ညနေခင်း လမ်းလျှောက် 🌅',
    'Photo Booth ရိုက်မယ် 📸',
    'မုန့်အတူတူ လုပ်စားမယ် 🍰',
    'တစ်ယောက်နဲ့တစ်ယောက် ဖက်ထားမယ် 🫂',
    'Surprise Gift 🎁',
  ];

  // Mini Love Quiz
  static const List<QuizQuestion> quizQuestions = [
    QuizQuestion(
      question: 'ပါးပါးက ခလေးလေးရဲ့ ဘာကို အချစ်ဆုံးလဲ?',
      options: [
        'ပြုံးရယ်နေတဲ့ မျက်နှာလေး',
        'ချွဲတတ်တဲ့ အကျင့်လေး',
        'ခလေးလေးရဲ့ အရာအားလုံး',
        'စိတ်ကောက်တတ်တဲ့ ပုံစံလေး',
      ],
      correctIndex: 2,
      sweetNote: 'မှန်တယ်! ခလေးလေးရဲ့ အရာအားလုံးကို ပါးပါးက ချစ်တာ 💕',
    ),
    QuizQuestion(
      question: 'ခလေးလေး စိတ်ကောက်ရင် ပါးပါး ဘာအရင်လုပ်လေ့ရှိလဲ?',
      options: [
        'မုန့်ဝယ်ကျွေးပြီး ချော့တယ်',
        'ချက်ချင်း ဖက်ထားပြီး ချော့တယ်',
        'ချစ်စရာစကားလေးတွေ ပြောတယ်',
        'အကုန်လုံး လုပ်ပေးတယ် ❤️',
      ],
      correctIndex: 3,
      sweetNote: 'ခလေးလေး စိတ်ပြေဖို့ဆို ပါးပါးက အကုန်လုပ်ပေးဖို့ အသင့်ပဲ 🫂',
    ),
    QuizQuestion(
      question: 'ပါးပါး အပျော်ဆုံး အချိန်က ဘယ်အချိန်လဲ?',
      options: [
        'ခလေးလေးနဲ့ အတူတူ ရှိနေတဲ့အချိန်',
        'ခလေးလေး စာပို့လာတဲ့အချိန်',
        'ခလေးလေး ပျော်နေတာ မြင်ရတဲ့အချိန်',
        'အားလုံးပဲပေါ့! 🥰',
      ],
      correctIndex: 3,
      sweetNote: 'ခလေးလေး ပျော်နေရင် ပါးပါးလည်း အပျော်ဆုံးပဲ ✨',
    ),
    QuizQuestion(
      question: 'ခလေးလေးနဲ့ ပါးပါး ဘယ်လောက်ကြာကြာ ချစ်ကြမလဲ?',
      options: [
        'တစ်နှစ်',
        'ဆယ်နှစ်',
        'တစ်သက်လုံး အတူတူ 💍',
        'အနှစ် ၁၀၀',
      ],
      correctIndex: 2,
      sweetNote: 'တစ်သက်လုံး လက်တွဲမဖြုတ်ဘဲ အတူတူ ချစ်သွားမယ်နော် 💞',
    ),
  ];

  // Mood Check-in Options
  static const List<String> moodOptions = [
    '🥰 ပျော်နေတယ်',
    '🥺 လွမ်းနေတယ်',
    '🤗 ဖက်ချင်တယ်',
    '😤 စိတ်ကောက်နေတယ်',
    '😴 အိပ်ချင်နေတယ်',
  ];

  // Open When... Envelopes
  static const List<OpenWhenLetter> defaultOpenWhenLetters = [
    OpenWhenLetter(
      id: 'ow_1',
      title: 'ပါးပါးကို လွမ်းတဲ့အခါ ဖွင့်ဖတ်ပါ 🥺',
      emoji: '💭',
      body: 'ခလေးလေး ပါးပါးကို လွမ်းနေပြီလား? ပါးပါးလည်း အခုချိန် ခလေးလေးကို အရမ်းလွမ်းနေတယ်နော်။ မျက်စိမှိတ်ပြီး ပါးပါးဖက်ထားပေးတယ်လို့ တွေးလိုက်ပါ 🫂❤️',
    ),
    OpenWhenLetter(
      id: 'ow_2',
      title: 'စိတ်ကောက်နေတဲ့အခါ ဖွင့်ဖတ်ပါ 😤',
      emoji: '🌷',
      body: 'ဟိတ်... ပါးပါးရဲ့ ခလေးလေး စိတ်ကောက်နေတာလား? ပါးပါး မှားသွားတာရှိရင် တောင်းပန်ပါတယ်နော်။ ခလေးလေး ပြုံးသွားအောင် မုန့်ဝယ်ကျွေးပြီး ချော့မယ် 🥺💕',
    ),
    OpenWhenLetter(
      id: 'ow_3',
      title: 'စိတ်ညစ် / ပင်ပန်းနေတဲ့အခါ ဖွင့်ဖတ်ပါ 🌧️',
      emoji: '🌈',
      body: 'ဒီနေ့ ပင်ပန်းခဲ့တယ်မလား ခလေးလေး? ဘာတွေပဲ ကြုံရပါစေ ခလေးလေးဘေးမှာ ပါးပါး အမြဲရှိနေပေးမယ်နော်။ ခဏနားပြီး ရေသောက်လိုက်ဦး 🤍',
    ),
    OpenWhenLetter(
      id: 'ow_4',
      title: 'အိပ်မပျော်တဲ့ညတွေမှာ ဖွင့်ဖတ်ပါ 🌙',
      emoji: '✨',
      body: 'ညဉ့်နက်နေပြီ အိပ်မပျော်သေးဘူးလား? ဖုန်းချပြီး စောင်လေးခြုံ၊ ပါးပါးရဲ့ Goodnight kiss လေး ယူပြီး အိပ်မက်လှလှ မက်ပါစေနော် 😘💤',
    ),
  ];

  // Couple Bucket List
  static const List<BucketItem> defaultBucketList = [
    BucketItem(id: 'bk_1', title: 'ကမ်းခြေအတူတူ ခရီးသွားမယ် 🏖️', done: false),
    BucketItem(id: 'bk_2', title: 'Matching Couple Shirt ဝတ်ပြီး Date လုပ်မယ် 👕', done: false),
    BucketItem(id: 'bk_3', title: 'မီးဖိုချောင်ထဲမှာ ဟင်းအတူတူ ချက်စားမယ် 🍳', done: false),
    BucketItem(id: 'bk_4', title: 'ညဈေးလျှောက်ပြီး မုန့်အစုံ စားမယ် 🍢', done: false),
    BucketItem(id: 'bk_5', title: 'Photo Booth ထဲမှာ ချစ်စရာပုံတွေ အများကြီး ရိုက်မယ် 📸', done: false),
  ];
}

class OpenWhenLetter {
  final String id;
  final String title;
  final String emoji;
  final String body;

  const OpenWhenLetter({
    required this.id,
    required this.title,
    required this.emoji,
    required this.body,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'emoji': emoji,
        'body': body,
      };

  factory OpenWhenLetter.fromJson(Map<String, dynamic> json) => OpenWhenLetter(
        id: json['id'] as String,
        title: json['title'] as String,
        emoji: (json['emoji'] as String?) ?? '✉️',
        body: json['body'] as String,
      );
}

class BucketItem {
  final String id;
  final String title;
  final bool done;

  const BucketItem({
    required this.id,
    required this.title,
    required this.done,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'done': done,
      };

  factory BucketItem.fromJson(Map<String, dynamic> json) => BucketItem(
        id: json['id'] as String,
        title: json['title'] as String,
        done: (json['done'] as bool?) ?? false,
      );
}

class MemoryItem {
  final String id;
  final String title;
  final String dateText;
  final String story;
  final String emoji;
  final String? imagePath;
  final String? imageUrl;

  const MemoryItem({
    required this.id,
    required this.title,
    required this.dateText,
    required this.story,
    required this.emoji,
    this.imagePath,
    this.imageUrl,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'dateText': dateText,
        'story': story,
        'emoji': emoji,
        'imagePath': imagePath,
        'imageUrl': imageUrl,
      };

  factory MemoryItem.fromJson(Map<String, dynamic> json) => MemoryItem(
        id: json['id'] as String,
        title: json['title'] as String,
        dateText: json['dateText'] as String,
        story: json['story'] as String,
        emoji: (json['emoji'] as String?) ?? '📸',
        imagePath: json['imagePath'] as String?,
        imageUrl: json['imageUrl'] as String?,
      );
}

class CouponItem {
  final String id;
  final String title;
  final String subtitle;
  final String emoji;

  const CouponItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.emoji,
  });
}

class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String sweetNote;

  const QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.sweetNote,
  });
}
