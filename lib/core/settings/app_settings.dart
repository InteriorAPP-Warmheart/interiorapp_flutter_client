import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 화면 모드. 기기 설정을 따르거나 직접 고른다.
enum AppThemeChoice {
  system('기기 설정과 같게', '기기가 어두운 화면이면 앱도 어둡게 보여요'),
  light('밝은 화면', '흰 바탕에 어두운 글자'),
  dark('어두운 화면', '어두운 바탕에 밝은 글자');

  const AppThemeChoice(this.label, this.description);

  final String label;
  final String description;

  ThemeMode get themeMode => switch (this) {
    AppThemeChoice.system => ThemeMode.system,
    AppThemeChoice.light => ThemeMode.light,
    AppThemeChoice.dark => ThemeMode.dark,
  };
}

/// 앱 글자 크기. 기기 글자 크기에 이 배율을 더 곱한다.
enum AppTextSize {
  standard('기본', 1.0),
  large('크게', 1.15),
  extraLarge('아주 크게', 1.3);

  const AppTextSize(this.label, this.factor);

  final String label;
  final double factor;
}

class AppSettings {
  const AppSettings({
    this.theme = AppThemeChoice.system,
    this.textSize = AppTextSize.standard,
  });

  final AppThemeChoice theme;
  final AppTextSize textSize;

  AppSettings copyWith({AppThemeChoice? theme, AppTextSize? textSize}) {
    return AppSettings(
      theme: theme ?? this.theme,
      textSize: textSize ?? this.textSize,
    );
  }
}

/// 앱 설정을 기기에 남기고 읽는다.
abstract final class AppSettingsStore {
  static const String _themeKey = 'app_settings.theme';
  static const String _textSizeKey = 'app_settings.text_size';

  /// 저장된 값이 없거나 읽지 못하면 기본값을 준다.
  static Future<AppSettings> load() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      return AppSettings(
        theme: _byName(
          AppThemeChoice.values,
          prefs.getString(_themeKey),
          AppThemeChoice.system,
        ),
        textSize: _byName(
          AppTextSize.values,
          prefs.getString(_textSizeKey),
          AppTextSize.standard,
        ),
      );
    } catch (_) {
      return const AppSettings();
    }
  }

  static Future<void> save(AppSettings settings) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themeKey, settings.theme.name);
      await prefs.setString(_textSizeKey, settings.textSize.name);
    } catch (_) {
      // 저장하지 못해도 이번 실행에서는 고른 값으로 보여 준다.
    }
  }

  static T _byName<T extends Enum>(List<T> values, String? name, T fallback) {
    for (final T value in values) {
      if (value.name == name) return value;
    }
    return fallback;
  }
}

/// 앱을 띄우기 전에 읽어 둔 설정. `main`에서 덮어쓴다.
/// 첫 화면이 밝게 떴다가 어둡게 바뀌는 깜빡임을 막는다.
final Provider<AppSettings> initialAppSettingsProvider = Provider<AppSettings>(
  (Ref ref) => const AppSettings(),
);

final NotifierProvider<AppSettingsNotifier, AppSettings> appSettingsProvider =
    NotifierProvider<AppSettingsNotifier, AppSettings>(AppSettingsNotifier.new);

class AppSettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.read(initialAppSettingsProvider);

  void setTheme(AppThemeChoice theme) {
    if (state.theme == theme) return;
    state = state.copyWith(theme: theme);
    AppSettingsStore.save(state);
  }

  void setTextSize(AppTextSize textSize) {
    if (state.textSize == textSize) return;
    state = state.copyWith(textSize: textSize);
    AppSettingsStore.save(state);
  }
}
