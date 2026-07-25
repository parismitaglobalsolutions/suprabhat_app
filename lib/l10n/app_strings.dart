/// UI string translations: key -> { 'hi', 'gu', 'en' }.
///
/// Hindi is the default app language. Keep keys stable; read them via `tr(key)`
/// from locale_service.dart. Brand name "Suprabhat" and emojis are not translated.
const Map<String, Map<String, String>> kStrings = {
  // ── Home ──────────────────────────────────────────────────────────────────
  'tagline': {
    'hi': 'सुप्रभात संदेश बनाएं',
    'gu': 'સુપ્રભાત સંદેશ બનાવો',
    'en': 'Morning Greeting Creator',
  },
  'create_greeting': {
    'hi': 'संदेश बनाएं',
    'gu': 'સંદેશ બનાવો',
    'en': 'Create Greeting',
  },
  'browse_templates': {
    'hi': 'टेम्पलेट देखें',
    'gu': 'ટેમ્પલેટ જુઓ',
    'en': 'Browse Templates',
  },
  'templates': {'hi': 'टेम्पलेट', 'gu': 'ટેમ્પલેટ', 'en': 'Templates'},
  'see_all': {'hi': 'सभी देखें', 'gu': 'બધા જુઓ', 'en': 'See all'},
  'how_to_use': {
    'hi': 'कैसे उपयोग करें',
    'gu': 'કેવી રીતે વાપરવું',
    'en': 'How to use'
  },
  'tip1_title': {
    'hi': 'पृष्ठभूमि चुनें',
    'gu': 'બેકગ્રાઉન્ડ પસંદ કરો',
    'en': 'Pick a background'
  },
  'tip1_sub': {
    'hi': 'गैलरी, कैमरा या ऑनलाइन खोजें',
    'gu': 'ગેલેરી, કૅમેરા અથવા ઓનલાઈન શોધો',
    'en': 'Gallery, camera, or search online',
  },
  'tip2_title': {
    'hi': 'अपना संदेश लिखें',
    'gu': 'તમારો સંદેશ ઉમેરો',
    'en': 'Add your message'
  },
  'tip2_sub': {
    'hi': 'हिन्दी, गुजराती या अंग्रेज़ी',
    'gu': 'હિન્દી, ગુજરાતી અથવા અંગ્રેજી',
    'en': 'Hindi, Gujarati, or English',
  },
  'tip3_title': {
    'hi': 'तुरंत भेजें',
    'gu': 'તરત જ શેર કરો',
    'en': 'Share instantly'
  },
  'tip3_sub': {
    'hi': 'व्हाट्सएप, इंस्टाग्राम या डिवाइस में सेव करें',
    'gu': 'વોટ્સએપ, ઇન્સ્ટાગ્રામ અથવા ડિવાઇસમાં સાચવો',
    'en': 'WhatsApp, Instagram, or save to device',
  },
  'quote_of_day': {
    'hi': 'आज का विचार',
    'gu': 'આજનો વિચાર',
    'en': 'Quote of the Day'
  },
  'tap_share_instantly': {
    'hi': 'तुरंत भेजने के लिए टैप करें',
    'gu': 'તરત શેર કરવા ટૅપ કરો',
    'en': 'Tap to share instantly',
  },
  'refresh': {
    'hi': 'नया लाएं',
    'gu': 'નવો',
    'en': 'Refresh',
  },
  'shuffle': {
    'hi': 'नई तस्वीरें',
    'gu': 'નવી તસવીરો',
    'en': 'Shuffle',
  },
  'copy': {
    'hi': 'कॉपी करें',
    'gu': 'કૉપિ',
    'en': 'Copy',
  },
  'quote_copied': {
    'hi': 'कॉपी हो गया!',
    'gu': 'કૉપિ થયું!',
    'en': 'Copied to clipboard',
  },
  'notif_title': {
    'hi': '🌅 रोज़ सुबह याद दिलाएं',
    'gu': '🌅 દરરોજ સવારે યાદ',
    'en': '🌅 Daily Morning Reminder',
  },
  'notif_body': {
    'hi':
        'हर सुबह एक प्यारी याद पाएं ताकि आप अपनों को सुप्रभात संदेश भेजना कभी न भूलें?',
    'gu':
        'દરરોજ સવારે હળવી યાદ મેળવો જેથી તમે પ્રિયજનોને સુપ્રભાત સંદેશ મોકલવાનું ક્યારેય ભૂલશો નહીં?',
    'en':
        'Get a gentle reminder every morning so you never miss sending a good morning greeting to your loved ones?',
  },
  'not_now': {'hi': 'अभी नहीं', 'gu': 'હમણાં નહીં', 'en': 'Not now'},
  'yes_remind': {
    'hi': 'हाँ, याद दिलाएं',
    'gu': 'હા, યાદ કરાવો',
    'en': 'Yes, remind me'
  },
  'choose_language': {
    'hi': 'भाषा चुनें',
    'gu': 'ભાષા પસંદ કરો',
    'en': 'Choose Language'
  },

  // ── Image source ────────────────────────────────────────────────────────
  'choose_background': {
    'hi': 'पृष्ठभूमि चुनें',
    'gu': 'બેકગ્રાઉન્ડ પસંદ કરો',
    'en': 'Choose Background',
  },
  'camera': {'hi': 'कैमरा', 'gu': 'કૅમેરા', 'en': 'Camera'},
  'gallery': {'hi': 'गैलरी', 'gu': 'ગેલેરી', 'en': 'Gallery'},
  'search_online': {
    'hi': 'ऑनलाइन खोजें (Pexels)',
    'gu': 'ઓનલાઈન શોધો (Pexels)',
    'en': 'Search Online (Pexels)',
  },
  'search_hint': {
    'hi': 'सुबह, फूल, प्रकृति…',
    'gu': 'સવાર, ફૂલ, કુદરત…',
    'en': 'morning, flowers, nature…',
  },
  'load_morning': {
    'hi': 'सुबह की तस्वीरें लाएं',
    'gu': 'સવારની તસવીરો લાવો',
    'en': 'Load morning images',
  },
  'key_missing': {
    'hi':
        'ऑनलाइन तस्वीरें खोजने के लिए अपनी मुफ्त Pexels API कुंजी जोड़ें (SECURITY.md देखें)।',
    'gu':
        'ઓનલાઈન તસવીરો શોધવા માટે તમારી મફત Pexels API કી ઉમેરો (SECURITY.md જુઓ).',
    'en':
        'To search online images, add your free Pexels API key (see SECURITY.md).',
  },

  // ── Editor ──────────────────────────────────────────────────────────────
  'edit_greeting': {
    'hi': 'संदेश संपादित करें',
    'gu': 'સંદેશ સંપાદિત કરો',
    'en': 'Edit Greeting'
  },
  'next': {'hi': 'आगे →', 'gu': 'આગળ →', 'en': 'Next →'},
  'undo': {'hi': 'पूर्ववत', 'gu': 'પાછું', 'en': 'Undo'},
  'change_background': {
    'hi': 'पृष्ठभूमि बदलें',
    'gu': 'બેકગ્રાઉન્ડ બદલો',
    'en': 'Change Background'
  },
  'add_text': {'hi': 'टेक्स्ट जोड़ें', 'gu': 'ટેક્સ્ટ ઉમેરો', 'en': 'Add Text'},
  'tab_text': {'hi': 'टेक्स्ट', 'gu': 'ટેક્સ્ટ', 'en': 'Text'},
  'tab_stickers': {'hi': 'स्टिकर', 'gu': 'સ્ટિકર', 'en': 'Stickers'},
  'tab_frames': {'hi': 'फ्रेम', 'gu': 'ફ્રેમ', 'en': 'Frames'},
  'tab_filters': {'hi': 'फ़िल्टर', 'gu': 'ફિલ્ટર', 'en': 'Filters'},
  'tab_templates': {'hi': 'टेम्पलेट', 'gu': 'ટેમ્પલેટ', 'en': 'Templates'},
  'tap_text_hint': {
    'hi': 'संपादित करने के लिए टेक्स्ट पर टैप करें, या नया जोड़ें',
    'gu': 'સંપાદિત કરવા ટેક્સ્ટ પર ટૅપ કરો, અથવા નવું ઉમેરો',
    'en': 'Tap text on canvas to edit, or add new',
  },
  'enter_message': {
    'hi': 'अपना संदेश लिखें…',
    'gu': 'તમારો સંદેશ લખો…',
    'en': 'Enter your message…'
  },
  'colour': {'hi': 'रंग', 'gu': 'રંગ', 'en': 'Colour'},
  'size': {'hi': 'आकार', 'gu': 'કદ', 'en': 'Size'},
  'cancel': {'hi': 'रद्द करें', 'gu': 'રદ કરો', 'en': 'Cancel'},
  'add': {'hi': 'जोड़ें', 'gu': 'ઉમેરો', 'en': 'Add'},
  'export_failed': {
    'hi': 'एक्सपोर्ट विफल',
    'gu': 'એક્સપોર્ટ નિષ્ફળ',
    'en': 'Export failed'
  },

  // ── Preview ─────────────────────────────────────────────────────────────
  'preview': {'hi': 'पूर्वावलोकन', 'gu': 'પૂર્વાવલોકન', 'en': 'Preview'},
  'share': {'hi': 'भेजें', 'gu': 'શેર કરો', 'en': 'Share'},
  'share_whatsapp': {
    'hi': 'व्हाट्सएप पर भेजें',
    'gu': 'વોટ્સએપ પર શેર કરો',
    'en': 'Share via WhatsApp'
  },
  'save_device': {
    'hi': 'डिवाइस में सेव करें',
    'gu': 'ડિવાઇસમાં સાચવો',
    'en': 'Save to Device'
  },
  'saving': {
    'hi': 'सेव हो रहा है…',
    'gu': 'સાચવાઈ રહ્યું છે…',
    'en': 'Saving…'
  },
  'saved': {'hi': 'सेव हो गया!', 'gu': 'સાચવાઈ ગયું!', 'en': 'Saved!'},
  'saved_ok': {
    'hi': '✅ डिवाइस में सेव हुआ',
    'gu': '✅ ડિવાઇસમાં સાચવ્યું',
    'en': '✅ Saved to device'
  },
  'save_fail': {
    'hi': '❌ सेव नहीं हो सका। स्टोरेज अनुमति जांचें।',
    'gu': '❌ સાચવી શકાયું નહીં. સ્ટોરેજ પરવાનગી તપાસો.',
    'en': '❌ Could not save. Check storage permission.',
  },
  'save_permission_title': {
    'hi': 'फ़ोटो की अनुमति चाहिए',
    'gu': 'ફોટોની પરવાનગી જરૂરી',
    'en': 'Photos permission needed',
  },
  'save_permission_body': {
    'hi':
        'गैलरी में सेव करने के लिए ऐप को फ़ोटो की अनुमति दें। सेटिंग्स खोलकर अनुमति दें।',
    'gu':
        'ગૅલેરીમાં સાચવવા માટે ઍપને ફોટોની પરવાનગી આપો. સેટિંગ્સ ખોલીને પરવાનગી આપો.',
    'en':
        'Allow Photos access so the app can save the image to your gallery. Open Settings to grant it.',
  },
  'open_settings': {
    'hi': 'सेटिंग्स खोलें',
    'gu': 'સેટિંગ્સ ખોલો',
    'en': 'Open Settings',
  },

  // ── Maintenance screen ────────────────────────────────────────────────────
  'maintenance_title': {
    'hi': 'थोड़ी देर में मिलते हैं',
    'gu': 'થોડી જ ક્ષણોમાં મળીએ',
    'en': "We'll be back shortly",
  },
  'maintenance_body_default': {
    'hi':
        'हम ऐप को बेहतर बना रहे हैं। कृपया कुछ देर बाद पुनः प्रयास करें — आपका धन्यवाद!',
    'gu':
        'અમે ઍપને વધુ સારી બનાવી રહ્યા છીએ. થોડી વારે ફરી પ્રયત્ન કરો — આભાર!',
    'en':
        'We are making the app better. Please try again in a few minutes — thank you!',
  },
  'maintenance_checking': {
    'hi': 'देख रहे हैं…',
    'gu': 'ચકાસી રહ્યાં છીએ…',
    'en': 'Checking…',
  },
  'try_again': {
    'hi': 'फिर से कोशिश करें',
    'gu': 'ફરી પ્રયત્ન કરો',
    'en': 'Try Again',
  },

  // ── Rate the app ──────────────────────────────────────────────────────────
  'rate_title': {
    'hi': 'क्या आपको Suprabhat पसंद है?',
    'gu': 'શું તમને Suprabhat ગમે છે?',
    'en': 'Loving Suprabhat?',
  },
  'rate_body': {
    'hi':
        'अगर हाँ, तो कृपया Play Store पर हमें रेटिंग दें — इससे ऐप को और बेहतर बनाने में मदद मिलेगी।',
    'gu':
        'જો હા, તો કૃપા કરીને Play Store પર અમને રેટિંગ આપો — તે ઍપને વધુ સારી બનાવવામાં મદદ કરશે.',
    'en':
        "If yes, please rate us on the Play Store — it helps us make the app even better.",
  },
  'rate_now': {
    'hi': 'अभी रेट करें',
    'gu': 'હમણાં રેટ કરો',
    'en': 'Rate Now',
  },
  'rate_later': {
    'hi': 'बाद में',
    'gu': 'પછી',
    'en': 'Maybe later',
  },

  // ── Share the app ─────────────────────────────────────────────────────────
  'share_app': {
    'hi': 'ऐप शेयर करें',
    'gu': 'ઍપ શેર કરો',
    'en': 'Share App',
  },
  'share_app_text': {
    'hi': '🌅 Suprabhat App — रोज़ सुबह सुप्रभात संदेश बनाओ और भेजो!',
    'gu': '🌅 Suprabhat App — દરરોજ સવારે સુપ્રભાત સંદેશ બનાવો અને મોકલો!',
    'en':
        '🌅 Suprabhat App — Create and send beautiful morning greetings every day!',
  },
  'share_app_subject': {
    'hi': 'Suprabhat — सुप्रभात संदेश बनाने वाला ऐप',
    'gu': 'Suprabhat — સુપ્રભાત સંદેશ બનાવનાર ઍપ',
    'en': 'Suprabhat — Morning Greeting Creator',
  },
  'share_fail': {
    'hi': '❌ तस्वीर भेजी नहीं जा सकी।',
    'gu': '❌ તસવીર શેર કરી શકાઈ નહીં.',
    'en': '❌ Could not share the image.',
  },

  // ── Text panel ────────────────────────────────────────────────────────────
  'enter_text': {
    'hi': 'टेक्स्ट लिखें…',
    'gu': 'ટેક્સ્ટ લખો…',
    'en': 'Enter text…'
  },
  'font_size': {'hi': 'फ़ॉन्ट आकार', 'gu': 'ફોન્ટ કદ', 'en': 'Font Size'},
  'font_language': {
    'hi': 'फ़ॉन्ट / भाषा',
    'gu': 'ફોન્ટ / ભાષા',
    'en': 'Font / Language'
  },
  'pick_colour': {'hi': 'रंग चुनें', 'gu': 'રંગ પસંદ કરો', 'en': 'Pick Colour'},
  'apply': {'hi': 'लागू करें', 'gu': 'લાગુ કરો', 'en': 'Apply'},
  'align_left': {'hi': '⬅ बाएँ', 'gu': '⬅ ડાબે', 'en': '⬅ Left'},
  'align_right': {'hi': 'दाएँ ➡', 'gu': 'જમણે ➡', 'en': 'Right ➡'},
  'align_center': {'hi': '↔ बीच', 'gu': '↔ મધ્ય', 'en': '↔ Center'},
  'shadow': {'hi': 'छाया', 'gu': 'છાયા', 'en': 'Shadow'},
  'delete': {'hi': '🗑 हटाएं', 'gu': '🗑 કાઢો', 'en': '🗑 Delete'},
  'text_label': {'hi': 'टेक्स्ट', 'gu': 'ટેક્સ્ટ', 'en': 'Text'},
  'box_label': {'hi': 'बॉक्स', 'gu': 'બોક્સ', 'en': 'Box'},

  // ── Filter panel ──────────────────────────────────────────────────────────
  'brightness': {'hi': 'चमक', 'gu': 'તેજ', 'en': 'Brightness'},
  'contrast': {'hi': 'कंट्रास्ट', 'gu': 'કોન્ટ્રાસ્ટ', 'en': 'Contrast'},
  'warmth': {'hi': 'गर्माहट', 'gu': 'ગરમાશ', 'en': 'Warmth'},
  'reset': {'hi': 'रीसेट', 'gu': 'રીસેટ', 'en': 'Reset'},

  // ── Frame panel ───────────────────────────────────────────────────────────
  'none': {'hi': 'कोई नहीं', 'gu': 'કંઈ નહીં', 'en': 'None'},
  'frame': {'hi': 'फ्रेम', 'gu': 'ફ્રેમ', 'en': 'Frame'},
};
