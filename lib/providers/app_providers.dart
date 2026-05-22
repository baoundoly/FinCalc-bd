import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final themeModeProvider = StateNotifierProvider<ThemeModeController, ThemeMode>((ref) => ThemeModeController());
final languageProvider = StateNotifierProvider<LanguageController, String>((ref) => LanguageController());
final currencyProvider = StateNotifierProvider<CurrencyController, String>((ref) => CurrencyController());
final pinEnabledProvider = StateNotifierProvider<PinController, bool>((ref) => PinController());
final recentModulesProvider = StateProvider<List<String>>((ref) => []);
final favoriteModulesProvider = StateProvider<Set<String>>((ref) => {});

class ThemeModeController extends StateNotifier<ThemeMode> {
  ThemeModeController() : super(ThemeMode.system) {
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final v = p.getString('theme_mode') ?? 'system';
    state = ThemeMode.values.firstWhere((e) => e.name == v, orElse: () => ThemeMode.system);
  }

  Future<void> set(ThemeMode mode) async {
    state = mode;
    final p = await SharedPreferences.getInstance();
    await p.setString('theme_mode', mode.name);
  }
}

class LanguageController extends StateNotifier<String> {
  LanguageController() : super('en') {
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    state = p.getString('lang') ?? 'en';
  }

  Future<void> set(String v) async {
    state = v;
    final p = await SharedPreferences.getInstance();
    await p.setString('lang', v);
  }
}

class CurrencyController extends StateNotifier<String> {
  CurrencyController() : super('BDT') {
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    state = p.getString('currency') ?? 'BDT';
  }

  Future<void> set(String v) async {
    state = v;
    final p = await SharedPreferences.getInstance();
    await p.setString('currency', v);
  }
}

class PinController extends StateNotifier<bool> {
  PinController() : super(false) {
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    state = p.getBool('pin_enabled') ?? false;
  }

  Future<void> set(bool v) async {
    state = v;
    final p = await SharedPreferences.getInstance();
    await p.setBool('pin_enabled', v);
  }
}
