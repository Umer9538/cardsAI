import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../features/settings/presentation/legal_content.dart';

/// The two ways out of the app that people complain loudest about not
/// having: the store's own subscription page, and a person to write to.
///
/// Billing is the biggest cluster of one-star reviews in this category —
/// trials that turn into annual charges, cancellations that do not work,
/// refunds bounced between the app and the store, support that is a bot or
/// nothing. An app cannot cancel a store subscription itself; the honest
/// version of a Cancel button is one that opens the page where the person
/// can, and an email address that reaches someone.
abstract final class StoreLinks {
  static const String androidPackage = 'com.carbsai.app';

  /// The store page that lists this account's subscriptions, where they are
  /// cancelled or changed. Apple's is one page for every app; Google's
  /// filters to this package.
  static Uri manageSubscriptions(TargetPlatform platform) =>
      platform == TargetPlatform.iOS
      ? Uri.parse('https://apps.apple.com/account/subscriptions')
      : Uri.parse(
          'https://play.google.com/store/account/subscriptions'
          '?package=$androidPackage',
        );

  /// A pre-addressed email to support. [subject] names what it is about so
  /// the first reply does not have to ask.
  static Uri supportEmail({String subject = 'Carbs AI support'}) => Uri(
    scheme: 'mailto',
    path: LegalOperator.email,
    query: 'subject=${Uri.encodeComponent(subject)}',
  );

  /// Opens [uri] outside the app. False when nothing on the phone could
  /// open it, so the caller can show the address instead.
  static Future<bool> open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (error) {
      debugPrint('could not open $uri: $error');
      return false;
    }
  }
}
