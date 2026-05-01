import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'language_state.dart';

class LanguageCubit extends Cubit<LanguageState> {
  static const String _langKey = 'language_code';

  LanguageCubit() : super(const LanguageState(Locale('ar'))) {
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_langKey);
    if (code != null) {
      emit(LanguageState(Locale(code)));
    }
  }

  Future<void> changeLanguage(String code) async {
    emit(LanguageState(Locale(code)));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_langKey, code);
  }
}
