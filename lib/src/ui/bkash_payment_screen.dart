import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:http/http.dart' as http;

import '../models/bkash_verify_response.dart';
import '../services/bkash_service.dart';
import 'payment_result_screen.dart';

class BkashPaymentScreen extends StatefulWidget {
  final String amount;
  final String intent;
  final String reference;
  final bool isWeb;

  const BkashPaymentScreen({
    super.key, 
    required this.amount, 
    this.intent = 'sale', 
    this.reference = 'TestInvoice001',
    this.isWeb = false,
  });

  @override
  State<BkashPaymentScreen> createState() => _BkashPaymentScreenState();
}

class _BkashPaymentScreenState extends State<BkashPaymentScreen> {
  final BkashService _bkashService = BkashService();
  late WebViewController _webViewController;
  bool _isLoading = true;
  String? _paymentID;

  @override
  void initState() {
    super.initState();
    _initPayment();
  }

  Future<void> _initPayment() async {
    try {
      final response = await _bkashService.initiatePayment(
        widget.amount, 
        widget.reference,
        isWeb: widget.isWeb,
      );

      final bkashURL = response.bkashURL;
      _paymentID = response.paymentID;

      if (bkashURL != null) {
        _initWebView(bkashURL);
      } else {
        _showError('Failed to get bKash URL');
      }
    } catch (e) {
      _showError('Error initializing payment: $e');
    }
  }

  void _initWebView(String url) {
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
          },
          onNavigationRequest: (NavigationRequest request) async {
            if (request.url.startsWith('https://oracleapex.com/ords/igs_web/bkash_auth/create_payment') ||
                request.url.startsWith('https://oracleapex.com/ords/igs_web/bkash_auth/execute_payment')) {
              
              if (widget.isWeb) {
                // Manually fetch the HTML and load it via loadHtmlString
                // This forces the WebView to render the HTML visually even if the backend returns the wrong Content-Type
                final targetUrl = request.url.replaceAll('/create_payment', '/execute_payment');
                try {
                  final response = await http.get(Uri.parse(targetUrl));
                  if (mounted) {
                     _webViewController.loadHtmlString(response.body);
                  }
                } catch (e) {
                   _showError('Failed to load web receipt: $e');
                }
                return NavigationDecision.prevent;
              } else {
                if (request.url.startsWith('https://oracleapex.com/ords/igs_web/bkash_auth/create_payment')) {
                  _handleCallback(request.url);
                  return NavigationDecision.prevent;
                }
              }
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(url));
  }

  Future<void> _handleCallback(String url) async {
    final uri = Uri.parse(url);
    final status = uri.queryParameters['status'];

    if (status == 'success') {
      setState(() {
        _isLoading = true;
      });
      try {
        final verifyResponse = await _bkashService.verifyPayment(url);
        if (verifyResponse.status == 'success' || verifyResponse.statusCode == '0000') {
          _showSuccess(verifyResponse);
        } else {
          _showError(verifyResponse.message ?? 'Payment Verification Failed');
        }
      } catch (e) {
        _showError('Error verifying payment: $e');
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    } else if (status == 'cancel') {
      Navigator.pop(context, false);
    } else if (status == 'failure') {
      _showError('Payment failed');
    } else {
      _showError('Unknown callback status');
    }
  }

  Future<void> _showError(String message) async {
    if (!mounted) return;
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentResultScreen(
          isSuccess: false,
          paymentId: _paymentID ?? 'N/A',
          amount: widget.amount,
          invoiceRef: widget.reference,
          message: message,
        ),
      ),
    );
    if (!mounted) return;
    Navigator.pop(context, result);
  }

  Future<void> _showSuccess(BkashVerifyResponse response) async {
    if (!mounted) return;
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentResultScreen(
          isSuccess: true,
          paymentId: response.paymentID ?? _paymentID ?? 'N/A',
          amount: widget.amount,
          invoiceRef: response.invoiceNumber ?? widget.reference,
          message: response.message ?? 'Payment Successful!',
          trxId: response.trxID ?? '',
          paymentExecTime: response.paymentExecTime ?? '',
        ),
      ),
    );
    if (!mounted) return;
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('bKash Payment'), backgroundColor: Colors.pink, foregroundColor: Colors.white),
      body: Stack(
        children: [
          if (_paymentID != null) WebViewWidget(controller: _webViewController),
          if (_isLoading) const Center(child: CircularProgressIndicator(color: Colors.pink)),
        ],
      ),
    );
  }
}
