// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_asc_day_count_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DeviceAscDayCountNotifier)
final deviceAscDayProvider = DeviceAscDayCountNotifierFamily._();

final class DeviceAscDayCountNotifierProvider
    extends $AsyncNotifierProvider<DeviceAscDayCountNotifier, DateTime?> {
  DeviceAscDayCountNotifierProvider._(
      {required DeviceAscDayCountNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'deviceAscDayProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$deviceAscDayCountNotifierHash();

  @override
  String toString() {
    return r'deviceAscDayProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  DeviceAscDayCountNotifier create() => DeviceAscDayCountNotifier();

  @override
  bool operator ==(Object other) {
    return other is DeviceAscDayCountNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$deviceAscDayCountNotifierHash() =>
    r'110732f39e0667949be19f6ea0b040783eaf6f39';

final class DeviceAscDayCountNotifierFamily extends $Family
    with
        $ClassFamilyOverride<DeviceAscDayCountNotifier, AsyncValue<DateTime?>,
            DateTime?, FutureOr<DateTime?>, String> {
  DeviceAscDayCountNotifierFamily._()
      : super(
          retry: null,
          name: r'deviceAscDayProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: false,
        );

  DeviceAscDayCountNotifierProvider call(
    String deviceId,
  ) =>
      DeviceAscDayCountNotifierProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'deviceAscDayProvider';
}

abstract class _$DeviceAscDayCountNotifier extends $AsyncNotifier<DateTime?> {
  late final _$args = ref.$arg as String;
  String get deviceId => _$args;

  FutureOr<DateTime?> build(
    String deviceId,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<DateTime?>, DateTime?>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncValue<DateTime?>, DateTime?>,
        AsyncValue<DateTime?>,
        Object?,
        Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
