import 'package:flutter/material.dart';

/// Payment channels shown to the citizen. In live mode Chapa hosts these
/// options; in simulation mode the selected method is shown in the simulated
/// checkout and stored in the receipt dialog.
class PaymentMethodOption {
  const PaymentMethodOption({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.background,
  });

  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final Color background;
}

const paymentMethodOptions = <PaymentMethodOption>[
  PaymentMethodOption(
    id: 'telebirr',
    name: 'Telebirr',
    icon: Icons.phone_android_rounded,
    color: Color(0xFFEA580C),
    background: Color(0xFFFFF7ED),
  ),
  PaymentMethodOption(
    id: 'cbe_birr',
    name: 'CBE Birr',
    icon: Icons.account_balance_rounded,
    color: Color(0xFF6D28D9),
    background: Color(0xFFF5F3FF),
  ),
  PaymentMethodOption(
    id: 'mpesa',
    name: 'M-Pesa',
    icon: Icons.phone_iphone_rounded,
    color: Color(0xFFDC2626),
    background: Color(0xFFFEF2F2),
  ),
  PaymentMethodOption(
    id: 'ebirr',
    name: 'Ebirr',
    icon: Icons.account_balance_wallet_rounded,
    color: Color(0xFF0F766E),
    background: Color(0xFFF0FDFA),
  ),
];
