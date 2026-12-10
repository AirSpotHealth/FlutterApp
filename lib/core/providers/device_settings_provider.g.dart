// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_settings_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DeviceSettingsNotifier)
final deviceSettingsProvider = DeviceSettingsNotifierFamily._();

final class DeviceSettingsNotifierProvider
    extends $NotifierProvider<DeviceSettingsNotifier, DeviceSettings> {
  DeviceSettingsNotifierProvider._(
      {required DeviceSettingsNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'deviceSettingsProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$deviceSettingsNotifierHash();

  @override
  String toString() {
    return r'deviceSettingsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  DeviceSettingsNotifier create() => DeviceSettingsNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeviceSettings value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeviceSettings>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DeviceSettingsNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$deviceSettingsNotifierHash() =>
    r'7ad60225eb1976b6438cc100cfd28e0aa0bd0c5d';

final class DeviceSettingsNotifierFamily extends $Family
    with
        $ClassFamilyOverride<DeviceSettingsNotifier, DeviceSettings,
            DeviceSettings, DeviceSettings, String> {
  DeviceSettingsNotifierFamily._()
      : super(
          retry: null,
          name: r'deviceSettingsProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: false,
        );

  DeviceSettingsNotifierProvider call(
    String arg,
  ) =>
      DeviceSettingsNotifierProvider._(argument: arg, from: this);

  @override
  String toString() => r'deviceSettingsProvider';
}

abstract class _$DeviceSettingsNotifier extends $Notifier<DeviceSettings> {
  late final _$args = ref.$arg as String;
  String get arg => _$args;

  DeviceSettings build(
    String arg,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DeviceSettings, DeviceSettings>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<DeviceSettings, DeviceSettings>,
        DeviceSettings,
        Object?,
        Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
