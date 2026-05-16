import 'dart:convert';
import 'package:http/http.dart' as http;
import '../data/api_models.dart';

class ApiClient {
  static const baseUrl = 'http://localhost:5238';

  // TODO: auth eklenince burası TokenStorage'dan okunacak
  static const _devToken =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxYmE0MzU4OC1hNjQ5LTRhZDUtYTllYy0zYzRkZTlkNjkxOTUiLCJlbWFpbCI6InRlc3RAdGVzdC5jb20iLCJ1bmlxdWVfbmFtZSI6InRlc3R1c2VyIiwianRpIjoiYjI4NWE0NzgtYmQ1NC00ZTUwLThjZDQtYzJjMDZiZWQ0MWU5IiwiZXhwIjoxNzc4OTQ5ODE4LCJpc3MiOiJQb3J0Zm9saW9UcmFja2VyIiwiYXVkIjoiUG9ydGZvbGlvVHJhY2tlckFwcCJ9.a5WExQcvoaR-7oQclg_oIOu0CyfY4Equx0I_xbGZaDs';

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
      return list.map((e) => PortfolioItem.fromJson(e as Map<String, dynamic>)).toList();
    }

    throw Exception('Portföy alınamadı. HTTP ${response.statusCode}');
  }

  Future<List<AssetItem>> getAssets() async {
    final uri = Uri.parse('$baseUrl/api/assets');
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final list = jsonDecode(response.body) as List;
      return list.map((e) => AssetItem.fromJson(e as Map<String, dynamic>)).toList();
    }

    throw Exception('Varlıklar alınamadı. HTTP ${response.statusCode}');
  }

  Future<void> addAsset({required int assetId, required double amount}) async {
    final uri = Uri.parse('$baseUrl/api/portfolio/assets');
    final response = await _client.post(
      uri,
      headers: _authHeaders,
      body: jsonEncode({'assetId': assetId, 'amount': amount}),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Varlık eklenemedi. HTTP ${response.statusCode}');
    }
  }
}
