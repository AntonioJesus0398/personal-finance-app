/// Supported currencies with their ISO 4217 code and display symbol.
class Currency {
  final String code;
  final String symbol;
  final String name;

  const Currency({
    required this.code,
    required this.symbol,
    required this.name,
  });

  @override
  String toString() => '$code ($symbol)';
}

const List<Currency> kSupportedCurrencies = [
  Currency(code: 'USD', symbol: '\$', name: 'Dólar estadounidense'),
  Currency(code: 'CUP', symbol: '\$', name: 'Peso cubano'),
  Currency(code: 'EUR', symbol: '€', name: 'Euro'),
  Currency(code: 'CAD', symbol: '\$', name: 'Dólar canadiense'),
];

/// Returns the symbol for a given currency [code], or the code itself as fallback.
String symbolFor(String code) {
  return kSupportedCurrencies
      .firstWhere((c) => c.code == code,
          orElse: () => Currency(code: code, symbol: code, name: code))
      .symbol;
}

const String kDefaultCurrency = 'USD';
