import 'package:airspothealth/core/services/isar_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'isar_service_provider.g.dart';

@Riverpod(keepAlive: true)
IsarService isarService(Ref ref) {
  final isarService = IsarService();
  return isarService;
}
