import 'dart:convert';
import 'package:http/http.dart' as http;
import '../data/api_models.dart';
export '../data/api_models.dart' show PortfolioSummary;

class ApiClient {
  static const baseUrl = 'http://localhost:5238';

  // TODO: auth eklenince burası TokenStorage'dan okunacak
  static const _devToken =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxYmE0MzU4OC1hNjQ5LTRhZDUtYTllYy0zYzRkZTlkNjkxOTUiLCJlbWFpbCI6InRlc3RAdGVzdC5jb20iLCJ1bmlxdWVfbmFtZSI6InRlc3R1c2VyIiwianRpIjoiNTI0MzFjMDMtZTNlMC00MTExLWEwYjktNzg2MzdhODg1N2M2IiwiZXhwIjoxNzc5MDU2MDEwLCJpc3MiOiJQb3J0Zm9saW9UcmFja2VyIiwiYXVkIjoiUG9ydGZvbGlvVHJhY2tlckFwcCJ9.bM53yETUjfScPRy2z1QFkctaWykZZfhqEvaTULnnGRA';

  final http.Client _client;

  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  Map<String, String> get _authHeaders => {
    'Authorization': 'Bearer $_devToken',
    'Content-Type': 'application/json',
  };

  Future<PriceResponse> getPrices() async {
    final uri = Uri.parse('$baseUrl/api/prices?baseCurrency=TRY');
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return PriceResponse.fromJson(json);
    }

    throw Exception('Fiyatlar alınamadı. HTTP ${response.statusCode}');
  }

  Future<List<PortfolioItem>> getPortfolio() async {
    final uri = Uri.parse('$baseUrl/api/portfolio');
    final response = await _client.get(uri, headers: _authHeaders);

    if (response.statusCode == 200) {
      final list = jsonDecode(response.body) as List;
      return list
          .map((e) => PortfolioItem.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    throw Exception('Portföy alınamadı. HTTP ${response.statusCode}');
  }

  Future<List<AssetItem>> getAssets() async {
    final uri = Uri.parse('$baseUrl/api/assets');
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final list = jsonDecode(response.body) as List;
      return list
          .map((e) => AssetItem.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    throw Exception('Varlıklar alınamadı. HTTP ${response.statusCode}');
  }

  Future<void> addAsset({required int assetId, required double amount, required double buyPrice}) async {
    final uri = Uri.parse('$baseUrl/api/portfolio/assets');
    final response = await _client.post(
      uri,
      headers: _authHeaders,
      body: jsonEncode({'assetId': assetId, 'amount': amount, 'buyPrice': buyPrice}),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Varlık eklenemedi. HTTP ${response.statusCode}');
    }
  }

  Future<void> buyMore({required String portfolioItemId, required double amount, double? buyPrice}) async {
    final uri = Uri.parse('$baseUrl/api/portfolio/assets/$portfolioItemId/buy');
    final body = <String, dynamic>{'amount': amount};
    if (buyPrice != null) body['buyPrice'] = buyPrice;
    final response = await _client.post(uri, headers: _authHeaders, body: jsonEncode(body));

    if (response.statusCode != 200) {
      throw Exception('Alım yapılamadı. HTTP ${response.statusCode}');
    }
  }

  Future<PortfolioSummary> getSummary() async {
    final uri = Uri.parse('$baseUrl/api/portfolio/summary');
    final response = await _client.get(uri, headers: _authHeaders);

    if (response.statusCode == 200) {
      return PortfolioSummary.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Özet alınamadı. HTTP ${response.statusCode}');
  }

  Future<List<TransactionItem>> getTransactions(String portfolioItemId) async {
    final uri = Uri.parse('$baseUrl/api/portfolio/assets/$portfolioItemId/transactions');
    final response = await _client.get(uri, headers: _authHeaders);

    if (response.statusCode == 200) {
      final list = jsonDecode(response.body) as List;
      return list.map((e) => TransactionItem.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception('İşlem geçmişi alınamadı. HTTP ${response.statusCode}');
  }

  Future<Map<String, dynamic>> sellAsset({required String portfolioItemId, required double amount, double? sellPrice}) async {
    final uri = Uri.parse('$baseUrl/api/portfolio/assets/$portfolioItemId/sell');
    final body = <String, dynamic>{'amount': amount};
    if (sellPrice != null) body['sellPrice'] = sellPrice;
    final response = await _client.post(uri, headers: _authHeaders, body: jsonEncode(body));

    if (response.statusCode != 200) {
      throw Exception('Satış yapılamadı. HTTP ${response.statusCode}');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
