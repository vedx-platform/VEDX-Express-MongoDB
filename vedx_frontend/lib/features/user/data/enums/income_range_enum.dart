import 'package:flutter/material.dart';

enum IncomeRange {
  below1Lakh(
    value: "below_1_lakh",
    label: "Below ₹1,00,000",
    description: "Annual family income less than 1 Lakh",
    icon: Icons.money_off,
  ),
  between1And3Lakh(
    value: "between_1_3_lakh",
    label: "₹1,00,000 - ₹3,00,000",
    description: "Annual family income 1 - 3 Lakhs",
    icon: Icons.attach_money,
  ),
  between3And5Lakh(
    value: "between_3_5_lakh",
    label: "₹3,00,000 - ₹5,00,000",
    description: "Annual family income 3 - 5 Lakhs",
    icon: Icons.payments_outlined,
  ),
  between5And10Lakh(
    value: "between_5_10_lakh",
    label: "₹5,00,000 - ₹10,00,000",
    description: "Annual family income 5 - 10 Lakhs",
    icon: Icons.account_balance_wallet,
  ),
  between10And20Lakh(
    value: "between_10_20_lakh",
    label: "₹10,00,000 - ₹20,00,000",
    description: "Annual family income 10 - 20 Lakhs",
    icon: Icons.savings,
  ),
  between20And30Lakh(
    value: "between_20_30_lakh",
    label: "₹20,00,000 - ₹30,00,000",
    description: "Annual family income 20 - 30 Lakhs",
    icon: Icons.account_balance,
  ),
  between30And40Lakh(
    value: "between_30_40_lakh",
    label: "₹30,00,000 - ₹40,00,000",
    description: "Annual family income 30 - 40 Lakhs",
    icon: Icons.account_balance,
  ),
  between40And50Lakh(
    value: "between_40_50_lakh",
    label: "₹40,00,000 - ₹50,00,000",
    description: "Annual family income 40 - 50 Lakhs",
    icon: Icons.diamond_outlined,
  ),
  between50And60Lakh(
    value: "between_50_60_lakh",
    label: "₹50,00,000 - ₹60,00,000",
    description: "Annual family income 50 - 60 Lakhs",
    icon: Icons.diamond_outlined,
  ),
  between60And70Lakh(
    value: "between_60_70_lakh",
    label: "₹60,00,000 - ₹70,00,000",
    description: "Annual family income 60 - 70 Lakhs",
    icon: Icons.diamond,
  ),
  between70And80Lakh(
    value: "between_70_80_lakh",
    label: "₹70,00,000 - ₹80,00,000",
    description: "Annual family income 70 - 80 Lakhs",
    icon: Icons.diamond,
  ),
  between80And90Lakh(
    value: "between_80_90_lakh",
    label: "₹80,00,000 - ₹90,00,000",
    description: "Annual family income 80 - 90 Lakhs",
    icon: Icons.diamond,
  ),
  between90And1Cr(
    value: "between_90_1_cr",
    label: "₹90,00,000 - ₹1 Crore",
    description: "Annual family income 90 Lakhs - 1 Crore",
    icon: Icons.monetization_on,
  ),
  above1Cr(
    value: "above_1_cr",
    label: "Above ₹1 Crore",
    description: "Annual family income greater than 1 Crore",
    icon: Icons.currency_rupee,
  );

  final String value;
  final String label;
  final String description;
  final IconData icon;

  const IncomeRange({
    required this.value,
    required this.label,
    required this.description,
    required this.icon,
  });

  static IncomeRange fromValue(String? v) {
    return IncomeRange.values.firstWhere(
      (e) => e.value == v || e.name.toLowerCase() == v?.toLowerCase(),
      orElse: () => IncomeRange.below1Lakh,
    );
  }
}
