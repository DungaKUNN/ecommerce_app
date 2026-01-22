import 'package:flutter/material.dart';
import '../../features/payment/payment_success_page.dart';
import '../../features/payment/payment_failed_page.dart';

class AppRoutes {
  static const paymentSuccess = '/payment-success';
  static const paymentFailed = '/payment-failed';

  static Map<String, WidgetBuilder> routes = {
    paymentSuccess: (_) => const PaymentSuccessPage(),
    paymentFailed: (_) => const PaymentFailedPage(),
  };
}
