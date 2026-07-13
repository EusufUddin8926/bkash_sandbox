import 'dart:convert';

import 'package:http/http.dart' as http;
import '../models/bkash_initiate_response.dart';

class BkashService {
  /// Initiate Payment via Backend
  Future<BkashInitiateResponse> initiatePayment(String amount, String invoiceNumber) async {
    final url = Uri.parse('https://oracleapex.com/ords/igs_web/bkash_auth/initiate_payment');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: jsonEncode({'amount': amount, 'merchantInvoiceNumber': invoiceNumber}),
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
  Future<bool> verifyPayment(String callbackUrl) async {
    final url = Uri.parse(callbackUrl);
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return true;
    }
    return false;
  }
}
