class PesapalOrder {
  final String redirectUrl;
  final String orderTrackingId;

  PesapalOrder({required this.redirectUrl, required this.orderTrackingId});

  factory PesapalOrder.fromJson(Map<String, dynamic> json) {
    return PesapalOrder(
      redirectUrl: json['redirect_url'],
      orderTrackingId: json['order_tracking_id'],
    );
  }
}
