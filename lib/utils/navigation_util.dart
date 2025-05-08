import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:goalgenius/screens/sign_in_screen.dart';

void conditionalNavigation(BuildContext context) async {
  final currentUser = FirebaseAuth.instance.currentUser;
  bool goToPlans = await checkEnvironment(context);

  if (currentUser != null) {
    if (goToPlans) {
      Navigator.pushNamed(context, "/plans");
    } else {
      Navigator.pushNamed(context, "/alternative-plans");
    }
  } else {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => SignInScreen(toPlans: goToPlans)),
    );
  }
}

Future<bool> checkEnvironment(BuildContext context) async {
  try {
    // Fetch the 'production' flag from Firestore
    DocumentSnapshot doc =
        await FirebaseFirestore.instance
            .collection('configs')
            .doc('environment')
            .get();
    final isProduction = doc.exists ? doc.get('production') as bool : false;

    return isProduction;
  } catch (e) {
    return false;
  }
}
