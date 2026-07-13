import 'package:flutter/material.dart';

class PaymentResultScreen extends StatelessWidget {
  final bool isSuccess;
  final String paymentId;
  final String amount;
  final String invoiceRef;
  final String message;
  final String trxId;
  final String paymentExecTime;

  const PaymentResultScreen({
    super.key,
    required this.isSuccess,
    required this.paymentId,
    required this.amount,
    required this.invoiceRef,
    this.message = '',
    this.trxId = '',
    this.paymentExecTime = '',
  });

  String _formatDate(String isoDate) {
    if (isoDate.isEmpty) return '';
    try {
      // Expecting "2026-07-13T13:59:24:290 GMT+0600"
      final parts = isoDate.split('T');
      if (parts.length >= 2) {
        final datePart = parts[0];
        final timeParts = parts[1].split(' ');
        final timePart = timeParts[0].split('.')[0].split(':').take(2).join(':'); // Just HH:MM
        
        final dt = DateTime.parse('$datePart $timePart');
        final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
        final ampm = dt.hour >= 12 ? 'PM' : 'AM';
        var hour = dt.hour > 12 ? dt.hour - 12 : dt.hour;
        if (hour == 0) hour = 12;
        
        return '${dt.day} ${months[dt.month - 1]} ${dt.year}, ${hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} $ampm';
      }
      return isoDate;
    } catch (e) {
      return isoDate; // Fallback to raw string
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = isSuccess ? Colors.green : Colors.red;
    final icon = isSuccess ? Icons.check_circle : Icons.cancel;
    final title = isSuccess ? 'Payment Successful' : 'Payment Failed';

    return Scaffold(
      backgroundColor: Colors.grey[50], // Slightly off-white background
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontSize: 18)),
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false, // Prevent going back without button
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
            child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 80, color: color),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              if (message.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, color: Colors.black54),
                ),
              ],
              const SizedBox(height: 32),
              Card(
                elevation: 2,
                shadowColor: Colors.black12,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      if (trxId.isNotEmpty) ...[
                        _buildInfoRow('Transaction ID', trxId),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12.0),
                          child: Divider(height: 1, color: Colors.black12),
                        ),
                      ],
                      _buildInfoRow('Amount', '৳$amount', isHighlight: true),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12.0),
                        child: Divider(height: 1, color: Colors.black12),
                      ),
                      _buildInfoRow('Invoice Ref', invoiceRef),
                      if (paymentExecTime.isNotEmpty) ...[
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12.0),
                          child: Divider(height: 1, color: Colors.black12),
                        ),
                        _buildInfoRow('Time', _formatDate(paymentExecTime)),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pink,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(context, isSuccess);
                  },
                  child: Text(
                    isSuccess ? 'Back to Shop' : 'Try Again',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isHighlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: Colors.black54, fontWeight: FontWeight.w500),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isHighlight ? FontWeight.w800 : FontWeight.w600,
              color: isHighlight ? Colors.pink : Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}
