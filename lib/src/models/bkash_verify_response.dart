class BkashVerifyResponse {
  final String? status;
  final String? message;
  final String? paymentID;
  final String? trxID;
  final String? msisdn;
  final String? invoiceNumber;
  final String? paymentExecTime;
  final String? statusCode;
  final String? statusMessage;

  BkashVerifyResponse({
    this.status,
    this.message,
    this.paymentID,
    this.trxID,
    this.msisdn,
    this.invoiceNumber,
    this.paymentExecTime,
    this.statusCode,
    this.statusMessage,
  });

  factory BkashVerifyResponse.fromJson(Map<String, dynamic> json) {
    return BkashVerifyResponse(
      status: json['status']?.toString(),
      message: json['message']?.toString(),
      paymentID: json['paymentID']?.toString(),
      trxID: json['trxID']?.toString(),
      msisdn: json['msisdn']?.toString(),
      invoiceNumber: json['invoiceNumber']?.toString(),
      paymentExecTime: json['paymentExecTime']?.toString(),
      statusCode: json['statusCode']?.toString(),
      statusMessage: json['statusMessage']?.toString(),
    );
  }
}
