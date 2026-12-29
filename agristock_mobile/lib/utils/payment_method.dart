import 'package:flutter/material.dart';

class PaymentOption {
  final String id; // exact string sent to the API and stored on the order
  final String label;
  final IconData icon;
  final Color color;
  const PaymentOption({required this.id, required this.label, required this.icon, required this.color});
}

// Generic, clearly-labeled payment tiles — a plain icon, the provider's name
// as text, and an accent colour loosely associated with each service. Not a
// reproduction of any provider's actual logo artwork: real brand marks
// aren't ours to redraw, and this demo has no real merchant agreement with
// any of these providers anyway.
const paymentOptions = [
  PaymentOption(id: 'MTN Mobile Money', label: 'MTN Mobile Money', icon: Icons.phone_android_outlined, color: Color(0xFFCC9F00)),
  PaymentOption(id: 'Airtel Money', label: 'Airtel Money', icon: Icons.phone_android_outlined, color: Color(0xFFE2231A)),
  PaymentOption(id: 'Card', label: 'Card', icon: Icons.credit_card_outlined, color: Color(0xFF2A5DB0)),
];
