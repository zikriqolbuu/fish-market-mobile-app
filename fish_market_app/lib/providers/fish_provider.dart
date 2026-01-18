import 'package:flutter/material.dart';
import '../models/fish.dart';
import '../services/fish_service.dart';

class FishProvider with ChangeNotifier {
  List<Fish> _fishes = [];
  bool _isLoading = false;

  List<Fish> get fishes => _fishes;
  bool get isLoading => _isLoading;

  Future<void> loadFishes() async {
    _isLoading = true;
    notifyListeners();

    try {
      _fishes = await FishService.fetchFishes();
    } catch (e) {
      debugPrint(e.toString());
    }

    _isLoading = false;
    notifyListeners();
  }
}
