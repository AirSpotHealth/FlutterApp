// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_battery_level_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DeviceBatteryLevelNotifier)
final deviceBatteryLevelProvider = DeviceBatteryLevelNotifierFamily._();

final class DeviceBatteryLevelNotifierProvider
    extends $NotifierProvider<DeviceBatteryLevelNotifier, BatteryState> {
  DeviceBatteryLevelNotifierProvider._(
      {required DeviceBatteryLevelNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'deviceBatteryLevelProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$deviceBatteryLevelNotifierHash();

  @override
  String toString() {
    return r'deviceBatteryLevelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  DeviceBatteryLevelNotifier create() => DeviceBatteryLevelNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BatteryState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BatteryState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DeviceBatteryLevelNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$deviceBatteryLevelNotifierHash() =>
    r'b76c4b3b082b957a80c9a564201435896cf17f6b';

final class DeviceBatteryLevelNotifierFamily extends $Family
    with
        $ClassFamilyOverride<DeviceBatteryLevelNotifier, BatteryState,
            BatteryState, BatteryState, String> {
  DeviceBatteryLevelNotifierFamily._()
      : super(
          retry: null,
          name: r'deviceBatteryLevelProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: false,
        );

  DeviceBatteryLevelNotifierProvider call(
    String arg,
  ) =>
      DeviceBatteryLevelNotifierProvider._(argument: arg, from: this);

  @override
  String toString() => r'deviceBatteryLevelProvider';
}

abstract class _$DeviceBatteryLevelNotifier extends $Notifier<BatteryState> {
  late final _$args = ref.$arg as String;
  String get arg => _$args;

  BatteryState build(
    String arg,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<BatteryState, BatteryState>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<BatteryState, BatteryState>,
        BatteryState,
        Object?,
        Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
