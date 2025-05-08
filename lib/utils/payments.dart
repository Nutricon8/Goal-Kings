import 'dart:convert';
import 'dart:math';
import 'package:goalgenius/models/pesapal_order.dart';
import 'package:goalgenius/utils/constants.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

/// Generate unique order ID with date + random suffix
String generateOrderIdWithDate() {
  final now = DateTime.now();
  final datePart = DateFormat('yyyyMMddHHmmss').format(now);
  final uniqueSuffix = Random().nextInt(1000).toString().padLeft(3, '0');
  return '$datePart$uniqueSuffix';
}

/// Request Pesapal token
Future<String?> requestPesapalToken() async {
  final url = Uri.parse("https://pay.pesapal.com/v3/api/Auth/RequestToken");

  final response = await http.post(
    url,
    headers: {"Accept": "application/json", "Content-Type": "application/json"},
    body: jsonEncode({
      "consumer_key": consumerKey,
      "consumer_secret": consumerSecret,
    }),
  );

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    return data['token'];
  } else {
    print("Token error: ${response.body}");
    return null;
  }
}

/// Register IPN URL
Future<String?> registerIpn(String bearerToken, String ipnUrl) async {
  final url = Uri.parse("https://pay.pesapal.com/v3/api/URLSetup/RegisterIPN");

  final response = await http.post(
    url,
    headers: {
      "Accept": "application/json",
      "Content-Type": "application/json",
      "Authorization": "Bearer $bearerToken",
    },
    body: jsonEncode({"url": ipnUrl, "ipn_notification_type": "GET"}),
  );

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    return data['ipn_id'];
  } else {
    print("IPN error: ${response.body}");
    return null;
  }
}

/// Submit Order Request
Future<PesapalOrder?> submitOrder({
  required String bearerToken,
  required String ipnId,
  required String amount,
  required String currency,
  required String countryCode,
  required String callbackUrl,
  required String description,
}) async {
  final url = Uri.parse(
    "https://pay.pesapal.com/v3/api/Transactions/SubmitOrderRequest",
  );

  final response = await http.post(
    url,
    headers: {
      "Accept": "application/json",
      "Content-Type": "application/json",
      "Authorization": "Bearer $bearerToken",
    },
    body: jsonEncode({
      "id": generateOrderIdWithDate(),
      "currency": currency,
      "amount": amount,
      "description": description,
      "callback_url": callbackUrl,
      "notification_id": ipnId,
      "billing_address": {"country_code": countryCode},
    }),
  );

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    return PesapalOrder.fromJson(data);
  } else {
    print("Submit order failed: ${response.body}");
    return null;
  }
}

/// Check Transaction Status
Future<Map<String, dynamic>?> checkTransactionStatus({
  required String orderTrackingId,
}) async {
  final token = await requestPesapalToken();
  if (token == null) return null;

  final url = Uri.parse(
    "https://pay.pesapal.com/v3/api/Transactions/GetTransactionStatus?orderTrackingId=$orderTrackingId",
  );

  final response = await http.get(
    url,
    headers: {"Accept": "application/json", "Authorization": "Bearer $token"},
  );

  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  } else {
    print("Status error: ${response.body}");
    return null;
  }
}
