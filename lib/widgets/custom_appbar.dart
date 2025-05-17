import 'package:flutter/material.dart';
import 'package:goalgenius/models/tip.dart';
import 'package:goalgenius/widgets/custom_image.dart';
import 'package:intl/intl.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Tip tip;
  final bool canView;
  @override
  final Size preferredSize;

  const CustomAppBar({required this.tip, required this.canView, super.key})
    : preferredSize = const Size.fromHeight(120.0);

  @override
  Widget build(BuildContext context) {
    final DateFormat inputFormat = DateFormat('M/d/yyyy');
    final DateTime parsedDate = inputFormat.parse(tip.date);
    String formattedDate = formatFriendlyDate(parsedDate);
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new),
        onPressed: () {
          Navigator.pop(context);
        },
      ),
      title: Text(
        "${formattedDate} at ${tip.time}",
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
      centerTitle: true,
      actions: [
        tip.status == "pending"
            ? Container(
              width: 41.0,
              height: 20.0,
              margin: EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.red, // Set the background color to red
                borderRadius: BorderRadius.circular(
                  20.0,
                ), // Set the border radius
              ),
              child: Center(
                child: Text(
                  "TBD",
                  style: TextStyle(
                    color:
                        Colors
                            .white, // Text color to contrast with the red background
                    fontWeight: FontWeight.bold,
                    fontSize: 12.0, // Adjust font size if needed
                  ),
                ),
              ),
            )
            : SizedBox.shrink(),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(150.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                vertical: 0.0,
                horizontal: 10,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Column(
                    children: [
                      CustomImage(
                        imageString:
                            "https://cdn.pixabay.com/photo/2013/07/13/10/51/football-157930_1280.png",
                        height: 40,
                        width: 40,
                      ),
                      SizedBox(height: 8),
                      Text(
                        tip.home,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(width: 8.0),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        tip.results != "" ? tip.results : "?-?",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 4),
                      SizedBox(
                        width: 80,
                        height: 35,
                        child: Card(
                          margin: EdgeInsets.all(4.0),
                          clipBehavior: Clip.hardEdge,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4.0),
                            side: BorderSide(color: Colors.grey, width: .5),
                          ),
                          child: Center(
                            child: Text(
                              tip.premium ? "VIP👑" : "FREE🆓",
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
                  SizedBox(width: 4.0),
                  Column(
                    children: [
                      CustomImage(
                        imageString:
                            "https://cdn.pixabay.com/photo/2013/07/13/10/51/football-157930_1280.png",
                        height: 40,
                        width: 40,
                      ),
                      SizedBox(height: 8),
                      Text(
                        tip.away,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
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
