// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gps_state_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(GpsStateNotifier)
final gpsStateProvider = GpsStateNotifierProvider._();

final class GpsStateNotifierProvider
    extends $NotifierProvider<GpsStateNotifier, ServiceStatus> {
  GpsStateNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'gpsStateProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$gpsStateNotifierHash();

  @$internal
  @override
  GpsStateNotifier create() => GpsStateNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ServiceStatus value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ServiceStatus>(value),
    );
  }
}

String _$gpsStateNotifierHash() => r'0ef843f0ec258e5e34a1d57d1478eb2cb8bebc2a';

abstract class _$GpsStateNotifier extends $Notifier<ServiceStatus> {
  ServiceStatus build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ServiceStatus, ServiceStatus>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<ServiceStatus, ServiceStatus>,
        ServiceStatus,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}
