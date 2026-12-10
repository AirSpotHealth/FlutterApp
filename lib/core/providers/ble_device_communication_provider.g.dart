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
    extends $NotifierProvider<BleDeviceCommunicationNotifier, dynamic> {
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
  Override overrideWithValue(dynamic value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<dynamic>(value),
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
    r'4b84f5ba2e8728da367739ef4a7a077310ad8099';

final class BleDeviceCommunicationNotifierFamily extends $Family
    with
        $ClassFamilyOverride<BleDeviceCommunicationNotifier, dynamic, dynamic,
            dynamic, String> {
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

abstract class _$BleDeviceCommunicationNotifier extends $Notifier<dynamic> {
  late final _$args = ref.$arg as String;
  String get arg => _$args;

  dynamic build(
    String arg,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<dynamic, dynamic>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<dynamic, dynamic>, dynamic, Object?, Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
