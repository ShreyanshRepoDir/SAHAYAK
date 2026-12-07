import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/settings_provider.dart';

/// All UI text in English and Hindi.
/// Simple map instead of code generation — easy to read and edit for two languages.
const Map<String, Map<String, String>> _strings = {
  // General
  'app_tagline': {'en': 'Your phone helper', 'hi': 'आपका फ़ोन सहायक'},
  'continue': {'en': 'Continue', 'hi': 'आगे बढ़ें'},
  'next': {'en': 'Next', 'hi': 'अगला'},
  'previous': {'en': 'Previous', 'hi': 'पिछला'},
  'skip': {'en': 'Skip', 'hi': 'छोड़ें'},
  'start': {'en': 'Start', 'hi': 'शुरू करें'},
  'back': {'en': 'Back', 'hi': 'वापस'},
  'ok': {'en': 'OK', 'hi': 'ठीक है'},
  'cancel': {'en': 'Cancel', 'hi': 'रद्द करें'},
  'listen': {'en': 'Listen', 'hi': 'सुनें'},
  'demo_label': {'en': 'DEMO', 'hi': 'डेमो'},
  'demo_sheet_title': {'en': 'This is a demonstration', 'hi': 'यह एक डेमो है'},
  'demo_sheet_body': {
    'en': 'This screen uses sample data to show how the feature will work in the future. It does not do the real job yet.',
    'hi': 'यह स्क्रीन नमूना जानकारी से दिखाती है कि यह सुविधा आगे कैसे काम करेगी। अभी यह असली काम नहीं करती।'
  },
  'close_app_title': {'en': 'Close Sahayak?', 'hi': 'सहायक बंद करें?'},
  'close': {'en': 'Close', 'hi': 'बंद करें'},

  // Language
  'choose_language': {'en': 'Choose your language', 'hi': 'अपनी भाषा चुनें'},

  // Onboarding
  'onb1_title': {'en': 'Just speak', 'hi': 'बस बोलिए'},
  'onb1_body': {
    'en': 'Tap the microphone and ask anything. Sahayak answers in simple words and speaks aloud.',
    'hi': 'माइक दबाएँ और कुछ भी पूछें। सहायक आसान शब्दों में जवाब देगा और बोलकर सुनाएगा।'
  },
  'onb2_title': {'en': 'Learn your phone', 'hi': 'अपना फ़ोन सीखें'},
  'onb2_body': {
    'en': 'Easy step-by-step lessons for video calls, UPI, hotspot and more.',
    'hi': 'वीडियो कॉल, UPI, हॉटस्पॉट और भी बहुत कुछ के आसान पाठ, एक-एक कदम।'
  },
  'onb3_title': {'en': 'Stay safe', 'hi': 'सुरक्षित रहें'},
  'onb3_body': {
    'en': 'See how Sahayak will warn about scams, remind you and help in emergencies. These are demo features.',
    'hi': 'देखें कि सहायक धोखे से कैसे बचाएगा, याद दिलाएगा और मुसीबत में मदद करेगा। ये डेमो सुविधाएँ हैं।'
  },
  'mic_permission_title': {'en': 'Sahayak needs the microphone', 'hi': 'सहायक को माइक चाहिए'},
  'mic_permission_body': {
    'en': 'So that it can hear your questions. You can also type instead.',
    'hi': 'ताकि वह आपके सवाल सुन सके। आप लिखकर भी पूछ सकते हैं।'
  },
  'allow': {'en': 'Allow', 'hi': 'अनुमति दें'},
  'not_now': {'en': 'Not now', 'hi': 'अभी नहीं'},

  // Home
  'good_morning': {'en': 'Good morning', 'hi': 'सुप्रभात'},
  'good_afternoon': {'en': 'Good afternoon', 'hi': 'नमस्ते'},
  'good_evening': {'en': 'Good evening', 'hi': 'शुभ संध्या'},
  'home_sub': {'en': 'How can I help you today?', 'hi': 'आज मैं आपकी कैसे मदद करूँ?'},
  'ask_anything': {'en': 'Ask me anything', 'hi': 'कुछ भी पूछें'},
  'tap_to_speak_or_type': {'en': 'Tap to speak · or type', 'hi': 'बोलने के लिए दबाएँ · या लिखें'},
  'learn_phone': {'en': 'Learn Phone', 'hi': 'फ़ोन सीखें'},
  'learn_phone_sub': {'en': '10 lessons', 'hi': '10 पाठ'},
  'scam_shield': {'en': 'Scam Shield', 'hi': 'धोखा कवच'},
  'scam_shield_sub': {'en': 'Check SMS', 'hi': 'SMS जाँचें'},
  'privacy': {'en': 'Privacy', 'hi': 'निजता'},
  'privacy_tile_sub': {'en': 'Hide OTPs', 'hi': 'OTP छिपाएँ'},
  'reminders': {'en': 'Reminders', 'hi': 'याद दिलाना'},
  'reminders_sub': {'en': 'Daily list', 'hi': 'रोज़ की सूची'},
  'sos_button': {'en': 'SOS – Emergency', 'hi': 'SOS – आपातकाल'},
  'settings': {'en': 'Settings', 'hi': 'सेटिंग्स'},

  // Chat
  'ask_sahayak': {'en': 'Ask Sahayak', 'hi': 'सहायक से पूछें'},
  'chat_greeting': {
    'en': 'Namaste! I am Sahayak. Ask me anything about your phone.',
    'hi': 'नमस्ते! मैं सहायक हूँ। अपने फ़ोन के बारे में कुछ भी पूछें।'
  },
  'try_asking': {'en': 'Try asking', 'hi': 'ऐसे पूछें'},
  'suggest_1': {'en': 'How do I make a video call?', 'hi': 'वीडियो कॉल कैसे करें?'},
  'suggest_2': {'en': 'How can I tell if a message is fake?', 'hi': 'कैसे पता करें कि मैसेज नकली है?'},
  'suggest_3': {'en': 'How do I make text bigger?', 'hi': 'फ़ोन में अक्षर बड़े कैसे करें?'},
  'type_here': {'en': 'Type here…', 'hi': 'यहाँ लिखें…'},
  'listening': {'en': 'Listening…', 'hi': 'सुन रहा हूँ…'},
  'tap_to_stop': {'en': 'Tap the button to stop', 'hi': 'रोकने के लिए बटन दबाएँ'},
  'thinking': {'en': 'Sahayak is thinking', 'hi': 'सहायक सोच रहा है'},
  'replay': {'en': 'Replay', 'hi': 'फिर सुनें'},
  'stop_speaking': {'en': 'Stop speaking', 'hi': 'बोलना रोकें'},
  'ai_note': {'en': 'Answers are from AI and may not be perfect.', 'hi': 'जवाब AI से हैं, हर बार सही हों ज़रूरी नहीं।'},
  'new_chat': {'en': 'New chat', 'hi': 'नई बातचीत'},
  'new_chat_confirm': {'en': 'Clear this conversation?', 'hi': 'यह बातचीत मिटाएँ?'},
  'clear': {'en': 'Clear', 'hi': 'मिटाएँ'},
  'try_again': {'en': 'Try again', 'hi': 'फिर से कोशिश करें'},
  'err_network': {'en': 'Cannot reach Sahayak. Please check your internet.', 'hi': 'सहायक तक पहुँच नहीं हो पा रही। कृपया इंटरनेट जाँचें।'},
  'err_timeout': {'en': 'Sahayak is taking too long. Please try again.', 'hi': 'सहायक को बहुत समय लग रहा है। कृपया फिर से कोशिश करें।'},
  'err_busy': {'en': 'Sahayak is busy right now. Please try again in a minute.', 'hi': 'सहायक अभी व्यस्त है। एक मिनट बाद फिर कोशिश करें।'},
  'err_server': {'en': 'Something went wrong. Please try again.', 'hi': 'कुछ गड़बड़ हो गई। कृपया फिर से कोशिश करें।'},
  'err_not_configured': {'en': 'The AI service is not set up on the server yet.', 'hi': 'सर्वर पर AI सेवा अभी चालू नहीं है।'},
  'err_no_speech': {'en': "I didn't hear anything. Tap the mic and speak.", 'hi': 'मुझे कुछ सुनाई नहीं दिया। माइक दबाकर बोलें।'},
  'err_mic_denied': {'en': 'Microphone permission is needed to speak. You can type instead.', 'hi': 'बोलने के लिए माइक की अनुमति चाहिए। आप लिखकर भी पूछ सकते हैं।'},
  'err_speech_unavailable': {'en': 'Voice input is not available on this phone. Please type.', 'hi': 'इस फ़ोन पर बोलकर पूछना उपलब्ध नहीं है। कृपया लिखें।'},

  // Tutorials
  'steps': {'en': 'steps', 'hi': 'कदम'},
  'step_x_of_y': {'en': 'Step {x} of {y}', 'hi': 'कदम {x} / {y}'},
  'names_may_differ': {'en': 'Names may look a little different on your phone.', 'hi': 'आपके फ़ोन पर नाम थोड़े अलग दिख सकते हैं।'},
  'finish': {'en': 'Finish', 'hi': 'पूरा करें'},
  'well_done': {'en': 'Well done!', 'hi': 'बहुत बढ़िया!'},
  'you_learned': {'en': 'You learned: {t}', 'hi': 'आपने सीखा: {t}'},
  'back_to_lessons': {'en': 'Back to lessons', 'hi': 'पाठों पर वापस'},
  'ask_a_question': {'en': 'Ask Sahayak a question', 'hi': 'सहायक से सवाल पूछें'},

  // Scam Shield
  'demo_scam_banner': {'en': 'DEMO · sample data, not real detection', 'hi': 'डेमो · नमूना जानकारी, असली जाँच नहीं'},
  'scam_title': {'en': 'Is this message safe?', 'hi': 'क्या यह मैसेज सुरक्षित है?'},
  'scam_sub': {'en': 'Paste or type a message you received.', 'hi': 'आया हुआ मैसेज यहाँ चिपकाएँ या लिखें।'},
  'paste': {'en': 'Paste', 'hi': 'चिपकाएँ'},
  'try_example': {'en': 'Try an example', 'hi': 'उदाहरण आज़माएँ'},
  'check_message': {'en': 'Check message', 'hi': 'मैसेज जाँचें'},
  'enter_message_first': {'en': 'Please type or choose a message first.', 'hi': 'पहले कोई मैसेज लिखें या चुनें।'},
  'result': {'en': 'Result', 'hi': 'नतीजा'},
  'unsafe': {'en': 'Unsafe', 'hi': 'असुरक्षित'},
  'likely_scam': {'en': 'Likely scam', 'hi': 'शायद धोखा'},
  'safe': {'en': 'Looks safe', 'hi': 'सुरक्षित लगता है'},
  'no_warning_signs': {'en': 'No common warning signs found', 'hi': 'कोई आम चेतावनी संकेत नहीं मिला'},
  'why': {'en': 'Why:', 'hi': 'क्यों:'},
  'warning_signs': {'en': 'Warning signs', 'hi': 'चेतावनी संकेत'},
  'what_to_do': {'en': 'What to do', 'hi': 'क्या करें'},
  'helpline': {'en': 'Helpline 1930', 'hi': 'हेल्पलाइन 1930'},
  'demo_result_note': {'en': 'This check looks for common warning signs. It may not catch every scam.', 'hi': 'यह जाँच आम चेतावनी संकेत देखती है। हो सकता है हर धोखा पकड़ में न आए।'},
  'check_another': {'en': 'Check another message', 'hi': 'दूसरा मैसेज जाँचें'},
  'safe_tip': {
    'en': 'Still be careful: never share OTP or PIN, and call the sender on a number you know if unsure.',
    'hi': 'फिर भी सावधान रहें: OTP या PIN कभी न बताएँ, शक हो तो जाने-पहचाने नंबर पर फ़ोन करें।'
  },

  // Privacy
  'demo_examples_banner': {'en': 'DEMO · examples only', 'hi': 'डेमो · केवल उदाहरण'},
  'privacy_title': {'en': 'Keep your secrets safe', 'hi': 'अपनी गुप्त बातें सुरक्षित रखें'},
  'privacy_sub': {
    'en': 'OTPs and phone numbers are like house keys. Sahayak hides them before sending text to AI.',
    'hi': 'OTP और फ़ोन नंबर घर की चाबी जैसे हैं। सहायक AI को भेजने से पहले इन्हें छिपा देता है।'
  },
  'before': {'en': 'BEFORE', 'hi': 'पहले'},
  'after': {'en': 'AFTER', 'hi': 'बाद में'},
  'show_protected': {'en': 'Show protected', 'hi': 'सुरक्षित रूप दिखाएँ'},
  'golden_rules': {'en': 'Golden rules', 'hi': 'सुनहरे नियम'},
  'rule_1': {'en': 'Never share your OTP.', 'hi': 'अपना OTP कभी न बताएँ।'},
  'rule_2': {'en': 'Your bank never asks for your PIN.', 'hi': 'बैंक कभी आपका PIN नहीं माँगता।'},
  'rule_3': {'en': 'Never read an OTP to a caller.', 'hi': 'फ़ोन करने वाले को OTP कभी न पढ़कर सुनाएँ।'},

  // Reminders
  'demo_reminders_banner': {'en': 'DEMO · reminders will not ring', 'hi': 'डेमो · रिमाइंडर बजेंगे नहीं'},
  'demo_session_banner': {'en': 'DEMO · saved for this session only', 'hi': 'डेमो · केवल अभी के लिए सहेजा'},
  'medicine': {'en': 'Medicine', 'hi': 'दवा'},
  'bills': {'en': 'Bills', 'hi': 'बिल'},
  'today': {'en': 'Today', 'hi': 'आज'},
  'upcoming_bills': {'en': 'Upcoming bills', 'hi': 'आने वाले बिल'},
  'add_medicine': {'en': '+ Add medicine', 'hi': '+ दवा जोड़ें'},
  'add_bill': {'en': '+ Add bill', 'hi': '+ बिल जोड़ें'},
  'medicine_name': {'en': 'Medicine name', 'hi': 'दवा का नाम'},
  'how_many': {'en': 'How many?', 'hi': 'कितनी?'},
  'time': {'en': 'Time', 'hi': 'समय'},
  'days': {'en': 'Days', 'hi': 'दिन'},
  'every_day': {'en': 'Every day', 'hi': 'हर दिन'},
  'some_days': {'en': 'Some days', 'hi': 'कुछ दिन'},
  'bill_type': {'en': 'Bill type', 'hi': 'बिल का प्रकार'},
  'amount': {'en': 'Amount (₹)', 'hi': 'राशि (₹)'},
  'due_date': {'en': 'Due date', 'hi': 'आख़िरी तारीख़'},
  'bill_electricity': {'en': 'Electricity', 'hi': 'बिजली'},
  'bill_water': {'en': 'Water', 'hi': 'पानी'},
  'bill_phone': {'en': 'Phone', 'hi': 'फ़ोन'},
  'bill_gas': {'en': 'Gas', 'hi': 'गैस'},
  'bill_other': {'en': 'Other', 'hi': 'अन्य'},
  'tablet': {'en': 'tablet', 'hi': 'गोली'},
  'save_reminder':{'en': 'Save reminder', 'hi': 'रिमाइंडर सहेजें'},
  'saved_demo': {'en': 'Saved for this demo only', 'hi': 'केवल इस डेमो के लिए सहेजा गया'},
  'fill_name': {'en': 'Please enter a name.', 'hi': 'कृपया नाम लिखें।'},
  'fill_amount': {'en': 'Please enter the amount.', 'hi': 'कृपया राशि लिखें।'},
  'status_taken': {'en': 'Taken', 'hi': 'ले ली'},
  'status_missed': {'en': 'Missed', 'hi': 'छूट गई'},
  'status_upcoming': {'en': 'Upcoming', 'hi': 'आने वाली'},
  'status_paid': {'en': 'Paid', 'hi': 'भर दिया'},
  'status_pending': {'en': 'Pending', 'hi': 'बाकी'},
  'mark_taken': {'en': 'Mark as taken', 'hi': 'ले ली — चिह्नित करें'},
  'mark_paid': {'en': 'Mark as paid', 'hi': 'भर दिया — चिह्नित करें'},
  'delete': {'en': 'Delete', 'hi': 'हटाएँ'},
  'delete_confirm': {'en': 'Delete this reminder?', 'hi': 'यह रिमाइंडर हटाएँ?'},
  'reminder_detail_note': {
    'en': 'In the full app, Sahayak would speak this reminder aloud at the set time.',
    'hi': 'पूरे ऐप में, सहायक तय समय पर यह रिमाइंडर बोलकर सुनाएगा।'
  },
  'due': {'en': 'Due', 'hi': 'तारीख़'},
  'repeat': {'en': 'Repeat', 'hi': 'दोहराना'},

  // SOS
  'emergency_sos': {'en': 'Emergency SOS', 'hi': 'आपातकालीन SOS'},
  'demo_sos_banner': {'en': 'DEMO · no SMS, no location shared', 'hi': 'डेमो · कोई SMS या लोकेशन नहीं भेजी जाती'},
  'hold_2s': {'en': 'Press and hold for 2 seconds', 'hi': '2 सेकंड तक दबाकर रखें'},
  'hold_longer': {'en': 'Hold a little longer', 'hi': 'थोड़ा और देर दबाएँ'},
  'will_alert': {'en': 'Will alert', 'hi': 'इन्हें सूचना जाएगी'},
  'sample_location': {'en': 'Sample location', 'hi': 'नमूना लोकेशन'},
  'message_preview': {'en': 'Message', 'hi': 'मैसेज'},
  'sos_message': {'en': '“I need help. My location: [map link]. — Sent by SAHAYAK”', 'hi': '“मुझे मदद चाहिए। मेरी लोकेशन: [मैप लिंक]। — SAHAYAK द्वारा भेजा गया”'},
  'demo_nothing_sent': {'en': 'DEMO · nothing was sent', 'hi': 'डेमो · कुछ भी नहीं भेजा गया'},
  'demo_complete': {'en': 'SOS test complete', 'hi': 'SOS जाँच पूरी हुई'},
  'would_be_sent': {'en': 'In the real app, your message would be sent to:', 'hi': 'असली ऐप में आपका मैसेज इन्हें भेजा जाता:'},
  'no_message_sent': {'en': 'No message was actually sent.', 'hi': 'असल में कोई मैसेज नहीं भेजा गया।'},

  // Settings
  'language': {'en': 'Language · भाषा', 'hi': 'भाषा · Language'},
  'text_size': {'en': 'Text size', 'hi': 'अक्षरों का आकार'},
  'text_preview': {'en': 'This is how text will look.', 'hi': 'अक्षर ऐसे दिखेंगे।'},
  'speech_speed': {'en': 'Speech speed', 'hi': 'बोलने की गति'},
  'slow': {'en': 'Slow', 'hi': 'धीमी'},
  'normal': {'en': 'Normal', 'hi': 'सामान्य'},
  'test_voice': {'en': 'Test voice', 'hi': 'आवाज़ जाँचें'},
  'test_voice_text': {'en': 'Hello, I am Sahayak, your phone helper.', 'hi': 'नमस्ते, मैं सहायक हूँ, आपका फ़ोन सहायक।'},
  'server_address': {'en': 'Server address', 'hi': 'सर्वर पता'},
  'server_help': {'en': 'For the team: the computer running the SAHAYAK backend.', 'hi': 'टीम के लिए: वह कंप्यूटर जिस पर SAHAYAK बैकएंड चल रहा है।'},
  'test_connection': {'en': 'Save & test', 'hi': 'सहेजें और जाँचें'},
  'connected': {'en': 'Connected', 'hi': 'जुड़ गया'},
  'not_reachable': {'en': 'Not reachable', 'hi': 'नहीं जुड़ा'},
  'checking': {'en': 'Checking…', 'hi': 'जाँच रहे हैं…'},
  'about': {'en': 'About SAHAYAK & demos', 'hi': 'SAHAYAK और डेमो के बारे में'},
  'about_body': {
    'en': 'SAHAYAK is a college mini project (BMSIT&M, CSE, 2026-27) that helps elderly people use smartphones.',
    'hi': 'SAHAYAK एक कॉलेज मिनी प्रोजेक्ट (BMSIT&M, CSE, 2026-27) है जो बुज़ुर्गों को स्मार्टफ़ोन चलाने में मदद करता है।'
  },
  'real_features': {'en': 'Working features', 'hi': 'चालू सुविधाएँ'},
  'demo_features': {'en': 'Demonstrations (sample data)', 'hi': 'डेमो (नमूना जानकारी)'},
  'ai_disclaimer': {
    'en': 'AI answers come from Google Gemini through the SAHAYAK server. They may sometimes be wrong. Never share OTPs or passwords in chat.',
    'hi': 'AI जवाब SAHAYAK सर्वर के ज़रिए Google Gemini से आते हैं। ये कभी-कभी गलत हो सकते हैं। चैट में OTP या पासवर्ड कभी न लिखें।'
  },
};

/// Look up a UI string in the current language: `context.tr('next')`.
extension Tr on BuildContext {
  String tr(String key, [Map<String, String> args = const {}]) {
    final lang = watch<SettingsProvider>().language;
    return trIn(lang, key, args);
  }

  /// Same, but without rebuilding on language change (for callbacks).
  String trNow(String key, [Map<String, String> args = const {}]) {
    final lang = read<SettingsProvider>().language;
    return trIn(lang, key, args);
  }
}

String trIn(String lang, String key, [Map<String, String> args = const {}]) {
  var text = _strings[key]?[lang] ?? _strings[key]?['en'] ?? key;
  args.forEach((k, v) => text = text.replaceAll('{$k}', v));
  return text;
}

/// Pick between an English and Hindi value stored in content data.
extension Bilingual on Map<String, dynamic> {
  String inLang(String lang) => (this[lang] ?? this['en'] ?? '').toString();
}
