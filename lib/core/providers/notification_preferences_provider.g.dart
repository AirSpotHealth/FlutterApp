// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_preferences_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider for notification preferences per device

@ProviderFor(NotificationPreferencesNotifier)
final notificationPreferencesProvider =
    NotificationPreferencesNotifierFamily._();

/// Provider for notification preferences per device
final class NotificationPreferencesNotifierProvider extends $NotifierProvider<
    NotificationPreferencesNotifier, NotificationPreferences> {
  /// Provider for notification preferences per device
  NotificationPreferencesNotifierProvider._(
      {required NotificationPreferencesNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'notificationPreferencesProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$notificationPreferencesNotifierHash();

  @override
  String toString() {
    return r'notificationPreferencesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  NotificationPreferencesNotifier create() => NotificationPreferencesNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotificationPreferences value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NotificationPreferences>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is NotificationPreferencesNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$notificationPreferencesNotifierHash() =>
    r'c818b015d0c35ddccf94b974c0a8174e02b1a90b';

/// Provider for notification preferences per device

final class NotificationPreferencesNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
            NotificationPreferencesNotifier,
            NotificationPreferences,
            NotificationPreferences,
            NotificationPreferences,
            String> {
  NotificationPreferencesNotifierFamily._()
      : super(
          retry: null,
          name: r'notificationPreferencesProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: false,
        );

  /// Provider for notification preferences per device

  NotificationPreferencesNotifierProvider call(
    String deviceId,
  ) =>
      NotificationPreferencesNotifierProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'notificationPreferencesProvider';
}

/// Provider for notification preferences per device

abstract class _$NotificationPreferencesNotifier
    extends $Notifier<NotificationPreferences> {
  late final _$args = ref.$arg as String;
  String get deviceId => _$args;

  NotificationPreferences build(
    String deviceId,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<NotificationPreferences, NotificationPreferences>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<NotificationPreferences, NotificationPreferences>,
        NotificationPreferences,
        Object?,
        Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
