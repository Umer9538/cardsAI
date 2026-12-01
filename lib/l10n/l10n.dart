import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../core/models/nutrition_format.dart';
import 'content.dart';
import 'gen/app_localizations.dart';

export 'content.dart';
export 'gen/app_localizations.dart';

/// The app's delegates: the generated ones, plus one that tells the
/// context-free formatters which language is on screen. Use this, not
/// `AppLocalizations.localizationsDelegates`, or "kcal" stays English.
const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates = [
  ...AppLocalizations.localizationsDelegates,
  _FormatLanguageDelegate(),
];

/// What [_FormatLanguageDelegate] loads. Nothing reads it; a delegate has to
/// produce a non-null value of its own type or `Localizations` refuses it.
class FormatLanguage {
  const FormatLanguage(this.code);
  final String code;
}

class _FormatLanguageDelegate extends LocalizationsDelegate<FormatLanguage> {
  const _FormatLanguageDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<FormatLanguage> load(Locale locale) {
    NutritionFormat.language = locale.languageCode;
    ContentText.language = locale.languageCode;
    return SynchronousFuture(FormatLanguage(locale.languageCode));
  }

  @override
  bool shouldReload(_FormatLanguageDelegate old) => false;
}

/// Urdu and Arabic, alongside English.
///
/// The audience this app is built for reads Urdu (Pakistan, about 70 million
/// first- and second-language readers) and Arabic (the Gulf); an English-only
/// app is one more reason to close it during onboarding, the highest
/// drop-off surface there is. Strings live in `lib/l10n/parts/<feature>.json`
/// with all three languages side by side — see `tool/merge_l10n.py`.
///
/// **Layout stays where the artboard put it.** Every screen is a
/// [DesignCanvas] of `Positioned` children at Figma coordinates, which do not
/// mirror; only text alignment and the order inside rows follow the reading
/// direction. Mirroring the geometry would mean a second artboard per screen.
///
/// Food names do not translate: they come from USDA, Open Food Facts and the
/// model, all in English, and the picker says so.
extension L10nContext on BuildContext {
  /// The strings for this context's locale. English where no localisations
  /// are installed — a widget test that pumps a bare `MaterialApp` — rather
  /// than a null that would fail the whole tree.
  AppLocalizations get l10n =>
      Localizations.of<AppLocalizations>(this, AppLocalizations) ??
      lookupAppLocalizations(const Locale('en'));
}

/// The languages offered, in the picker's order. `null` follows the phone.
enum AppLanguage {
  system(null),
  english('en'),
  urdu('ur'),
  arabic('ar');

  const AppLanguage(this.code);
  final String? code;

  Locale? get locale => code == null ? null : Locale(code!);

  static AppLanguage parse(String? stored) => AppLanguage.values.firstWhere(
    (l) => l.name == stored,
    orElse: () => AppLanguage.system,
  );

  String label(AppLocalizations l10n) => switch (this) {
    AppLanguage.system => l10n.languageSystem,
    AppLanguage.english => l10n.languageEnglish,
    AppLanguage.urdu => l10n.languageUrdu,
    AppLanguage.arabic => l10n.languageArabic,
  };
}
