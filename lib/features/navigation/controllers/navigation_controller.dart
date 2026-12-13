import 'package:get/get.dart';

class NavigationController extends GetxController {
  static const int tabCount = 6;

  int _index = 0;

  int get index => _index;
  bool isValidIndex(int value) => value >= 0 && value < tabCount;

  void changeTab(int value) {
    if (!isValidIndex(value) || _index == value) return;

    _index = value;
    update();
  }
}
