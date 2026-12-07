import 'package:material_ui/material_ui.dart';

/// Maps icon keys used in tutorials.json to Material icons.
const Map<String, IconData> tutorialIcons = {
  'add': Icons.person_add_alt_1_rounded,
  'app': Icons.apps_rounded,
  'block': Icons.block_rounded,
  'camera': Icons.photo_camera_outlined,
  'chat': Icons.chat_bubble_outline_rounded,
  'contact': Icons.contact_phone_outlined,
  'data': Icons.swap_vert_rounded,
  'display': Icons.brightness_6_outlined,
  'done': Icons.check_circle_outline_rounded,
  'end': Icons.call_end_rounded,
  'gallery': Icons.photo_library_outlined,
  'hotspot': Icons.wifi_tethering_rounded,
  'list': Icons.format_list_bulleted_rounded,
  'lock': Icons.lock_outline_rounded,
  'mic': Icons.mic_none_rounded,
  'money': Icons.currency_rupee_rounded,
  'phone': Icons.dialpad_rounded,
  'qr': Icons.qr_code_scanner_rounded,
  'recharge': Icons.mobile_friendly_rounded,
  'send': Icons.send_rounded,
  'settings': Icons.settings_outlined,
  'share': Icons.share_outlined,
  'slider': Icons.linear_scale_rounded,
  'talk': Icons.record_voice_over_outlined,
  'text': Icons.format_size_rounded,
  'toggle': Icons.toggle_on_outlined,
  'touch': Icons.touch_app_outlined,
  'type': Icons.keyboard_outlined,
  'video': Icons.videocam_outlined,
  'wait': Icons.hourglass_empty_rounded,
  'wifi': Icons.wifi_rounded,
};

IconData tutorialIcon(String key) => tutorialIcons[key] ?? Icons.touch_app_outlined;
