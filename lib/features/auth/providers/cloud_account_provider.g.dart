// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cloud_account_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(CloudAccount)
final cloudAccountProvider = CloudAccountProvider._();

final class CloudAccountProvider
    extends $NotifierProvider<CloudAccount, User?> {
  CloudAccountProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'cloudAccountProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$cloudAccountHash();

  @$internal
  @override
  CloudAccount create() => CloudAccount();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(User? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<User?>(value),
    );
  }
}

String _$cloudAccountHash() => r'a5e253654ec7cefa88c50fab35604dba35b94b1a';

abstract class _$CloudAccount extends $Notifier<User?> {
  User? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<User?, User?>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<User?, User?>, User?, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
