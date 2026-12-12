import 'dart:convert';
import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:airspothealth/core/widgets/button.dart';
import '../service/firmware_update_log.dart';

/// Works offline, including when a failed update left the device disconnected.
class FirmwareUpdateLogShare extends StatefulWidget {
  const FirmwareUpdateLogShare({this.deviceId, super.key});
  final String? deviceId;
  @override
  State<FirmwareUpdateLogShare> createState() => _FirmwareUpdateLogShareState();
}

class _FirmwareUpdateLogShareState extends State<FirmwareUpdateLogShare> {
  bool busy = false;
  Future<void> share() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final report = await FirmwareUpdateLog.instance.export(widget.deviceId);
      if (!mounted) return;
      final box = context.findRenderObject() as RenderBox?;
      await SharePlus.instance.share(ShareParams(
        files: [
          XFile.fromData(Uint8List.fromList(utf8.encode(report)),
              mimeType: 'application/json')
        ],
        fileNameOverrides: ['airspot-update-log.json'],
        subject: 'AirSpot firmware update log',
        sharePositionOrigin:
            box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      ));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'Could not share update logs. Logs are saved when you attempt an update; please try again.')));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Button(
        label: 'Share update log',
        type: ButtonType.outlined,
        loading: busy,
        onPressed: share,
      );
}
