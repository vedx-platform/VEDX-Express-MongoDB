enum Currency {
  inr(value: "inr", label: "INR", symbol: "₹"),
  usd(value: "usd", label: "USD", symbol: "\$"),
  eur(value: "eur", label: "EUR", symbol: "€"),
  gbp(value: "gbp", label: "GBP", symbol: "£");

  final String value;
  final String label;
  final String symbol;

  const Currency({
    required this.value,
    required this.label,
    required this.symbol,
  });

  static Currency fromValue(String? v) {
    return Currency.values.firstWhere(
      (e) => e.value == v,
      orElse: () => Currency.inr,
    );
  }
}
