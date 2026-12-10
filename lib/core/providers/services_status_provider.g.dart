// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'services_status_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ServicesStatusNotifier)
final servicesStatusProvider = ServicesStatusNotifierProvider._();

final class ServicesStatusNotifierProvider
    extends $NotifierProvider<ServicesStatusNotifier, Map<Service, bool>> {
  ServicesStatusNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'servicesStatusProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$servicesStatusNotifierHash();

  @$internal
  @override
  ServicesStatusNotifier create() => ServicesStatusNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<Service, bool> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<Service, bool>>(value),
    );
  }
}

String _$servicesStatusNotifierHash() =>
    r'66f01128f02f44f0941050025c8ba548ea3b5848';

abstract class _$ServicesStatusNotifier extends $Notifier<Map<Service, bool>> {
  Map<Service, bool> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Map<Service, bool>, Map<Service, bool>>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<Map<Service, bool>, Map<Service, bool>>,
        Map<Service, bool>,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}
