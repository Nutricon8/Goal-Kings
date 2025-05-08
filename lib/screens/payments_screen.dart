import 'dart:async';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:goalgenius/utils/payments.dart'; // Import checkTransactionStatus

class PaymentsScreen extends StatefulWidget {
  final String iframeUrl;
  final String orderTrackingId;
  final void Function(String status)? onPaymentCompleted;

  const PaymentsScreen({
    required this.iframeUrl,
    required this.orderTrackingId,
    this.onPaymentCompleted,
    super.key,
  });

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  late final WebViewController _controller;
  Timer? _pollingTimer;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    // Initialize WebView controller
    _controller =
        WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setNavigationDelegate(
            NavigationDelegate(
              onNavigationRequest: (NavigationRequest request) {
                final url = request.url;
                if (url.contains("https://goalgenius.onrender.com")) {
                  handleCallbackUrlHit(url);
                  return NavigationDecision.prevent; // Prevent redirect
                }
                return NavigationDecision.navigate;
              },
            ),
          )
          ..loadRequest(Uri.parse(widget.iframeUrl)); // Load the payment page

    // Start polling the transaction status
    startPollingStatus();
  }

  void startPollingStatus() {
    _pollingTimer = Timer.periodic(Duration(seconds: 5), (timer) async {
      final result = await checkTransactionStatus(
        orderTrackingId: widget.orderTrackingId,
      );

      final status = result?['status'] ?? "UNKNOWN";
      debugPrint("Polling status: $status");

      if (!_completed &&
          (status == "COMPLETED" ||
              status == "FAILED" ||
              status == "INVALID")) {
        _completed = true;
        timer.cancel();
        widget.onPaymentCompleted?.call(status);
      }
    });
  }

  void handleCallbackUrlHit(String url) {
    if (!_completed && url.contains("https://goalgenius.onrender.com")) {
      _completed = true;
      _pollingTimer?.cancel();
      widget.onPaymentCompleted?.call("REDIRECTED");
    }
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text('Payment'),
      ),
      body: WebViewWidget(controller: _controller),
    );
  }
}
