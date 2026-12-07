/// ===================================================================
/// DEMONSTRATION DATA ONLY.
/// Everything in this file is sample content used by the demo screens
/// (Scam Shield, Privacy, Reminders, SOS). It is NOT real detection,
/// real reminders, real contacts or a real location.
/// ===================================================================
library;

typedef Bi = Map<String, String>; // {'en': ..., 'hi': ...}

// ---------------------------------------------------------------- Scam Shield

class ScamSample {
  final Bi label;
  final String text;
  const ScamSample(this.label, this.text);
}

const scamSamples = [
  ScamSample({'en': 'KYC update', 'hi': 'KYC अपडेट'},
      'Dear customer, your SBI KYC has expired. Your account will be blocked today. Update now: bit.ly/kyc-upd8'),
  ScamSample({'en': 'Electricity bill', 'hi': 'बिजली बिल'},
      'Dear consumer, your electricity power will be disconnected tonight at 9.30 pm because your previous month bill was not updated. Please immediately call our officer 98XXXXXX21.'),
  ScamSample({'en': 'Digital arrest', 'hi': 'डिजिटल अरेस्ट'},
      'This is CBI officer. A parcel with drugs in your name was seized. You are under digital arrest. Do not tell anyone. Pay security deposit now to avoid jail.'),
  ScamSample({'en': 'Bank message', 'hi': 'बैंक मैसेज'},
      'Rs.2,500.00 credited to your A/c XX4567 on 05-12-26 by UPI. Available balance Rs.18,240.50. - Your Bank'),
];

/// One warning-sign rule: if any keyword appears, the sign is shown.
class ScamRule {
  final List<String> keywords;
  final Bi sign; // short chip text
  final Bi reason; // one-sentence explanation
  const ScamRule(this.keywords, this.sign, this.reason);
}

/// Small, visible keyword list used ONLY to illustrate the idea of an explainable check.
const scamRules = [
  ScamRule(['digital arrest', 'cbi', 'police', 'customs', 'parcel', 'jail', 'डिजिटल अरेस्ट', 'पुलिस'],
      {'en': 'Fake police / arrest threat', 'hi': 'नकली पुलिस / गिरफ़्तारी की धमकी'},
      {'en': 'Police and CBI never arrest anyone over a phone call or ask for money to avoid jail.', 'hi': 'पुलिस या CBI कभी फ़ोन पर गिरफ़्तार नहीं करती और जेल से बचाने के लिए पैसे नहीं माँगती।'}),
  ScamRule(['kyc', 'केवाईसी'],
      {'en': 'Asks for KYC', 'hi': 'KYC माँग रहा है'},
      {'en': 'Banks never ask you to update KYC through a link or a phone call.', 'hi': 'बैंक कभी लिंक या फ़ोन कॉल से KYC अपडेट करने को नहीं कहता।'}),
  ScamRule(['disconnect', 'electricity', 'power will', 'बिजली'],
      {'en': 'Threat to cut electricity', 'hi': 'बिजली काटने की धमकी'},
      {'en': 'Electricity boards do not send threats from personal numbers asking you to call an officer.', 'hi': 'बिजली विभाग निजी नंबर से धमकी भरे मैसेज नहीं भेजता।'}),
  ScamRule(['bit.ly', 'http', 'www.', 'click', 'link', 'लिंक'],
      {'en': 'Unknown link', 'hi': 'अनजान लिंक'},
      {'en': 'The message wants you to open a link, which can steal your details.', 'hi': 'मैसेज आपसे लिंक खुलवाना चाहता है, जिससे आपकी जानकारी चोरी हो सकती है।'}),
  ScamRule(['blocked', 'today', 'immediately', 'urgent', 'tonight', 'now', 'तुरंत', 'आज'],
      {'en': 'Creates urgency', 'hi': 'जल्दबाज़ी करवा रहा है'},
      {'en': 'Scammers rush you so you do not stop and think.', 'hi': 'धोखेबाज़ जल्दबाज़ी करवाते हैं ताकि आप सोच न सकें।'}),
  ScamRule(['otp', 'pin', 'password', 'cvv', 'ओटीपी'],
      {'en': 'Asks for OTP / PIN', 'hi': 'OTP / PIN माँग रहा है'},
      {'en': 'No genuine company ever asks for your OTP or PIN.', 'hi': 'कोई भी असली कंपनी आपका OTP या PIN नहीं माँगती।'}),
  ScamRule(['prize', 'lottery', 'won', 'winner', 'reward', 'इनाम', 'लॉटरी'],
      {'en': 'Prize or lottery', 'hi': 'इनाम या लॉटरी'},
      {'en': 'You cannot win a lottery you never entered.', 'hi': 'जिस लॉटरी में आपने भाग नहीं लिया, उसे आप जीत नहीं सकते।'}),
  ScamRule(['pay', 'deposit', 'transfer', 'fee', 'पैसे', 'भुगतान'],
      {'en': 'Asks for payment', 'hi': 'पैसे माँग रहा है'},
      {'en': 'The message asks you to pay money to avoid trouble.', 'hi': 'मैसेज परेशानी से बचने के लिए पैसे माँग रहा है।'}),
];

class ScamDemoResult {
  final bool unsafe;
  final List<ScamRule> matched;
  const ScamDemoResult(this.unsafe, this.matched);
}

/// Illustrative check: 2+ warning signs, or a single strong sign (arrest/KYC/OTP) → "Unsafe".
ScamDemoResult demoCheckMessage(String message) {
  final text = message.toLowerCase();
  final matched = scamRules.where((r) => r.keywords.any((k) => text.contains(k))).toList();
  final strong = matched.any((r) => r == scamRules[0] || r == scamRules[1] || r == scamRules[5]);
  return ScamDemoResult(matched.length >= 2 || strong, matched);
}

const scamTips = [
  {'en': 'Do not click the link or call back the number.', 'hi': 'लिंक न खोलें और उस नंबर पर वापस फ़ोन न करें।'},
  {'en': 'Never share OTP, PIN or bank details.', 'hi': 'OTP, PIN या बैंक जानकारी कभी न बताएँ।'},
  {'en': 'Call your bank or office on the number you already know.', 'hi': 'अपने बैंक या दफ़्तर को उसी नंबर पर फ़ोन करें जो आपको पहले से पता है।'},
];

// ---------------------------------------------------------------- Privacy

class MaskExample {
  final String before;
  final String after;
  final List<String> maskedParts; // highlighted in the "after" text
  const MaskExample(this.before, this.after, this.maskedParts);
}

const maskExamples = [
  MaskExample('Your OTP is 482913. Call 9876543210.', 'Your OTP is ●●●●●●. Call 98XXXXXX10.', ['●●●●●●', '98XXXXXX10']),
  MaskExample('Send money to account 123456789012, IFSC SBIN0001234.', 'Send money to account XXXXXXXX9012, IFSC SBIN0001234.', ['XXXXXXXX9012']),
  MaskExample('मेरा नंबर 9123456780 है, OTP 7391 आया है।', 'मेरा नंबर 91XXXXXX80 है, OTP ●●●● आया है।', ['91XXXXXX80', '●●●●']),
];

// ---------------------------------------------------------------- SOS

class DemoContact {
  final String name;
  final Bi relation;
  final String maskedNumber;
  const DemoContact(this.name, this.relation, this.maskedNumber);
}

const demoContacts = [
  DemoContact('Rahul', {'en': 'Son', 'hi': 'बेटा'}, '98XXXX4210'),
  DemoContact('Priya', {'en': 'Daughter', 'hi': 'बेटी'}, '97XXXX1185'),
];

const demoLocation = {'en': 'MG Road, Bengaluru', 'hi': 'एमजी रोड, बेंगलुरु'};
