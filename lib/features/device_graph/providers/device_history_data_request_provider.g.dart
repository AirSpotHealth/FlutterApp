// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_history_data_request_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(historyCommandSender)
final historyCommandSenderProvider = HistoryCommandSenderFamily._();

final class HistoryCommandSenderProvider extends $FunctionalProvider<
        Future<bool> Function(Uint8List),
        Future<bool> Function(Uint8List),
        Future<bool> Function(Uint8List)>
    with $Provider<Future<bool> Function(Uint8List)> {
  HistoryCommandSenderProvider._(
      {required HistoryCommandSenderFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'historyCommandSenderProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$historyCommandSenderHash();

  @override
  String toString() {
    return r'historyCommandSenderProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<Future<bool> Function(Uint8List)> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Future<bool> Function(Uint8List) create(Ref ref) {
    final argument = this.argument as String;
    return historyCommandSender(
      ref,
      argument,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Future<bool> Function(Uint8List) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<Future<bool> Function(Uint8List)>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is HistoryCommandSenderProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$historyCommandSenderHash() =>
    r'a9b093aada54cf5f527bb640cb1668a40a965b3e';

final class HistoryCommandSenderFamily extends $Family
    with $FunctionalFamilyOverride<Future<bool> Function(Uint8List), String> {
  HistoryCommandSenderFamily._()
      : super(
          retry: null,
          name: r'historyCommandSenderProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: false,
        );

  HistoryCommandSenderProvider call(
    String deviceId,
  ) =>
      HistoryCommandSenderProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'historyCommandSenderProvider';
}

@ProviderFor(DeviceHistoryDataRequestNotifier)
final deviceHistoryDataRequestProvider =
    DeviceHistoryDataRequestNotifierFamily._();

final class DeviceHistoryDataRequestNotifierProvider extends $NotifierProvider<
    DeviceHistoryDataRequestNotifier, AsyncProgressValue<dynamic>> {
  DeviceHistoryDataRequestNotifierProvider._(
      {required DeviceHistoryDataRequestNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'deviceHistoryDataRequestProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$deviceHistoryDataRequestNotifierHash();

  @override
  String toString() {
    return r'deviceHistoryDataRequestProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  DeviceHistoryDataRequestNotifier create() =>
      DeviceHistoryDataRequestNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncProgressValue<dynamic> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncProgressValue<dynamic>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DeviceHistoryDataRequestNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$deviceHistoryDataRequestNotifierHash() =>
    r'c610302d6292ad7ffa245b23cd9a6050ebb3659a';

final class DeviceHistoryDataRequestNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
            DeviceHistoryDataRequestNotifier,
            AsyncProgressValue<dynamic>,
            AsyncProgressValue<dynamic>,
            AsyncProgressValue<dynamic>,
            String> {
  DeviceHistoryDataRequestNotifierFamily._()
      : super(
          retry: null,
          name: r'deviceHistoryDataRequestProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: false,
        );

  DeviceHistoryDataRequestNotifierProvider call(
    String arg,
  ) =>
      DeviceHistoryDataRequestNotifierProvider._(argument: arg, from: this);

  @override
  String toString() => r'deviceHistoryDataRequestProvider';
}

abstract class _$DeviceHistoryDataRequestNotifier
    extends $Notifier<AsyncProgressValue<dynamic>> {
  late final _$args = ref.$arg as String;
  String get arg => _$args;

  AsyncProgressValue<dynamic> build(
    String arg,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref
        as $Ref<AsyncProgressValue<dynamic>, AsyncProgressValue<dynamic>>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncProgressValue<dynamic>, AsyncProgressValue<dynamic>>,
        AsyncProgressValue<dynamic>,
        Object?,
        Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
