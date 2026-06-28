import 'package:flutter/material.dart';

/// A blueprint class representing an individual item placed inside the shopping cart.
class CartItem {
  final String id;
  final String title;
  final int priceRaw;
  final String priceDisplay;
  final bool isPerMatch;
  final String categoryContext; // 'subscription' or 'topup'
  final String? gameId;
  final String? gameName;
  int quantity;

  CartItem({
    required this.id,
    required this.title,
    required this.priceRaw,
    required this.priceDisplay,
    required this.isPerMatch,
    required this.categoryContext,
    this.gameId,
    this.gameName,
    required this.quantity,
  });
}

/// A thread-safe Singleton Controller managing the globally shared shopping cart state.
class CartManager {
  // Private Constructor
  CartManager._internal();

  // Static single shared instance entry point
  static final CartManager instance = CartManager._internal();

  // Reactive state notifier holding the list of cart items
  final ValueNotifier<List<CartItem>> cartNotifier =
      ValueNotifier<List<CartItem>>([]);

  /// Exposes the current plain list of items in the cart
  List<CartItem> get items => cartNotifier.value;

  /// Computes the total grand sum pricing of all combined items in the cart
  int get totalCartPrice {
    return items.fold(0, (sum, item) => sum + (item.priceRaw * item.quantity));
  }

  /// Appends a new package or aggregates quantity parameters if it already exists
  void addToCart({
    required Map<String, dynamic> package,
    required int quantity,
    required String categoryContext,
    String? gameId,
    String? gameName,
  }) {
    final List<CartItem> updatedList = List.from(items);

    // Check if item is already present in cart
    final int existingIndex =
        updatedList.indexWhere((item) => item.id == package["id"]);

    if (existingIndex >= 0) {
      // Aggregate quantity
      updatedList[existingIndex].quantity += quantity;
    } else {
      // Append brand new structural item mapping
      updatedList.add(
        CartItem(
          id: package["id"].toString(),
          title: package["title"].toString(),
          priceRaw: package["priceRaw"] as int? ?? 0,
          priceDisplay: package["price"].toString(),
          isPerMatch: package["isPerMatch"] as bool? ?? false,
          categoryContext: categoryContext,
          gameId: gameId,
          gameName: gameName,
          quantity: quantity,
        ),
      );
    }

    // Trigger UI updates safely
    cartNotifier.value = updatedList;
  }

  /// Increments an item's quantity by 1
  void incrementQuantity(String itemId) {
    final List<CartItem> updatedList = List.from(items);
    final int index = updatedList.indexWhere((item) => item.id == itemId);
    if (index >= 0) {
      updatedList[index].quantity++;
      cartNotifier.value = updatedList;
    }
  }

  /// Decrements an item's quantity by 1, removing it entirely if it hits 0
  void decrementQuantity(String itemId) {
    final List<CartItem> updatedList = List.from(items);
    final int index = updatedList.indexWhere((item) => item.id == itemId);
    if (index >= 0) {
      if (updatedList[index].quantity > 1) {
        updatedList[index].quantity--;
      } else {
        updatedList.removeAt(index);
      }
      cartNotifier.value = updatedList;
    }
  }

  /// Completely purges an individual item from the cart matrix
  void removeItem(String itemId) {
    final List<CartItem> updatedList = List.from(items);
    updatedList.removeWhere((item) => item.id == itemId);
    cartNotifier.value = updatedList;
  }

  /// Wipes out all cart records completely upon successful checkout fulfillment
  void clearCart() {
    cartNotifier.value = [];
  }
}
