import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String _baseUrl = "143.198.118.203:8100";
  static const String _user = "test";
  static const String _pass = "test2023";

  static Map<String, String> get _headers {
    String basicAuth = 'Basic ${base64Encode(utf8.encode('$_user:$_pass'))}';
    return {
      'Content-Type': 'application/json',
      'Authorization': basicAuth,
    };
  }

  
  static List<dynamic> _parseList(String responseBody) {
    final decoded = jsonDecode(responseBody);
    
    
    if (decoded is List) {
      return decoded;
    } 
    
    else if (decoded is Map) {
      
      if (decoded.containsKey('data') && decoded['data'] is List) {
        return decoded['data'];
      } else if (decoded.containsKey('productos') && decoded['productos'] is List) {
        return decoded['productos'];
      } else if (decoded.containsKey('results') && decoded['results'] is List) {
        return decoded['results'];
      }
      
      
      return [decoded]; 
    }
    return [];
  }

  // --- PRODUCTOS ---
  static Future<List<dynamic>> getProducts() async {
    try {
      final url = Uri.http(_baseUrl, '/ejemplos/product_list_rest/');
      final response = await http.get(url, headers: _headers).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        return _parseList(response.body); 
      }
      return [];
    } catch (e) {
      print("Error obteniendo productos: $e");
      return [];
    }
  }

  static Future<bool> addProduct(Map<String, dynamic> data) async {
    try {
      final url = Uri.http(_baseUrl, '/ejemplos/product_add_rest/');
      final response = await http.post(url, headers: _headers, body: jsonEncode(data));
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) { return false; }
  }

  static Future<bool> editProduct(Map<String, dynamic> data) async {
    try {
      final url = Uri.http(_baseUrl, '/ejemplos/product_edit_rest/');
      final response = await http.post(url, headers: _headers, body: jsonEncode(data));
      return response.statusCode == 200;
    } catch (e) { return false; }
  }

  static Future<bool> deleteProduct(int id) async {
    try {
      final url = Uri.http(_baseUrl, '/ejemplos/product_del_rest/');
      final response = await http.post(url, headers: _headers, body: jsonEncode({"product_id": id}));
      return response.statusCode == 200;
    } catch (e) { return false; }
  }

  // --- CATEGORIAS ---
  static Future<List<dynamic>> getCategories() async {
    try {
      final url = Uri.http(_baseUrl, '/ejemplos/category_list_rest/');
      final response = await http.get(url, headers: _headers).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        return _parseList(response.body); 
      }
      return [];
    } catch (e) { return []; }
  }

  static Future<bool> addCategory(Map<String, dynamic> data) async {
    try {
      final url = Uri.http(_baseUrl, '/ejemplos/category_add_rest/');
      final response = await http.post(url, headers: _headers, body: jsonEncode(data));
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) { return false; }
  }

  static Future<bool> editCategory(Map<String, dynamic> data) async {
    try {
      final url = Uri.http(_baseUrl, '/ejemplos/category_edit_rest/');
      final response = await http.post(url, headers: _headers, body: jsonEncode(data));
      return response.statusCode == 200;
    } catch (e) { return false; }
  }

  static Future<bool> deleteCategory(int id) async {
    try {
      final url = Uri.http(_baseUrl, '/ejemplos/category_del_rest/');
      final response = await http.post(url, headers: _headers, body: jsonEncode({"category_id": id}));
      return response.statusCode == 200;
    } catch (e) { return false; }
  }

  // --- PROVEEDORES ---
  static Future<List<dynamic>> getProviders() async {
    try {
      final url = Uri.http(_baseUrl, '/ejemplos/provider_list_rest/');
      final response = await http.get(url, headers: _headers).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        return _parseList(response.body); 
      }
      return [];
    } catch (e) { return []; }
  }

  static Future<bool> addProvider(Map<String, dynamic> data) async {
    try {
      final url = Uri.http(_baseUrl, '/ejemplos/provider_add_rest/');
      final response = await http.post(url, headers: _headers, body: jsonEncode(data));
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) { return false; }
  }

  static Future<bool> editProvider(Map<String, dynamic> data) async {
    try {
      final url = Uri.http(_baseUrl, '/ejemplos/provider_edit_rest/');
      final response = await http.post(url, headers: _headers, body: jsonEncode(data));
      return response.statusCode == 200;
    } catch (e) { return false; }
  }

  static Future<bool> deleteProvider(int id) async {
    try {
      final url = Uri.http(_baseUrl, '/ejemplos/provider_del_rest/');
      final response = await http.post(url, headers: _headers, body: jsonEncode({"provider_id": id}));
      return response.statusCode == 200;
    } catch (e) { return false; }
  }
}