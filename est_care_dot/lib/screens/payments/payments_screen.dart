import 'package:flutter/material.dart';
import '../../services/payment_service.dart';

class PaymentsScreen extends StatelessWidget {
  final _ps = PaymentService();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ElevatedButton(
        child: Text('Pay for Consultation (demo)'),
        onPressed: () async {
          // Replace priceId and URLs with your values
          final priceId = 'price_XXXX';
          final success = 'https://example.com/success';
          final cancel = 'https://example.com/cancel';
          try {
            await _ps.startCheckout(priceId: priceId, successUrl: success, cancelUrl: cancel);
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Payment error: \$e')));
          }
        },
      ),
    );
  }
}
