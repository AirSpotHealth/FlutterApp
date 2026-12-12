// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_log_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(deviceLog)
final deviceLogProvider = DeviceLogFamily._();

final class DeviceLogProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  DeviceLogProvider._(
      {required DeviceLogFamily super.from, required String super.argument})
      : super(
          retry: null,
          name: r'deviceLogProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$deviceLogHash();

  @override
  String toString() {
    return r'deviceLogProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<String> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String> create(Ref ref) {
    final argument = this.argument as String;
    return deviceLog(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DeviceLogProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$deviceLogHash() => r'50378ec666a197fe2ef4833318bb7b3fda6a1379';

final class DeviceLogFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<String>, String> {
  DeviceLogFamily._()
      : super(
          retry: null,
          name: r'deviceLogProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: false,
        );

  DeviceLogProvider call(
    String arg,
  ) =>
      DeviceLogProvider._(argument: arg, from: this);

  @override
  String toString() => r'deviceLogProvider';
}
