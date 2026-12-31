import 'package:flutter/material.dart';

/// Arabic, Urdu, and Persian are written right-to-left.
bool isRtlLanguage(String languageCode) {
  final code = languageCode.trim().toLowerCase();
  return code == 'ar' || code == 'ur' || code == 'fa';
}

TextDirection textDirectionForLanguage(String languageCode) {
  return isRtlLanguage(languageCode) ? TextDirection.rtl : TextDirection.ltr;
}
