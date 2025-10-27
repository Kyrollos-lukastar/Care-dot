import 'package:cloud_functions/cloud_functions.dart';
import 'package:url_launcher/url_launcher.dart';

class PaymentService {
  final functions = FirebaseFunctions.instance;

  Future<void> startCheckout({required String priceId, required String successUrl, required String cancelUrl, String? consultationId}) async {
    final callable = functions.httpsCallable('createCheckoutSession');
    final resp = await callable.call({
      'priceId': priceId,
      'successUrl': successUrl,
      'cancelUrl': cancelUrl,
      'consultationId': consultationId ?? ''
    });

    final url = resp.data['url'] as String?;
    if (url != null) {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        throw 'Could not launch $url';
      }
    } else {
      throw 'No checkout url returned';
    }
  }
}
