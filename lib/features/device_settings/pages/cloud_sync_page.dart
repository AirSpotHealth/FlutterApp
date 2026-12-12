import 'package:airspothealth/core/theme/app_colors.dart';
import 'package:airspothealth/features/app_setup/providers/dev_mode_provider.dart';
import 'package:airspothealth/features/auth/providers/cloud_account_provider.dart';
import 'package:airspothealth/features/device_settings/widgets/cloud_sync_controls.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class CloudSyncPage extends ConsumerWidget {
  const CloudSyncPage({super.key, required this.deviceId});
  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(devModeProvider)) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cloud Sync')),
        body: const Center(
            child: Text('Cloud sync is available in dev mode only.')),
      );
    }
    final account = ref.watch(cloudAccountProvider);
    return Scaffold(
      backgroundColor: AppColors.backgroundSecondary,
      appBar: AppBar(
        title: const Text('Cloud Sync'),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: account == null
          ? const _SignInPrompt()
          : CloudSyncControls(
              deviceId: deviceId, userEmail: account.email ?? 'Unknown'),
    );
  }
}

class _SignInPrompt extends ConsumerStatefulWidget {
  const _SignInPrompt();
  @override
  ConsumerState<_SignInPrompt> createState() => _SignInPromptState();
}

class _SignInPromptState extends ConsumerState<_SignInPrompt> {
  bool _signingIn = false;

  Future<void> _signIn() async {
    if (_signingIn) return;
    setState(() => _signingIn = true);
    try {
      await ref.read(cloudAccountProvider.notifier).signInWithGoogle();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'Could not sign in. Check your internet connection and try again.')));
      }
    } finally {
      if (mounted) setState(() => _signingIn = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.cloud_off_outlined,
                size: 48,
                color: AppColors.primaryColor,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Sign in to sync',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Sign in with your Google account to sync device data to the cloud.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _signingIn ? null : _signIn,
                icon: const Icon(Icons.login, size: 18),
                label: const Text('Sign in with Google'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
