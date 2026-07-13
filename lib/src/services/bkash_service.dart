import 'dart:convert';

import 'package:http/http.dart' as http;
import '../models/bkash_initiate_response.dart';
import '../models/bkash_verify_response.dart';

class BkashService {
  /// Initiate Payment via Backend
  Future<BkashInitiateResponse> initiatePayment(String amount, String invoiceNumber, {bool isWeb = false}) async {
    final url = Uri.parse('https://oracleapex.com/ords/igs_web/bkash_auth/initiate_payment');
    
    final body = <String, dynamic>{
      'amount': amount,
      'merchantInvoiceNumber': invoiceNumber,
    };

    if (isWeb) {
      body['callbackURL'] = 'https://oracleapex.com/ords/igs_web/bkash_auth/execute_payment';
    }

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      try {
        return BkashInitiateResponse.fromJson(jsonDecode(response.body));
      } catch (e) {
        throw Exception('Server returned invalid JSON. Raw response: ${response.body}');
      }
    }
    throw Exception('Failed to initiate payment: ${response.statusCode} - ${response.body}');
  }

  /// Verify Payment via Backend Callback URL
  Future<BkashVerifyResponse> verifyPayment(String callbackUrl) async {
    final url = Uri.parse(callbackUrl);
    final response = await http.get(url);

    if (response.statusCode == 200) {
      try {
        return BkashVerifyResponse.fromJson(jsonDecode(response.body));
      } catch (e) {
        throw Exception('Server returned invalid JSON. Raw response: ${response.body}');
      }
    }
    throw Exception('Failed to verify payment: ${response.statusCode} - ${response.body}');
  }
}
