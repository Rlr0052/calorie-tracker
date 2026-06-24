import 'package:flutter/material.dart';

class NavigationController extends ChangeNotifier {
  int selectedIndex = 0;

  void goToPage(int index) {
    selectedIndex = index;
    notifyListeners();
  }
}
