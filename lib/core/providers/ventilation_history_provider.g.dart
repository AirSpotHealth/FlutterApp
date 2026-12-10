// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ventilation_history_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Bumped by the coordinator whenever an event is written, so history pages
/// rebuild without polling.

@ProviderFor(VentilationHistoryVersion)
final ventilationHistoryVersionProvider = VentilationHistoryVersionProvider._();

/// Bumped by the coordinator whenever an event is written, so history pages
/// rebuild without polling.
final class VentilationHistoryVersionProvider
    extends $NotifierProvider<VentilationHistoryVersion, int> {
  /// Bumped by the coordinator whenever an event is written, so history pages
  /// rebuild without polling.
  VentilationHistoryVersionProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'ventilationHistoryVersionProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$ventilationHistoryVersionHash();

  @$internal
  @override
  VentilationHistoryVersion create() => VentilationHistoryVersion();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$ventilationHistoryVersionHash() =>
    r'0a51d579911b4e70f9f0befc9a277a15cf46132e';

/// Bumped by the coordinator whenever an event is written, so history pages
/// rebuild without polling.

abstract class _$VentilationHistoryVersion extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element = ref.element
        as $ClassProviderElement<AnyNotifier<int, int>, int, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}

/// All ventilation events for a device, newest first.

@ProviderFor(ventilationHistory)
final ventilationHistoryProvider = VentilationHistoryFamily._();

/// All ventilation events for a device, newest first.

final class VentilationHistoryProvider extends $FunctionalProvider<
    List<VentilationEvent>,
    List<VentilationEvent>,
    List<VentilationEvent>> with $Provider<List<VentilationEvent>> {
  /// All ventilation events for a device, newest first.
  VentilationHistoryProvider._(
      {required VentilationHistoryFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'ventilationHistoryProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$ventilationHistoryHash();

  @override
  String toString() {
    return r'ventilationHistoryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<List<VentilationEvent>> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<VentilationEvent> create(Ref ref) {
    final argument = this.argument as String;
    return ventilationHistory(
      ref,
      argument,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<VentilationEvent> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<VentilationEvent>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is VentilationHistoryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$ventilationHistoryHash() =>
    r'cf2f2a6f627b49c893da3efdb9c9175f33f526e9';

/// All ventilation events for a device, newest first.

final class VentilationHistoryFamily extends $Family
    with $FunctionalFamilyOverride<List<VentilationEvent>, String> {
  VentilationHistoryFamily._()
      : super(
          retry: null,
          name: r'ventilationHistoryProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// All ventilation events for a device, newest first.

  VentilationHistoryProvider call(
    String deviceId,
  ) =>
      VentilationHistoryProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'ventilationHistoryProvider';
}

/// One event by id.

@ProviderFor(ventilationEvent)
final ventilationEventProvider = VentilationEventFamily._();

/// One event by id.

final class VentilationEventProvider extends $FunctionalProvider<
    VentilationEvent?,
    VentilationEvent?,
    VentilationEvent?> with $Provider<VentilationEvent?> {
  /// One event by id.
  VentilationEventProvider._(
      {required VentilationEventFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'ventilationEventProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$ventilationEventHash();

  @override
  String toString() {
    return r'ventilationEventProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<VentilationEvent?> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  VentilationEvent? create(Ref ref) {
    final argument = this.argument as String;
    return ventilationEvent(
      ref,
      argument,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VentilationEvent? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VentilationEvent?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is VentilationEventProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$ventilationEventHash() => r'2f00eb32596de83cb2c452257f682676154904a5';

/// One event by id.

final class VentilationEventFamily extends $Family
    with $FunctionalFamilyOverride<VentilationEvent?, String> {
  VentilationEventFamily._()
      : super(
          retry: null,
          name: r'ventilationEventProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// One event by id.

  VentilationEventProvider call(
    String eventId,
  ) =>
      VentilationEventProvider._(argument: eventId, from: this);

  @override
  String toString() => r'ventilationEventProvider';
}
