class BkashInitiateResponse {
  final String? paymentID;
  final String? bkashURL;
  final String? callbackURL;
  final String? successCallbackURL;
  final String? failureCallbackURL;
  final String? cancelledCallbackURL;
  final String? amount;
  final String? intent;
  final String? currency;
  final String? paymentCreateTime;
  final String? transactionStatus;
  final String? merchantInvoiceNumber;
  final String? statusCode;
  final String? statusMessage;

  BkashInitiateResponse({
    this.paymentID,
    this.bkashURL,
    this.callbackURL,
    this.successCallbackURL,
    this.failureCallbackURL,
    this.cancelledCallbackURL,
    this.amount,
    this.intent,
    this.currency,
    this.paymentCreateTime,
    this.transactionStatus,
    this.merchantInvoiceNumber,
    this.statusCode,
    this.statusMessage,
  });

  factory BkashInitiateResponse.fromJson(Map<String, dynamic> json) {
    return BkashInitiateResponse(
      paymentID: json['paymentID']?.toString(),
      bkashURL: json['bkashURL']?.toString(),
      callbackURL: json['callbackURL']?.toString(),
      successCallbackURL: json['successCallbackURL']?.toString(),
      failureCallbackURL: json['failureCallbackURL']?.toString(),
      cancelledCallbackURL: json['cancelledCallbackURL']?.toString(),
      amount: json['amount']?.toString(),
      intent: json['intent']?.toString(),
      currency: json['currency']?.toString(),
      paymentCreateTime: json['paymentCreateTime']?.toString(),
      transactionStatus: json['transactionStatus']?.toString(),
      merchantInvoiceNumber: json['merchantInvoiceNumber']?.toString(),
      statusCode: json['statusCode']?.toString(),
      statusMessage: json['statusMessage']?.toString(),
    );
  }
}
