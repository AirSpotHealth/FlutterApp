// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ventilation_notification_coordinator.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ventilationCoordinator)
final ventilationCoordinatorProvider = VentilationCoordinatorProvider._();

final class VentilationCoordinatorProvider extends $FunctionalProvider<
        VentilationNotificationCoordinator,
        VentilationNotificationCoordinator,
        VentilationNotificationCoordinator>
    with $Provider<VentilationNotificationCoordinator> {
  VentilationCoordinatorProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'ventilationCoordinatorProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$ventilationCoordinatorHash();

  @$internal
  @override
  $ProviderElement<VentilationNotificationCoordinator> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  VentilationNotificationCoordinator create(Ref ref) {
    return ventilationCoordinator(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VentilationNotificationCoordinator value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<VentilationNotificationCoordinator>(value),
    );
  }
}

String _$ventilationCoordinatorHash() =>
    r'ecbb5510f0e7195c0c13dec02e1a000a7a098fdb';
