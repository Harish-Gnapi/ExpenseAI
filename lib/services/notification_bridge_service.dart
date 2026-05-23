import 'package:flutter/services.dart';
import 'notification_parser_service.dart';

class NotificationBridgeService {
  static const _methodChannel =
      MethodChannel('com.expenseai.expense_tracker/notifications');
  static const _eventChannel =
      EventChannel('com.expenseai.expense_tracker/notification_stream');

  final void Function(ParsedTransaction transaction) onTransaction;

  NotificationBridgeService({required this.onTransaction});

  Future<bool> isPermissionGranted() async {
    try {
      final granted =
          await _methodChannel.invokeMethod<bool>('isPermissionGranted');
      return granted ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> requestPermission() async {
    await _methodChannel.invokeMethod('requestPermission');
  }

  void startListening() {
    _eventChannel.receiveBroadcastStream().listen(
      (dynamic event) {
        if (event is! Map) return;

        final package = event['package'] as String? ?? '';
        final title = event['title'] as String? ?? '';
        final body = event['body'] as String? ?? '';

        final parsed = NotificationParserService.parse(
          title: title,
          body: body,
          packageName: package,
        );

        if (parsed != null) {
          onTransaction(parsed);
        }
      },
      onError: (error) {
        print('Notification stream error: $error');
      },
    );
  }
}
