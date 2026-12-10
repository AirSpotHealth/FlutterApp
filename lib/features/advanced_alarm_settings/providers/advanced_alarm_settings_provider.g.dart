// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'advanced_alarm_settings_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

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
    r'cd43a05026e8fa47a95d6089ad700a9eb2f6ab93';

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
