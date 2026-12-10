import 'package:airspothealth/core/services/supabase_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'cloud_account_provider.g.dart';

@riverpod
class CloudAccount extends _$CloudAccount {
  CloudAccount({SupabaseService? service})
      : _service = service ?? SupabaseService();
  final SupabaseService _service;

  @override
  User? build() {
    final subscription = _service.authStateChanges.listen(
      (event) => state = event.session?.user,
      onError: (Object error, StackTrace stack) => state = _service.currentUser,
    );
    ref.onDispose(subscription.cancel);
    return _service.currentUser;
  }

  Future<void> signInWithGoogle() => _service.signInWithGoogle();
}
