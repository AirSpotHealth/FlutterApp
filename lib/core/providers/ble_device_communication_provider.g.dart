// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ble_device_communication_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(BleDeviceCommunicationNotifier)
final bleDeviceCommunicationProvider = BleDeviceCommunicationNotifierFamily._();

final class BleDeviceCommunicationNotifierProvider
    extends $NotifierProvider<BleDeviceCommunicationNotifier, int?> {
  BleDeviceCommunicationNotifierProvider._(
      {required BleDeviceCommunicationNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'bleDeviceCommunicationProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$bleDeviceCommunicationNotifierHash();

  @override
  String toString() {
    return r'bleDeviceCommunicationProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  BleDeviceCommunicationNotifier create() => BleDeviceCommunicationNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BleDeviceCommunicationNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$bleDeviceCommunicationNotifierHash() =>
    r'fa96edb058064e36d67c84008d0687f8a1dd867f';

final class BleDeviceCommunicationNotifierFamily extends $Family
    with
        $ClassFamilyOverride<BleDeviceCommunicationNotifier, int?, int?, int?,
            String> {
  BleDeviceCommunicationNotifierFamily._()
      : super(
          retry: null,
          name: r'bleDeviceCommunicationProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: false,
        );

  BleDeviceCommunicationNotifierProvider call(
    String arg,
  ) =>
      BleDeviceCommunicationNotifierProvider._(argument: arg, from: this);

  @override
  String toString() => r'bleDeviceCommunicationProvider';
}

abstract class _$BleDeviceCommunicationNotifier extends $Notifier<int?> {
  late final _$args = ref.$arg as String;
  String get arg => _$args;

  int? build(
    String arg,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int?, int?>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<int?, int?>, int?, Object?, Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
