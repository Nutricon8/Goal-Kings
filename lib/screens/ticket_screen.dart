import 'package:flutter/material.dart';
import 'package:goalgenius/ads/banner.dart';
import 'package:goalgenius/ads/rewarded.dart';
import 'package:goalgenius/models/tip.dart';
import 'package:goalgenius/utils/navigation_util.dart';
import 'package:goalgenius/widgets/custom_filled_button.dart';
import 'package:goalgenius/widgets/custom_image.dart';
import 'package:goalgenius/widgets/custom_outlined_button.dart';
import 'package:goalgenius/widgets/faded_divider.dart';
import 'package:goalgenius/widgets/match_card.dart';
import 'package:goalgenius/widgets/social_icons.dart';
import 'package:intl/intl.dart';

class TicketScreen extends StatefulWidget {
  final bool userPremium;
  final bool isPremium;
  final List<Tip> games;
  final double odds;

  const TicketScreen({
    required this.userPremium,
    required this.isPremium,
    required this.games,
    required this.odds,
    super.key,
  });

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  final RewardedAdHelper rewardedAdHelper = RewardedAdHelper();
  bool canView = false;

  @override
  void initState() {
    super.initState();
    rewardedAdHelper.loadAd();
    canView = widget.userPremium;
  }

  @override
  Widget build(BuildContext context) {
    String formattedOdds = widget.odds.toStringAsFixed(2);

    final groupedTips = _groupTipsByType(widget.games);

    final DateFormat inputFormat = DateFormat('M/d/yyyy');
    final DateTime parsedDate = inputFormat.parse(widget.games.first.date);

    // Get today's date (with time stripped)
    final DateTime today = DateTime.now();
    final DateTime onlyToday = DateTime(today.year, today.month, today.day);
    final DateTime onlyParsed = DateTime(
      parsedDate.year,
      parsedDate.month,
      parsedDate.day,
    );

    // Check if the parsed date is in the past compared to today
    final bool isPast = onlyParsed.isBefore(onlyToday);

    // Convert to "7th May 2025"
    String formattedDate = formatFriendlyDate(parsedDate);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () async {
            Navigator.pop(context);
          },
        ),
        title: Text("Ticket"),
        centerTitle: true,
        actions: [IconButton(icon: const Icon(Icons.share), onPressed: () {})],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child:
            !canView
                ? Column(
                  children: [
                    Expanded(
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              CustomImage(
                                imageString: "assets/logo.png",
                                width: 32,
                                height: 32,
                              ),
                              FadedDivider(
                                color: Colors.grey,
                                thickness: 1,
                                height: 1,
                                fadeWidth: 40,
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.isPremium
                                            ? "👑 VIP TICKET💎"
                                            : "⚽ FREE SELECTIONS",
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        "📦${widget.games.length} matches",
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        "🚀${formattedOdds} total odds",
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Container(
                                    width: 41.0,
                                    height: 20.0,
                                    decoration: BoxDecoration(
                                      color:
                                          Colors
                                              .red, // Set the background color to red
                                      borderRadius: BorderRadius.circular(
                                        20.0,
                                      ), // Set the border radius
                                    ),
                                    child: Center(
                                      child: Text(
                                        !isPast
                                            ? "TBD"
                                            : "${widget.games.where((tip) => tip.won.toLowerCase() == 'won').length}/${widget.games.length}",
                                        style: TextStyle(
                                          color:
                                              Colors
                                                  .white, // Text color to contrast with the red background
                                          fontWeight: FontWeight.bold,
                                          fontSize:
                                              12.0, // Adjust font size if needed
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              FadedDivider(
                                color: Colors.grey,
                                thickness: 1,
                                height: 1,
                                fadeWidth: 40,
                              ),
                              widget.isPremium
                                  ? CustomFilledButton(
                                    text: "Unlock With VIP Membership",
                                    onPressed:
                                        () => {conditionalNavigation(context)},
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
                                      SizedBox(height: 12),
                                      FadedDivider(
                                        color: Colors.grey,
                                        thickness: 1,
                                        height: 1,
                                        fadeWidth: 40,
                                      ),
                                      SizedBox(height: 12),
                                      CustomFilledButton(
                                        text: "Unlock With VIP Membership",
                                        onPressed:
                                            () => {
                                              conditionalNavigation(context),
                                            },
                                      ),
                                    ],
                                  ),

                              FadedDivider(
                                color: Colors.grey,
                                thickness: 1,
                                height: 1,
                                fadeWidth: 40,
                              ),
                              Text(
                                "Date: $formattedDate",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    SocialIcons(),
                    const SizedBox(height: 12),
                    Text(
                      "Everyone is free to choose their match picks! To increase your odds, consider selecting a higher risk level. For the latest updates, live sessions, and expert tips, be sure to follow us on social media!",
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                    const SizedBox(height: 12),
                    !widget.userPremium ? BannerAdWidget() : SizedBox.shrink(),
                  ],
                )
                : groupedTips.isEmpty
                ? const Center(child: Text('No tips available for this date'))
                : ListView(
                  children:
                      groupedTips.entries.map((entry) {
                        final type = entry.key;
                        final tipsOfType = entry.value;
                        const Map<String, String> typeLabels = {
                          '1X2': 'WDW (1X2)',
                          'CS': 'Goals (CS)',
                          'GG': 'BTTS (GG/NG)',
                          'OV_UN': 'TOTAL (OV/UN)',
                          'DC': 'DC 1X2',
                        };

                        final displayType = typeLabels[type] ?? type;

                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 4.0,
                            horizontal: 8.0,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(height: 4),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  displayType,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              ...tipsOfType.map(
                                (tip) => MatchCard(
                                  tip: tip,
                                  isPremium: widget.userPremium,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                ),
      ),
    );
  }

  // Helper to format date with ordinal suffix
  String formatFriendlyDate(DateTime date) {
    String day = date.day.toString();
    String suffix = getDaySuffix(date.day);
    String month = DateFormat('MMMM').format(date); // Full month
    String year = date.year.toString();

    return '$day$suffix $month $year';
  }

  // Helper to get the ordinal suffix
  String getDaySuffix(int day) {
    if (day >= 11 && day <= 13) return 'th';
    switch (day % 10) {
      case 1:
        return 'st';
      case 2:
        return 'nd';
      case 3:
        return 'rd';
      default:
        return 'th';
    }
  }

  Map<String, List<Tip>> _groupTipsByType(List<Tip> tips) {
    Map<String, List<Tip>> grouped = {};
    for (var tip in tips) {
      if (!grouped.containsKey(tip.type)) {
        grouped[tip.type] = [];
      }
      grouped[tip.type]!.add(tip);
    }
    return grouped;
  }
}
