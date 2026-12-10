import 'package:new_version_plus/model/version_status.dart';
import 'package:new_version_plus/new_version_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_version_provider.g.dart';

@Riverpod(keepAlive: true)
Future<VersionStatus?> appVersion(Ref ref) async =>
    NewVersionPlus().getVersionStatus();
