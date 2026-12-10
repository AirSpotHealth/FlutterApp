// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'co2_zone_settings_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(Co2ZoneSettings)
final co2ZoneSettingsProvider = Co2ZoneSettingsFamily._();

final class Co2ZoneSettingsProvider
    extends $NotifierProvider<Co2ZoneSettings, Co2ZoneState> {
  Co2ZoneSettingsProvider._(
      {required Co2ZoneSettingsFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'co2ZoneSettingsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$co2ZoneSettingsHash();

  @override
  String toString() {
    return r'co2ZoneSettingsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  Co2ZoneSettings create() => Co2ZoneSettings();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Co2ZoneState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Co2ZoneState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is Co2ZoneSettingsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$co2ZoneSettingsHash() => r'278865efce90b63b500f35654392c806fe59e4ce';

final class Co2ZoneSettingsFamily extends $Family
    with
        $ClassFamilyOverride<Co2ZoneSettings, Co2ZoneState, Co2ZoneState,
            Co2ZoneState, String> {
  Co2ZoneSettingsFamily._()
      : super(
          retry: null,
          name: r'co2ZoneSettingsProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  Co2ZoneSettingsProvider call(
    String deviceId,
  ) =>
      Co2ZoneSettingsProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'co2ZoneSettingsProvider';
}

abstract class _$Co2ZoneSettings extends $Notifier<Co2ZoneState> {
  late final _$args = ref.$arg as String;
  String get deviceId => _$args;

  Co2ZoneState build(
    String deviceId,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Co2ZoneState, Co2ZoneState>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<Co2ZoneState, Co2ZoneState>,
        Co2ZoneState,
        Object?,
        Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
