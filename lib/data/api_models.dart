enum AssetType { currency, crypto, stock, preciousMetal }

class AssetItem {
  final int id;
  final String symbol;
  final String name;
  final AssetType type;

  const AssetItem({
    required this.id,
    required this.symbol,
    required this.name,
    required this.type,
  });

  factory AssetItem.fromJson(Map<String, dynamic> json) => AssetItem(
        id: (json['id'] as num).toInt(),
        symbol: json['symbol'] as String,
        name: json['name'] as String,
        type: AssetType.values[(json['type'] as num).toInt()],
      );
}

class PortfolioItem {
  final String id;
  final int assetId;
  final String symbol;
  final String name;
  final AssetType type;
  final double amount;
  final double buyPrice;
  final double currentPrice;
  final double costBasis;
  final double totalValue;
  final double profitLoss;
  final double profitLossPercent;

  const PortfolioItem({
    required this.id,
    required this.assetId,
    required this.symbol,
    required this.name,
    required this.type,
    required this.amount,
    required this.buyPrice,
    required this.currentPrice,
    required this.costBasis,
    required this.totalValue,
    required this.profitLoss,
    required this.profitLossPercent,
  });

  factory PortfolioItem.fromJson(Map<String, dynamic> json) => PortfolioItem(
        id: json['id'] as String,
        assetId: (json['assetId'] as num).toInt(),
        symbol: json['symbol'] as String,
        name: json['name'] as String,
        type: AssetType.values[(json['type'] as num).toInt()],
        amount: (json['amount'] as num).toDouble(),
        buyPrice: (json['buyPrice'] as num).toDouble(),
        currentPrice: (json['currentPrice'] as num).toDouble(),
        costBasis: (json['costBasis'] as num).toDouble(),
        totalValue: (json['totalValue'] as num).toDouble(),
        profitLoss: (json['profitLoss'] as num).toDouble(),
        profitLossPercent: (json['profitLossPercent'] as num).toDouble(),
      );
}

enum TransactionType { buy, sell }

class TransactionItem {
  final String id;
  final String symbol;
  final String name;
  final TransactionType type;
  final double amount;
  final double price;
  final double totalValue;
  final DateTime date;

  const TransactionItem({
    required this.id,
    required this.symbol,
    required this.name,
    required this.type,
    required this.amount,
    required this.price,
    required this.totalValue,
    required this.date,
  });

  factory TransactionItem.fromJson(Map<String, dynamic> json) => TransactionItem(
        id: json['id'] as String,
        symbol: json['symbol'] as String,
        name: json['name'] as String,
        type: (json['type'] as int) == 0 ? TransactionType.buy : TransactionType.sell,
        amount: (json['amount'] as num).toDouble(),
        price: (json['price'] as num).toDouble(),
        totalValue: (json['totalValue'] as num).toDouble(),
        date: DateTime.parse(json['date'] as String),
      );
}

class PortfolioSummary {
  final double totalValue;
  final double totalCostBasis;
  final double netProfitLoss;
  final double returnPercent;

  const PortfolioSummary({
    required this.totalValue,
    required this.totalCostBasis,
    required this.netProfitLoss,
    required this.returnPercent,
  });

  factory PortfolioSummary.fromJson(Map<String, dynamic> json) => PortfolioSummary(
        totalValue: (json['totalValue'] as num).toDouble(),
        totalCostBasis: (json['totalCostBasis'] as num).toDouble(),
        netProfitLoss: (json['netProfitLoss'] as num).toDouble(),
        returnPercent: (json['returnPercent'] as num).toDouble(),
      );
}

class PriceResponse {
  final String baseCurrency;
  final DateTime timestamp;
  final List<CurrencyPrice> currencies;
  final List<CryptoPrice> cryptos;
  final List<PreciousMetalPrice> preciousMetals;
  final List<StockPrice> stocks;

  const PriceResponse({
    required this.baseCurrency,
    required this.timestamp,
    required this.currencies,
    required this.cryptos,
    required this.preciousMetals,
    required this.stocks,
  });

  factory PriceResponse.fromJson(Map<String, dynamic> json) => PriceResponse(
        baseCurrency: json['baseCurrency'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        currencies: (json['currencies'] as List)
            .map((e) => CurrencyPrice.fromJson(e as Map<String, dynamic>))
            .toList(),
        cryptos: (json['cryptos'] as List)
            .map((e) => CryptoPrice.fromJson(e as Map<String, dynamic>))
            .toList(),
        preciousMetals: (json['preciousMetals'] as List)
            .map((e) => PreciousMetalPrice.fromJson(e as Map<String, dynamic>))
            .toList(),
        stocks: (json['stocks'] as List)
            .map((e) => StockPrice.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class CurrencyPrice {
  final String symbol;
  final double buyingPrice;
  final double sellingPrice;
  final int unit;

  const CurrencyPrice({
    required this.symbol,
    required this.buyingPrice,
    required this.sellingPrice,
    required this.unit,
  });

  // TCMB bazı dövizleri 100'lük birimle verir (JPY gibi).
  // Birim başına gerçek TL fiyatı için ikiye bölüp ortalamasını alıyoruz.
  double get priceInTry => (buyingPrice + sellingPrice) / 2 / unit;

  factory CurrencyPrice.fromJson(Map<String, dynamic> json) => CurrencyPrice(
        symbol: json['currencyCode'] as String,
        buyingPrice: (json['buyingPrice'] as num).toDouble(),
        sellingPrice: (json['sellingPrice'] as num).toDouble(),
        unit: (json['unit'] as num).toInt(),
      );
}

class CryptoPrice {
  final String symbol;
  final double priceInUsd;
  final double priceInTry;

  const CryptoPrice({
    required this.symbol,
    required this.priceInUsd,
    required this.priceInTry,
  });

  factory CryptoPrice.fromJson(Map<String, dynamic> json) => CryptoPrice(
        symbol: json['symbol'] as String,
        priceInUsd: (json['priceInUsd'] as num).toDouble(),
        priceInTry: (json['priceInTry'] as num).toDouble(),
      );
}

class PreciousMetalPrice {
  final String metalType;
  final double pricePerGram;
  final double pricePerOunce;

  const PreciousMetalPrice({
    required this.metalType,
    required this.pricePerGram,
    required this.pricePerOunce,
  });

  factory PreciousMetalPrice.fromJson(Map<String, dynamic> json) => PreciousMetalPrice(
        metalType: json['metalType'] as String,
        pricePerGram: (json['pricePerGram'] as num).toDouble(),
        pricePerOunce: (json['pricePerOunce'] as num).toDouble(),
      );
}

class StockPrice {
  final String symbol;
  final String name;
  final String exchange;
  final double priceInUsd;
  final double priceInTry;

  const StockPrice({
    required this.symbol,
    required this.name,
    required this.exchange,
    required this.priceInUsd,
    required this.priceInTry,
  });

  factory StockPrice.fromJson(Map<String, dynamic> json) => StockPrice(
        symbol: json['symbol'] as String,
        name: json['name'] as String,
        exchange: json['exchange'] as String,
        priceInUsd: (json['priceInUsd'] as num).toDouble(),
        priceInTry: (json['priceInTry'] as num).toDouble(),
      );
}
