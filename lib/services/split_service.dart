import 'package:url_launcher/url_launcher.dart';

class SplitService {
  static Future<void> launchUPIPayment({
    required String upiId,
    required String payeeName,
    required double amount,
    required String transactionNote,
  }) async {
    // Format: upi://pay?pa=upiid@bank&pn=PayeeName&am=100.00&cu=INR&tn=Note
    final Uri uri = Uri.parse(
      'upi://pay?pa=$upiId&pn=${Uri.encodeComponent(payeeName)}&am=${amount.toStringAsFixed(2)}&cu=INR&tn=${Uri.encodeComponent(transactionNote)}'
    );

    try {
      // Launch external application directly (handles GPay/PhonePe intent chooser on modern OS versions)
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        throw Exception('Could not launch UPI payment intent.');
      }
    } catch (e) {
      throw Exception('Could not launch UPI payment app. Please ensure Google Pay, PhonePe, or another UPI app is installed.');
    }
  }

  static String generateUPILink({
    required String upiId,
    required String payeeName,
    required double amount,
    required String transactionNote,
  }) {
    return 'upi://pay?pa=$upiId&pn=${Uri.encodeComponent(payeeName)}&am=${amount.toStringAsFixed(2)}&cu=INR&tn=${Uri.encodeComponent(transactionNote)}';
  }
}
