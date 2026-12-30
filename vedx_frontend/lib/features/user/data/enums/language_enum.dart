import 'package:flutter/material.dart';

enum Language {
  hindi(value: "hindi", label: "Hindi", icon: Icons.language),
  english(value: "english", label: "English", icon: Icons.language),
  bhojpuri(value: "bhojpuri", label: "Bhojpuri", icon: Icons.language),
  maithili(value: "maithili", label: "Maithili", icon: Icons.language),
  magahi(value: "magahi", label: "Magahi", icon: Icons.language),
  urdu(value: "urdu", label: "Urdu", icon: Icons.language),
  tamil(value: "tamil", label: "Tamil", icon: Icons.language),
  telugu(value: "telugu", label: "Telugu", icon: Icons.language),
  kannada(value: "kannada", label: "Kannada", icon: Icons.language),
  malayalam(value: "malayalam", label: "Malayalam", icon: Icons.language),
  punjabi(value: "punjabi", label: "Punjabi", icon: Icons.language),
  gujarati(value: "gujarati", label: "Gujarati", icon: Icons.language),
  marathi(value: "marathi", label: "Marathi", icon: Icons.language),
  bengali(value: "bengali", label: "Bengali", icon: Icons.language),
  odia(value: "odia", label: "Odia", icon: Icons.language),
  assamese(value: "assamese", label: "Assamese", icon: Icons.language),
  kashmiri(value: "kashmiri", label: "Kashmiri", icon: Icons.language),
  sanskrit(value: "sanskrit", label: "Sanskrit", icon: Icons.language),
  pali(value: "pali", label: "Pali", icon: Icons.language),
  prakrit(value: "prakrit", label: "Prakrit", icon: Icons.language),
  arabic(value: "arabic", label: "Arabic", icon: Icons.language),
  persian(value: "persian", label: "Persian", icon: Icons.language),
  turkish(value: "turkish", label: "Turkish", icon: Icons.language),
  french(value: "french", label: "French", icon: Icons.language),
  german(value: "german", label: "German", icon: Icons.language),
  spanish(value: "spanish", label: "Spanish", icon: Icons.language),
  russian(value: "russian", label: "Russian", icon: Icons.language),
  chinese(value: "chinese", label: "Chinese", icon: Icons.language),
  japanese(value: "japanese", label: "Japanese", icon: Icons.language),
  korean(value: "korean", label: "Korean", icon: Icons.language),
  italian(value: "italian", label: "Italian", icon: Icons.language),
  portuguese(value: "portuguese", label: "Portuguese", icon: Icons.language),
  dutch(value: "dutch", label: "Dutch", icon: Icons.language),
  greek(value: "greek", label: "Greek", icon: Icons.language),
  hebrew(value: "hebrew", label: "Hebrew", icon: Icons.language),
  latin(value: "latin", label: "Latin", icon: Icons.language),
  swedish(value: "swedish", label: "Swedish", icon: Icons.language),
  norwegian(value: "norwegian", label: "Norwegian", icon: Icons.language),
  danish(value: "danish", label: "Danish", icon: Icons.language),
  finnish(value: "finnish", label: "Finnish", icon: Icons.language),
  polish(value: "polish", label: "Polish", icon: Icons.language),
  czech(value: "czech", label: "Czech", icon: Icons.language),
  hungarian(value: "hungarian", label: "Hungarian", icon: Icons.language),
  romanian(value: "romanian", label: "Romanian", icon: Icons.language),
  ukrainian(value: "ukrainian", label: "Ukrainian", icon: Icons.language),
  bulgarian(value: "bulgarian", label: "Bulgarian", icon: Icons.language),
  serbian(value: "serbian", label: "Serbian", icon: Icons.language),
  croatian(value: "croatian", label: "Croatian", icon: Icons.language),
  slovak(value: "slovak", label: "Slovak", icon: Icons.language),
  slovenian(value: "slovenian", label: "Slovenian", icon: Icons.language),
  lithuanian(value: "lithuanian", label: "Lithuanian", icon: Icons.language),
  latvian(value: "latvian", label: "Latvian", icon: Icons.language),
  estonian(value: "estonian", label: "Estonian", icon: Icons.language),
  icelandic(value: "icelandic", label: "Icelandic", icon: Icons.language),
  welsh(value: "welsh", label: "Welsh", icon: Icons.language),
  irish(value: "irish", label: "Irish", icon: Icons.language),
  scottishGaelic(
    value: "scottish_gaelic",
    label: "Scottish Gaelic",
    icon: Icons.language,
  );

  final String value;
  final String label;
  final IconData icon;

  const Language({
    required this.value,
    required this.label,
    required this.icon,
  });

  static Language fromValue(String? v) {
    return Language.values.firstWhere(
      (e) => e.value == v || e.name.toLowerCase() == v?.toLowerCase(),
      orElse: () => Language.english,
    );
  }
}
