import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../domain/models/product.dart';

abstract class ProductRemoteDataSource {
  Future<List<Product>> getProducts();
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final http.Client client;
  static const String baseUrl = 'https://fakestoreapi.com';

  ProductRemoteDataSourceImpl({http.Client? client})
      : client = client ?? http.Client();

  @override
  Future<List<Product>> getProducts() async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/products'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Request timeout. Please check your internet connection.');
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body) as List<dynamic>;
        
        if (jsonList.isEmpty) {
          return [];
        }
        
        try {
          return jsonList.map((json) => Product.fromJson(json as Map<String, dynamic>)).toList();
        } catch (e) {
          throw InvalidResponseException('Invalid response format from server.');
        }
      } else {
        throw HttpException('Failed to load products. Server returned status code: ${response.statusCode}');
      }
    } on TimeoutException {
      rethrow;
    } on HttpException {
      rethrow;
    } on InvalidResponseException {
      rethrow;
    } catch (e) {
      throw NetworkException('Network error. Please check your internet connection: ${e.toString()}');
    }
  }
}

class TimeoutException implements Exception {
  final String message;
  TimeoutException(this.message);
  
  @override
  String toString() => message;
}

class HttpException implements Exception {
  final String message;
  HttpException(this.message);
  
  @override
  String toString() => message;
}

class NetworkException implements Exception {
  final String message;
  NetworkException(this.message);
  
  @override
  String toString() => message;
}

class InvalidResponseException implements Exception {
  final String message;
  InvalidResponseException(this.message);
  
  @override
  String toString() => message;
}
