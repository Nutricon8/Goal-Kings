import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:goalgenius/ads/rewarded.dart';
import 'package:goalgenius/utils/user_data_service.dart';
import 'package:goalgenius/widgets/custom_outlined_button.dart';
import 'package:goalgenius/widgets/faded_divider.dart';

class AlternativePlans extends StatefulWidget {
  const AlternativePlans({super.key});

  @override
  State<AlternativePlans> createState() => _AlternativePlansState();
}

class _AlternativePlansState extends State<AlternativePlans> {
  final RewardedAdHelper rewardedAdHelper = RewardedAdHelper();
  int adsWatched = 0;
  final currentUser = FirebaseAuth.instance.currentUser;
  @override
  void initState() {
    super.initState();
    rewardedAdHelper.loadAd();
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
        title: const Text('Enjoy VIP Experience'),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Watch Three Ads To Join VIP",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
            ),
            SizedBox(height: 12),
            CustomOutlinedButton(
              text: "Unlock With Free Ads",
              onPressed: () async {
                if (adsWatched >= 3) {
                  final now = DateTime.now().toUtc();
                  late DateTime endDate = now.add(const Duration(days: 1));
                  await UserDataService()
                      .updateUserField(currentUser?.email, "subscription", {
                        'plan': "Daily",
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
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("You Are Upgraded Successfully!"),
                      duration: Duration(seconds: 2),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  setState(() {
                    adsWatched = 0;
                  });

                  // Wait for 2 seconds before navigating back
                  await Future.delayed(Duration(seconds: 2));
                  Navigator.pop(context);
                } else {
                  rewardedAdHelper.showAd(
                    context: context,
                    onRewardEarned: () async {
                      setState(() {
                        adsWatched += 1;
                      });
                    },
                  );
                }
              },
            ),
            SizedBox(height: 12),
            FadedDivider(
              color: Colors.grey,
              thickness: 1,
              height: 1,
              fadeWidth: 40,
            ),
            SizedBox(height: 12),
            Text(
              "Ads Watched: $adsWatched / 3",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
              textAlign: TextAlign.start,
            ),
            SizedBox(height: 12),
            FadedDivider(
              color: Colors.grey,
              thickness: 1,
              height: 1,
              fadeWidth: 40,
            ),
            SizedBox(height: 12),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Enjoy exclusive benefits",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.start,
                ),

                SizedBox(height: 12),
                Text(
                  "Access to Premium Tips & Tickets",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
                ),
                SizedBox(height: 12),
                Text(
                  "Special Notifications",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
                ),
                SizedBox(height: 12),
                Text(
                  "Priority Customer Support",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
