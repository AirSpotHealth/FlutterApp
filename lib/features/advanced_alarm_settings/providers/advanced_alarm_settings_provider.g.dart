// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'advanced_alarm_settings_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ScreenIlluminationSettingNotifier)
final screenIlluminationSettingsProvider =
    ScreenIlluminationSettingNotifierFamily._();

final class ScreenIlluminationSettingNotifierProvider
    extends $NotifierProvider<ScreenIlluminationSettingNotifier, bool> {
  ScreenIlluminationSettingNotifierProvider._(
      {required ScreenIlluminationSettingNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'screenIlluminationSettingsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() =>
      _$screenIlluminationSettingNotifierHash();

  @override
  String toString() {
    return r'screenIlluminationSettingsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ScreenIlluminationSettingNotifier create() =>
      ScreenIlluminationSettingNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ScreenIlluminationSettingNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$screenIlluminationSettingNotifierHash() =>
    r'01e0b21bd9ed312012da314fddf5c499d5f9e7dc';

final class ScreenIlluminationSettingNotifierFamily extends $Family
    with
        $ClassFamilyOverride<ScreenIlluminationSettingNotifier, bool, bool,
            bool, String> {
  ScreenIlluminationSettingNotifierFamily._()
      : super(
          retry: null,
          name: r'screenIlluminationSettingsProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  ScreenIlluminationSettingNotifierProvider call(
    String deviceId,
  ) =>
      ScreenIlluminationSettingNotifierProvider._(
          argument: deviceId, from: this);

  @override
  String toString() => r'screenIlluminationSettingsProvider';
}

abstract class _$ScreenIlluminationSettingNotifier extends $Notifier<bool> {
  late final _$args = ref.$arg as String;
  String get deviceId => _$args;

  bool build(
    String deviceId,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<bool, bool>, bool, Object?, Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}

@ProviderFor(AlarmOnCo2FallSettingNotifier)
final alarmOnCo2FallSettingProvider = AlarmOnCo2FallSettingNotifierFamily._();

final class AlarmOnCo2FallSettingNotifierProvider
    extends $NotifierProvider<AlarmOnCo2FallSettingNotifier, bool> {
  AlarmOnCo2FallSettingNotifierProvider._(
      {required AlarmOnCo2FallSettingNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'alarmOnCo2FallSettingProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$alarmOnCo2FallSettingNotifierHash();

  @override
  String toString() {
    return r'alarmOnCo2FallSettingProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  AlarmOnCo2FallSettingNotifier create() => AlarmOnCo2FallSettingNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AlarmOnCo2FallSettingNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$alarmOnCo2FallSettingNotifierHash() =>
    r'2ead9acb62f53b1d9b64431b8b9e6da319edd8d0';

final class AlarmOnCo2FallSettingNotifierFamily extends $Family
    with
        $ClassFamilyOverride<AlarmOnCo2FallSettingNotifier, bool, bool, bool,
            String> {
  AlarmOnCo2FallSettingNotifierFamily._()
      : super(
          retry: null,
          name: r'alarmOnCo2FallSettingProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  AlarmOnCo2FallSettingNotifierProvider call(
    String deviceId,
  ) =>
      AlarmOnCo2FallSettingNotifierProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'alarmOnCo2FallSettingProvider';
}

abstract class _$AlarmOnCo2FallSettingNotifier extends $Notifier<bool> {
  late final _$args = ref.$arg as String;
  String get deviceId => _$args;

  bool build(
    String deviceId,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<bool, bool>, bool, Object?, Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}

@ProviderFor(AdvancedAlarmSettingsNotifier)
final advancedAlarmSettingsProvider = AdvancedAlarmSettingsNotifierFamily._();

final class AdvancedAlarmSettingsNotifierProvider extends $NotifierProvider<
    AdvancedAlarmSettingsNotifier, AdvancedAlarmSettingsState> {
  AdvancedAlarmSettingsNotifierProvider._(
      {required AdvancedAlarmSettingsNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'advancedAlarmSettingsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$advancedAlarmSettingsNotifierHash();

  @override
  String toString() {
    return r'advancedAlarmSettingsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  AdvancedAlarmSettingsNotifier create() => AdvancedAlarmSettingsNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AdvancedAlarmSettingsState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AdvancedAlarmSettingsState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AdvancedAlarmSettingsNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$advancedAlarmSettingsNotifierHash() =>
    r'0c7d01ccfaf0f85780e33886b5f69c4234515b3a';

final class AdvancedAlarmSettingsNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
            AdvancedAlarmSettingsNotifier,
            AdvancedAlarmSettingsState,
            AdvancedAlarmSettingsState,
            AdvancedAlarmSettingsState,
            String> {
  AdvancedAlarmSettingsNotifierFamily._()
      : super(
          retry: null,
          name: r'advancedAlarmSettingsProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  AdvancedAlarmSettingsNotifierProvider call(
    String deviceId,
  ) =>
      AdvancedAlarmSettingsNotifierProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'advancedAlarmSettingsProvider';
}

abstract class _$AdvancedAlarmSettingsNotifier
    extends $Notifier<AdvancedAlarmSettingsState> {
  late final _$args = ref.$arg as String;
  String get deviceId => _$args;

  AdvancedAlarmSettingsState build(
    String deviceId,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref
        as $Ref<AdvancedAlarmSettingsState, AdvancedAlarmSettingsState>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AdvancedAlarmSettingsState, AdvancedAlarmSettingsState>,
        AdvancedAlarmSettingsState,
        Object?,
        Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
