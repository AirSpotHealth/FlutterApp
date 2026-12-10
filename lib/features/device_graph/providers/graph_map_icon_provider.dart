import 'dart:convert';

import 'package:airspothealth/core/utils/assets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'graph_map_icon_provider.g.dart';

@Riverpod(keepAlive: true)
Future<String?> graphMapIcon(Ref ref) async {
  try {
    final data = await rootBundle.load(Assets.airMap);
    final bytes =
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    return 'data:image/png;base64,${base64Encode(bytes)}';
  } on FlutterError catch (error) {
    debugPrint('Failed to load the graph map icon: $error');
    return null;
  }
}
