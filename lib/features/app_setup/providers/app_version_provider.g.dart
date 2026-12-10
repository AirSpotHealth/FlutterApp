// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_version_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(appVersion)
final appVersionProvider = AppVersionProvider._();

final class AppVersionProvider extends $FunctionalProvider<
        AsyncValue<VersionStatus?>, VersionStatus?, FutureOr<VersionStatus?>>
    with $FutureModifier<VersionStatus?>, $FutureProvider<VersionStatus?> {
  AppVersionProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'appVersionProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$appVersionHash();

  @$internal
  @override
  $FutureProviderElement<VersionStatus?> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<VersionStatus?> create(Ref ref) {
    return appVersion(ref);
  }
}

String _$appVersionHash() => r'b922339c711346a6a45f9b04b96a8991c0ba8570';
