// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ventilation_alert_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(VentilationAlertNotifier)
final ventilationAlertProvider = VentilationAlertNotifierProvider._();

final class VentilationAlertNotifierProvider
    extends $NotifierProvider<VentilationAlertNotifier, VentilationAlert?> {
  VentilationAlertNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'ventilationAlertProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$ventilationAlertNotifierHash();

  @$internal
  @override
  VentilationAlertNotifier create() => VentilationAlertNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VentilationAlert? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VentilationAlert?>(value),
    );
  }
}

String _$ventilationAlertNotifierHash() =>
    r'9bf4be889941af6f7d8448a8ba48f3bb6afe1412';

abstract class _$VentilationAlertNotifier extends $Notifier<VentilationAlert?> {
  VentilationAlert? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<VentilationAlert?, VentilationAlert?>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<VentilationAlert?, VentilationAlert?>,
        VentilationAlert?,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}
