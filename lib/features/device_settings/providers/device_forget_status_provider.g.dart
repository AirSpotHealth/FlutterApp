// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_forget_status_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DeviceForgetStatusNotifier)
final deviceForgetStatusProvider = DeviceForgetStatusNotifierFamily._();

final class DeviceForgetStatusNotifierProvider
    extends $AsyncNotifierProvider<DeviceForgetStatusNotifier, bool> {
  DeviceForgetStatusNotifierProvider._(
      {required DeviceForgetStatusNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'deviceForgetStatusProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$deviceForgetStatusNotifierHash();

  @override
  String toString() {
    return r'deviceForgetStatusProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  DeviceForgetStatusNotifier create() => DeviceForgetStatusNotifier();

  @override
  bool operator ==(Object other) {
    return other is DeviceForgetStatusNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$deviceForgetStatusNotifierHash() =>
    r'9176b1b017bb27006f082e15267a79b087876093';

final class DeviceForgetStatusNotifierFamily extends $Family
    with
        $ClassFamilyOverride<DeviceForgetStatusNotifier, AsyncValue<bool>, bool,
            FutureOr<bool>, String> {
  DeviceForgetStatusNotifierFamily._()
      : super(
          retry: null,
          name: r'deviceForgetStatusProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  DeviceForgetStatusNotifierProvider call(
    String arg,
  ) =>
      DeviceForgetStatusNotifierProvider._(argument: arg, from: this);

  @override
  String toString() => r'deviceForgetStatusProvider';
}

abstract class _$DeviceForgetStatusNotifier extends $AsyncNotifier<bool> {
  late final _$args = ref.$arg as String;
  String get arg => _$args;

  FutureOr<bool> build(
    String arg,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<bool>, bool>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncValue<bool>, bool>,
        AsyncValue<bool>,
        Object?,
        Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
