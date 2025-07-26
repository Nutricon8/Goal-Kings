import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:goalkings/models/tip.dart';
import 'package:goalkings/screens/tip_detail.dart';
import 'package:goalkings/screens/update_tip_screen.dart';
import 'package:goalkings/utils/theme_provider.dart';
import 'package:goalkings/utils/user_data_service.dart';
import 'package:goalkings/widgets/faded_divider.dart';
import 'package:provider/provider.dart';

class TipCard extends StatelessWidget {
  final Tip tip;
  final bool isPremium;
  const TipCard({required this.tip, required this.isPremium, super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final userDataService = Provider.of<UserDataService>(
      context,
      listen: false,
    );
    return Card(
      margin: EdgeInsets.all(4), // Remove spacing between cards
      clipBehavior: Clip.hardEdge,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: getGradientColors(tip.won, themeProvider.isDarkMode),
          ),
        ),
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => TipDetail(tip: tip)),
            );
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Padding(
                padding: EdgeInsets.only(right: 6.0), // Adjust padding
                child: Row(
                  children: [
                    // Leading: Time Card
                    Container(
                      constraints: const BoxConstraints(minHeight: 60),
                      // Ensure a reasonable height
                      alignment:
                          Alignment.center, // Center time text vertically
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4.0,
                      ), // Adjust padding
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: getTimeGradientColors(tip.won),
                        ),

                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(
                            4,
                          ), // Adjust the radius as needed
                          bottomLeft: Radius.circular(4),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Text(
                            tip.time,
                            style: TextStyle(
                              fontWeight: FontWeight.w400,
                              fontSize: 14.0,
                            ),
                          ),

                          (userDataService.email == "kkibetkkoir@gmail.com" ||
                                  userDataService.email ==
                                      "charleykibet254@gmail.com")
                              ? InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => UpdateTipScreen(tip: tip),
                                    ),
                                  );
                                },
                                child: SizedBox(
                                  width: 60,
                                  height: 35,
                                  child: Card(
                                    margin: EdgeInsets.all(4.0),
                                    clipBehavior: Clip.hardEdge,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4.0),
                                      side: BorderSide(
                                        color: Colors.grey,
                                        width: .5,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        "@${tip.odd}",
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              )
                              : SizedBox(
                                width: 60,
                                height: 35,
                                child: Card(
                                  margin: EdgeInsets.all(4.0),
                                  clipBehavior: Clip.hardEdge,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4.0),
                                    side: BorderSide(
                                      color: Colors.grey,
                                      width: .5,
                                    ),
                                  ),
                                  child: Center(
                                    child:
                                        (tip.status == "finished" ||
                                                userDataService.isPremium)
                                            ? Text(
                                              "@${tip.odd}",
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            )
                                            : ImageFiltered(
                                              imageFilter: ImageFilter.blur(
                                                sigmaX: 5,
                                                sigmaY: 5,
                                              ),
                                              child: Text(
                                                "@${tip.odd}",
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
                    SizedBox(width: 8), // Spacing
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  tip.home,
                                  overflow:
                                      TextOverflow
                                          .ellipsis, // Prevents overflow
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              tip.status == "finished"
                                  ? Text(
                                    tip.results.split("-").first,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  )
                                  : SizedBox.shrink(),
                            ],
                          ),
                          SizedBox(height: 4),
                          FadedDivider(fadeWidth: 60),
                          SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  tip.away,
                                  overflow:
                                      TextOverflow
                                          .ellipsis, // Prevents overflow
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),

                              tip.status == "finished"
                                  ? Text(
                                    tip.results.split("-").last,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  )
                                  : SizedBox.shrink(),
                            ],
                          ),
                        ],
                      ),
                    ),

                    SizedBox(width: 12),
                    SizedBox(
                      width: 90,
                      height: 35,
                      child: Card(
                        margin: EdgeInsets.all(4.0),
                        clipBehavior: Clip.hardEdge,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4.0),
                          side: BorderSide(color: Colors.grey, width: .5),
                        ),
                        child: Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Text(
                                tip.status == "finished" ||
                                        userDataService.isPremium
                                    ? tip.pick
                                    : "VIEW TIP",
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              SizedBox(width: 4),

                              getTipStatusIcon(tip.won),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    Icon(Icons.arrow_forward_ios_rounded, size: 12),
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

Widget getTipStatusIcon(String status) {
  if (status == "won") {
    return Icon(Icons.check_circle_outline, size: 12, color: Colors.green);
  } else if (status == "lost") {
    return Icon(Icons.cancel_outlined, size: 12, color: Colors.red);
  } else if (status == "pending") {
    return Icon(Icons.access_time_outlined, size: 12, color: Colors.orange);
  } else {
    return SizedBox.shrink(); // default fallback
  }
}

List<Color> getGradientColors(String wonStatus, bool isDarkMode) {
  switch (wonStatus) {
    case "won":
      return [
        Colors.green.withOpacity(0.2),
        isDarkMode ? Colors.transparent : Colors.white.withOpacity(0.2),
        Colors.greenAccent.withOpacity(
          0.2,
        ), //Colors.purpleAccent.withOpacity(0.2),
      ];
    case "lost":
      return [
        Colors.red.withOpacity(0.2),
        isDarkMode ? Colors.transparent : Colors.white.withOpacity(0.2),
        Colors.redAccent.withOpacity(
          0.2,
        ), // Colors.purpleAccent.withOpacity(0.2),
      ];
    case "pending":
    default:
      return [
        Colors.blueAccent.withOpacity(0.2),
        isDarkMode ? Colors.transparent : Colors.white.withOpacity(0.2),
        Colors.purpleAccent.withOpacity(0.2),
      ];
  }
}

List<Color> getTimeGradientColors(String wonStatus) {
  switch (wonStatus) {
    case "won":
      return [
        Colors.green.withOpacity(0.2),
        //Colors.transparent,
        Colors.greenAccent.withOpacity(0.2),
      ];
    case "lost":
      return [
        Colors.red.withOpacity(0.2),
        //Colors.transparent,
        Colors.redAccent.withOpacity(0.2),
      ];
    case "pending":
    default:
      return [
        Colors.blueAccent.withOpacity(0.2),
        //Colors.transparent,
        Colors.green.withOpacity(0.2),
      ];
  }
}
