import 'package:flutter/material.dart';

enum AppLanguage { tr, en }

class LanguageController extends ChangeNotifier {
  AppLanguage _language = AppLanguage.tr;

  AppLanguage get language => _language;

  bool get isEnglish => _language == AppLanguage.en;

  void toggle() {
    _language =
    _language == AppLanguage.tr ? AppLanguage.en : AppLanguage.tr;
    notifyListeners();
  }
}
