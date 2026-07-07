import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class BkashService {
  static const String _baseUrl = 'https://tokenized.sandbox.bka.sh/v1.2.0-beta';
  static const String _appKey = '0vWQuCRGiUX7EPVjQDr0EUAYtc';
  static const String _appSecret = 'jcUNPBgbcqEDedNKdvE4G1cAK7D3hCjmJccNPZZBq96QIxxwAMEx';
  static const String _username = '01770618567';
  static const String _password = 'D7DaC<*E*eG';

  /// Grant API must be called once within an hour.
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedToken = prefs.getString('bkash_id_token');
    final tokenTimestamp = prefs.getInt('bkash_token_timestamp') ?? 0;

    final currentTime = DateTime.now().millisecondsSinceEpoch;
    // 1 hour = 3600000 ms, minus 1 minute buffer
    if (cachedToken != null && (currentTime - tokenTimestamp) < 3540000) {
      return cachedToken;
    }

    final url = Uri.parse('$_baseUrl/tokenized/checkout/token/grant');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'username': _username,
        'password': _password,
      },
      body: jsonEncode({
        'app_key': _appKey,
        'app_secret': _appSecret,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final idToken = data['id_token'];
      if (idToken != null) {
        await prefs.setString('bkash_id_token', idToken);
        await prefs.setInt('bkash_token_timestamp', currentTime);
        return idToken;
      }
    }
    throw Exception('Failed to get bKash token: ${response.body}');
  }

  /// Create Payment
  Future<Map<String, dynamic>> createPayment(String amount, String intent, String reference) async {
    final token = await getToken();
    final url = Uri.parse('$_baseUrl/tokenized/checkout/create');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': token!,
        'x-app-key': _appKey,
      },
      body: jsonEncode({
        'mode': '0011',
        'payerReference': ' ',
        'callbackURL': 'http://localhost/bkash-callback', // Used for WebView interception
        'amount': amount,
        'currency': 'BDT',
        'intent': intent,
        'merchantInvoiceNumber': reference,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to create payment: ${response.body}');
  }

  /// Execute Payment
  Future<Map<String, dynamic>> executePayment(String paymentID) async {
    final token = await getToken();
    final url = Uri.parse('$_baseUrl/tokenized/checkout/execute');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': token!,
        'x-app-key': _appKey,
      },
      body: jsonEncode({
        'paymentID': paymentID,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to execute payment: ${response.body}');
  }

  /// Query Payment
  Future<Map<String, dynamic>> queryPayment(String paymentID) async {
    final token = await getToken();
    final url = Uri.parse('$_baseUrl/tokenized/checkout/payment/status');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': token!,
        'x-app-key': _appKey,
      },
      body: jsonEncode({
        'paymentID': paymentID,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to query payment: ${response.body}');
  }
}
