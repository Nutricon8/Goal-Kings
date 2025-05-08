import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:goalgenius/screens/plans_screen.dart';
import 'package:goalgenius/utils/constants.dart';
import 'package:goalgenius/utils/payments.dart';
import 'package:goalgenius/utils/user_data_service.dart';
import 'package:goalgenius/screens/payments_screen.dart';
import 'package:goalgenius/widgets/faded_divider.dart';

class PlanCard extends StatelessWidget {
  final bool isPopular;
  final String billing;
  final double charge;

  const PlanCard({
    this.isPopular = false,
    required this.charge,
    required this.billing,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    void showLoadingDialog(BuildContext context) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (context) => Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    const SizedBox(width: 20),
                    const Text("Processing..."),
                  ],
                ),
              ),
            ),
      );
    }

    void makePesapalPayment() async {
      showLoadingDialog(context); // Show loader

      final token = await requestPesapalToken();
      if (token == null) return;

      final ipnId = await registerIpn(token, "https://goalgenius.onrender.com");
      if (ipnId == null) return;

      final order = await submitOrder(
        bearerToken: token,
        ipnId: ipnId,
        amount: charge.toStringAsFixed(2),
        currency: "KES",
        countryCode: "KE",
        callbackUrl: "https://goalgenius.onrender.com",
        description: "$billing Plan",
      );

      Navigator.pop(context); // Close loader

      if (order != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (_) => PaymentsScreen(
                  iframeUrl: order.redirectUrl, // The iframe URL
                  orderTrackingId: order.orderTrackingId, // Order tracking ID
                  onPaymentCompleted: (status) async {
                    final now = DateTime.now().toUtc();
                    late DateTime endDate;

                    switch (billing) {
                      case "Weekly":
                        endDate = now.add(const Duration(days: 7));
                        break;
                      case "Monthly":
                        endDate = DateTime.utc(
                          now.year,
                          now.month + 1,
                          now.day,
                        );
                        break;
                      case "Yearly":
                        endDate = DateTime.utc(
                          now.year + 1,
                          now.month,
                          now.day,
                        );
                        break;
                      default:
                        endDate = now; // fallback in case billing is unknown
                    }

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Transaction Successful!"),
                        duration: Duration(seconds: 2),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );

                    await UserDataService()
                        .updateUserField(currentUser?.email, "subscription", {
                          'plan': billing,
                          'startDate': now.toIso8601String(),
                          'endDate': endDate.toIso8601String(),
                        })
                        .then((_) async {
                          await UserDataService().updateUserField(
                            currentUser?.email,
                            "isPremium",
                            true,
                          );
                        });
                    // Wait for 2 seconds before navigating back
                    await Future.delayed(Duration(seconds: 2));
                    Navigator.pop(context);
                  },
                ),
          ),
        );
      }
    }

    return Card(
      margin: EdgeInsets.all(4), // Remove spacing between cards
      clipBehavior: Clip.hardEdge,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.0),
        side: BorderSide(
          color: Colors.grey, // Grey border
          width: .5, // Border width
        ),
      ),

      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Colors.transparent, Colors.purpleAccent.withOpacity(0.2)],
          ),
        ),
        child: InkWell(
          onTap: () {
            makePesapalPayment();
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // First Row (Competition and Date)
              Padding(
                padding: EdgeInsets.all(12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "$billing Billing",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Colors.transparent,
                            Colors.green.withOpacity(0.2),
                          ],
                        ),
                        border: Border.all(color: Colors.grey, width: 0.5),
                        borderRadius: BorderRadius.circular(4.0),
                      ),
                      child: Card(
                        color: Colors.transparent,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4.0),
                        ),
                        child: Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "$charge KES",
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              SizedBox(width: 4),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              FadedDivider(fadeWidth: 40),

              // Second Row (Home Team and Score)
              Padding(
                padding: EdgeInsets.all(12.0), // Adjust padding
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "First day is free",
                          overflow: TextOverflow.ellipsis, // Prevents overflow
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "First 3 days are free",
                          overflow: TextOverflow.ellipsis, // Prevents overflow
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                    isPopular
                        ? Container(
                          margin: EdgeInsets.all(4.0),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                Colors.green.withOpacity(0.2),
                                Colors.purpleAccent.withOpacity(0.2),
                              ],
                            ),
                            border: Border.all(color: Colors.grey, width: 0.5),
                            borderRadius: BorderRadius.circular(4.0),
                          ),
                          child: Card(
                            color: Colors.transparent,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4.0),
                            ),
                            clipBehavior: Clip.hardEdge,
                            child: Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "MOST POPULAR",
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  SizedBox(width: 4),
                                ],
                              ),
                            ),
                          ),
                        )
                        : SizedBox.shrink(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
