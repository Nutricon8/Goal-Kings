import 'package:flutter/material.dart';
import 'package:goalgenius/models/tip.dart';
import 'package:goalgenius/screens/ticket_screen.dart';
import 'package:goalgenius/utils/theme_provider.dart';
import 'package:goalgenius/widgets/faded_divider.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class TicketCard extends StatelessWidget {
  final bool userPremium;
  final bool isPremium;
  final List<Tip> games;

  const TicketCard({
    required this.userPremium,
    required this.isPremium,
    required this.games,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    //final themeProvider = Provider.of<ThemeProvider>(context);

    // Multiply the odds for each tip in the list
    double getTotalOdds(List<Tip> tips) =>
        tips.fold(1.0, (product, tip) => product * tip.oddValue);

    String formattedOdds = getTotalOdds(games).toStringAsFixed(2);

    final DateFormat inputFormat = DateFormat('M/d/yyyy');
    final DateTime parsedDate = inputFormat.parse(games.first.date);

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

    final themeProvider = Provider.of<ThemeProvider>(context);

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
            colors: getGradientColors(
              isPast,
              (games.where((tip) => tip.won.toLowerCase() == 'won').length +
                      games
                          .where((tip) => tip.won.toLowerCase() == 'pending')
                          .length) >=
                  games.length,
              themeProvider.isDarkMode,
            ),
          ),
        ),
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) => TicketScreen(
                      userPremium: userPremium,
                      isPremium: isPremium,
                      games: games,
                      odds: getTotalOdds(games),
                    ),
              ),
            );
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // First Row (Competition and Date)
              Padding(
                padding: EdgeInsets.all(6.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      isPremium ? "👑 VIP TICKET💎" : "⚽ FREE SELECTIONS",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(
                      width: 60,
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
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                !isPast
                                    ? "TBD"
                                    : "${games.where((tip) => tip.won.toLowerCase() == 'won').length}/${games.length}",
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
                padding: EdgeInsets.all(6.0), // Adjust padding
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "📦${games.length} matches",
                            overflow:
                                TextOverflow.ellipsis, // Prevents overflow
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            "🚀$formattedOdds total odds",
                            overflow:
                                TextOverflow.ellipsis, // Prevents overflow
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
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

List<Color> getGradientColors(bool isPast, bool isWon, bool isDarkMode) {
  if (isPast) {
    if (isWon) {
      return [
        isDarkMode ? Colors.transparent : Colors.white.withOpacity(0.2),
        Colors.green.withOpacity(0.4),
      ];
    } else {
      return [
        isDarkMode ? Colors.transparent : Colors.white.withOpacity(0.2),
        Colors.red.withOpacity(0.4),
      ];
    }
  } else {
    return [
      isDarkMode ? Colors.transparent : Colors.white.withOpacity(0.2),
      Colors.purpleAccent.withOpacity(0.4),
    ];
  }
}
