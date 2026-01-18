import 'package:flutter/material.dart';

class ClientNavController {
  static ValueNotifier<int> index = ValueNotifier<int>(0);

  // 🔴 BADGE PESANAN
  static ValueNotifier<int> orderBadge = ValueNotifier<int>(0);
}
