/// A prepared, bilingual smartphone lesson (loaded from assets/data/tutorials.json).
class Tutorial {
  final String id;
  final String icon; // key into tutorialIcons (screens/tutorials)
  final Map<String, dynamic> title; // {'en': ..., 'hi': ...}
  final List<TutorialStep> steps;

  Tutorial({required this.id, required this.icon, required this.title, required this.steps});

  factory Tutorial.fromJson(Map<String, dynamic> json) => Tutorial(
        id: json['id'] as String,
        icon: json['icon'] as String,
        title: Map<String, dynamic>.from(json['title'] as Map),
        steps: (json['steps'] as List).map((s) => TutorialStep.fromJson(Map<String, dynamic>.from(s as Map))).toList(),
      );
}

class TutorialStep {
  final String icon;
  final Map<String, dynamic> text;
  final Map<String, dynamic>? tip; // friendly hint
  final Map<String, dynamic>? warning; // safety warning (e.g. never share PIN)

  TutorialStep({required this.icon, required this.text, this.tip, this.warning});

  factory TutorialStep.fromJson(Map<String, dynamic> json) => TutorialStep(
        icon: json['icon'] as String? ?? 'touch',
        text: Map<String, dynamic>.from(json['text'] as Map),
        tip: json['tip'] == null ? null : Map<String, dynamic>.from(json['tip'] as Map),
        warning: json['warning'] == null ? null : Map<String, dynamic>.from(json['warning'] as Map),
      );
}
