import 'dart:convert';
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product.dart';

final productsProvider = FutureProvider<List<Product>>((ref) async {
  final data = await rootBundle.loadString('assets/products.json');
  await Future.delayed(const Duration(seconds: 1)); // symulacja opóźnienia
  final jsonList = json.decode(data) as List;
  return jsonList.map((e) => Product.fromJson(e)).toList();
});

final favoritesProvider = StateNotifierProvider<FavoritesNotifier, Set<int>>((
  ref,
) {
  return FavoritesNotifier();
});

class FavoritesNotifier extends StateNotifier<Set<int>> {
  FavoritesNotifier() : super({});

  void toggle(int id) {
    if (state.contains(id)) {
      state = {...state}..remove(id);
    } else {
      state = {...state, id};
    }
  }

  bool isFavorite(int id) => state.contains(id);
}

final themeProvider = StateProvider<bool>((ref) => false);
