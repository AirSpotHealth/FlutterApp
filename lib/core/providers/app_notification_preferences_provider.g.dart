// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_notification_preferences_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider that manages app notification preferences and syncs with Firebase topics

@ProviderFor(AppNotificationPreferencesNotifier)
final appNotificationPreferencesProvider =
    AppNotificationPreferencesNotifierProvider._();

/// Provider that manages app notification preferences and syncs with Firebase topics
final class AppNotificationPreferencesNotifierProvider
    extends $NotifierProvider<AppNotificationPreferencesNotifier,
        AppNotificationPreferences> {
  /// Provider that manages app notification preferences and syncs with Firebase topics
  AppNotificationPreferencesNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'appNotificationPreferencesProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() =>
      _$appNotificationPreferencesNotifierHash();

  @$internal
  @override
  AppNotificationPreferencesNotifier create() =>
      AppNotificationPreferencesNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppNotificationPreferences value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppNotificationPreferences>(value),
    );
  }
}

String _$appNotificationPreferencesNotifierHash() =>
    r'4cd5c3c1cc0f4443c058bbb12691c6d7382e38b4';

/// Provider that manages app notification preferences and syncs with Firebase topics

abstract class _$AppNotificationPreferencesNotifier
    extends $Notifier<AppNotificationPreferences> {
  AppNotificationPreferences build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref
        as $Ref<AppNotificationPreferences, AppNotificationPreferences>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AppNotificationPreferences, AppNotificationPreferences>,
        AppNotificationPreferences,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}
