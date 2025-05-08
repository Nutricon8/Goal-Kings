import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:goalgenius/ads/interstitial.dart';
import 'package:goalgenius/models/tip.dart';
import 'package:goalgenius/widgets/DateScrollWidget.dart';
import 'package:goalgenius/widgets/ticket_card.dart';
import 'package:intl/intl.dart';

class Tickets extends StatefulWidget {
  final bool isPremium;
  const Tickets({required this.isPremium, super.key});

  @override
  State<Tickets> createState() => _TicketsState();
}

class _TicketsState extends State<Tickets> {
  String selectedDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
  final GlobalKey _dateScrollWidgetKey = GlobalKey();
  final CollectionReference tipsRef = FirebaseFirestore.instance.collection(
    'tips',
  );
  final InterstitialAdHelper interstitialAdHelper = InterstitialAdHelper();

  @override
  void initState() {
    super.initState();
    if (!widget.isPremium) interstitialAdHelper.loadAd();
  }

  @override
  Widget build(BuildContext context) {
    String firestoreDate = DateFormat(
      'M/d/yyyy',
    ).format(DateTime.parse(selectedDate));

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: _getAppBarSize(),
        child: AppBar(
          bottom: PreferredSize(
            preferredSize: _getAppBarSize(),
            child: DateScrollWidget(
              key: _dateScrollWidgetKey,
              onDateSelected: (date) {
                setState(() {
                  selectedDate = date;
                });
              },
            ),
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: tipsRef.where('date', isEqualTo: firestoreDate).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text("Something went wrong"));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final allTips =
              snapshot.data!.docs.map((doc) => Tip.fromFirestore(doc)).toList();

          final premiumTips = allTips.where((tip) => tip.premium).toList();
          final freeTips = allTips.where((tip) => !tip.premium).toList();

          return Padding(
            padding: const EdgeInsets.all(8.0),
            child:
                (allTips.isEmpty)
                    ? const Center(
                      child: Text('No tickets available for this date'),
                    )
                    : Column(
                      children: [
                        if (premiumTips.isNotEmpty)
                          TicketCard(
                            userPremium: widget.isPremium,
                            isPremium: true,
                            games: premiumTips,
                          ),
                        if (premiumTips.isNotEmpty && freeTips.isNotEmpty)
                          const SizedBox(height: 16),
                        if (freeTips.isNotEmpty)
                          TicketCard(
                            userPremium: widget.isPremium,
                            isPremium: false,
                            games: freeTips,
                          ),
                      ],
                    ),
          );
        },
      ),
    );
  }

  Size _getAppBarSize() {
    final RenderBox? renderBox =
        _dateScrollWidgetKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null) {
      final size = renderBox.size;
      return Size.fromHeight(size.height);
    } else {
      return const Size.fromHeight(52);
    }
  }
}
