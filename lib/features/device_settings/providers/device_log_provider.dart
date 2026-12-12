import 'package:airspothealth/core/services/data_logger_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'device_log_provider.g.dart';

@Riverpod(keepAlive: true)
Future<String> deviceLog(Ref ref, String arg) =>
    DataLoggerService().readLogData(arg);
