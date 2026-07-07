import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../services/bkash_service.dart';

class BkashPaymentScreen extends StatefulWidget {
  final String amount;
  final String intent;
  final String reference;

  const BkashPaymentScreen({
    super.key,
    required this.amount,
    this.intent = 'sale',
    this.reference = 'TestInvoice001',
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
      final response = await _bkashService.createPayment(
        widget.amount,
        widget.intent,
        widget.reference,
      );

      final bkashURL = response['bkashURL'];
      _paymentID = response['paymentID'];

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
          onNavigationRequest: (NavigationRequest request) {
            if (request.url.startsWith('http://localhost/bkash-callback')) {
              _handleCallback(request.url);
              return NavigationDecision.prevent;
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
    final paymentID = uri.queryParameters['paymentID'];

    if (status == 'success' && paymentID != null) {
      _executePayment(paymentID);
    } else if (status == 'cancel') {
      Navigator.pop(context, false);
    } else if (status == 'failure') {
      _showError('Payment failed');
    } else {
      _showError('Unknown callback status');
    }
  }

  Future<void> _executePayment(String paymentID) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await _bkashService.executePayment(paymentID).timeout(
        const Duration(seconds: 30),
        onTimeout: () async {
          // If execute times out, query the payment status
          return await _bkashService.queryPayment(paymentID);
        },
      );

      final statusCode = response['statusCode'];
      final transactionStatus = response['transactionStatus'];
      final statusMessage = response['statusMessage'];

      if (statusCode == '0000' && transactionStatus == 'Completed') {
        _showSuccess('Payment Successful!');
      } else {
        _showError(statusMessage ?? 'Payment Failed');
      }
    } catch (e) {
      _showError('Error executing payment: $e');
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Payment Failure'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // close dialog
              Navigator.pop(context, false); // close screen, return false
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showSuccess(String message) {
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Payment Success'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // close dialog
              Navigator.pop(context, true); // close screen, return true
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('bKash Payment'),
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          if (_paymentID != null) WebViewWidget(controller: _webViewController),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(color: Colors.pink),
            ),
        ],
      ),
    );
  }
}
