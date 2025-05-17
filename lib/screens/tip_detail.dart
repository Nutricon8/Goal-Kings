import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:goalgenius/ads/banner.dart';
import 'package:goalgenius/ads/rewarded.dart';
import 'package:goalgenius/models/tip.dart';
import 'package:goalgenius/utils/navigation_util.dart';
import 'package:goalgenius/utils/user_data_service.dart';
import 'package:goalgenius/widgets/custom_appbar.dart';
import 'package:goalgenius/widgets/custom_filled_button.dart';
import 'package:goalgenius/widgets/custom_outlined_button.dart';
import 'package:goalgenius/widgets/faded_divider.dart';
import 'package:goalgenius/widgets/social_icons.dart';

class TipDetail extends StatefulWidget {
  final Tip tip;
  const TipDetail({super.key, required this.tip});

  @override
  State<TipDetail> createState() => _TipDetailState();
}

class _TipDetailState extends State<TipDetail> {
  final RewardedAdHelper rewardedAdHelper = RewardedAdHelper();
  bool canView = false;
  bool isPremium = false;
  final currentUser = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    rewardedAdHelper.loadAd();

    _initUser(); // async logic here
  }

  Future<void> _initUser() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null && user.email != null) {
      await UserDataService().fetchUserData(user.email!);

      if (!mounted) return;

      setState(() {
        // allow viewing if tip is finished or premium status
        canView =
            UserDataService().isPremium || widget.tip.status == "finished";
        isPremium = UserDataService().isPremium;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(tip: widget.tip, canView: canView),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 12),
                FadedDivider(
                  color: Colors.grey,
                  thickness: 1,
                  height: 1,
                  fadeWidth: 40,
                ),
                SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Center(
                            child: Text(
                              "Tip",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                          SizedBox(height: 6),
                          Center(
                            child: Card(
                              margin: EdgeInsets.all(4.0),
                              clipBehavior: Clip.hardEdge,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4.0),
                                side: BorderSide(color: Colors.grey, width: .5),
                              ),
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 6),
                                child: Center(
                                  child:
                                      !canView
                                          ? ImageFiltered(
                                            imageFilter: ImageFilter.blur(
                                              sigmaX: 5,
                                              sigmaY: 5,
                                            ),
                                            child: Text(
                                              widget.tip.pick,
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                          )
                                          : Text(
                                            widget.tip.pick,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    Expanded(
                      child: Column(
                        children: [
                          Center(
                            child: Text(
                              "Odd",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                          SizedBox(height: 6),
                          Card(
                            margin: EdgeInsets.all(4.0),
                            clipBehavior: Clip.hardEdge,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4.0),
                              side: BorderSide(color: Colors.grey, width: .5),
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 6),
                              child: Center(
                                child: Text(
                                  widget.tip.odd,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                FadedDivider(
                  color: Colors.grey,
                  thickness: 1,
                  height: 1,
                  fadeWidth: 40,
                ),
                SizedBox(height: 12),
                !isPremium
                    ? Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 32,
                      ),
                      child:
                          widget.tip.status == "pending"
                              ? Column(
                                spacing: 12,
                                children: [
                                  widget.tip.premium
                                      ? CustomFilledButton(
                                        text: "Unlock With VIP Membership",
                                        onPressed:
                                            () => {
                                              conditionalNavigation(context),
                                            },
                                      )
                                      : Column(
                                        children: [
                                          CustomOutlinedButton(
                                            text: "Unlock With Free Ads",
                                            onPressed: () {
                                              rewardedAdHelper.showAd(
                                                context: context,
                                                onRewardEarned: () {
                                                  setState(() {
                                                    canView = true;
                                                  });
                                                },
                                              );
                                            },
                                          ),
                                          SizedBox(height: 4),
                                          FadedDivider(
                                            color: Colors.purpleAccent,
                                            thickness: 1,
                                            height: 1,
                                            fadeWidth: 60,
                                          ),
                                          SizedBox(height: 4),
                                          CustomFilledButton(
                                            text: "Unlock With VIP Membership",
                                            onPressed:
                                                () => {
                                                  conditionalNavigation(
                                                    context,
                                                  ),
                                                },
                                          ),
                                        ],
                                      ),
                                ],
                              )
                              : CustomFilledButton(
                                text: "Join VIP Membership",
                                onPressed: () {
                                  conditionalNavigation(context);
                                },
                              ),
                    )
                    : SizedBox.shrink(),
                //isPremium ? Expanded(child: SizedBox()) : SizedBox.shrink(),
              ],
            ),
          ),
          SocialIcons(),
          SizedBox(height: 12),
          !isPremium ? BannerAdWidget() : SizedBox.shrink(),
        ],
      ),
    );
  }
}
