import 'package:art_marketplace/models/cartItemModel.dart';
import 'package:art_marketplace/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:art_marketplace/models/post.dart';
import 'package:art_marketplace/services/cart_service.dart';

class CartProvider extends ChangeNotifier {
  final CartService _service;
  final AuthProvider _authProvider;
  CartProvider(this._service, {required AuthProvider? authProvider})
    : _authProvider = authProvider ?? AuthProvider();
  //{}=optional/named parameter
  //البرايفيت فاريابل بقدرش اعمل عليه اكسس جوات الاوبشنال , فبتختلف طريقة كتابته و استقباله
  //_service > positional parameter

  List<Post> cartItems = [];
  List<Cartitemmodel> localItems = [];
  String? errorMessage;
  bool _isLoading = false;
  String? get error => errorMessage;
  bool get isLoading => _isLoading;
  String? _lastUserId;

  void onUserChanged(String? userId) {
    final previos = _lastUserId;
    _lastUserId = userId;
    if (previos != null && previos != _lastUserId) {
      Future.microtask(clearCart);
    }
  }

  Future<void> addToCart(Post item) async {
    errorMessage = null;
    if (_authProvider.currentUserId == null) {
      cartItems = [];
      errorMessage = 'Please log in to view your cart.';
      _isLoading = false;
      notifyListeners();
      return;
    }

    if (!isInCart(item)) {
      try {
        await _service.addToCart(
          item: item,
          userid: _authProvider.currentUserId!,
        );
        cartItems.add(item);
        try {
          await _service.saveLocalItems(cartItems);
        } catch (e) {
          debugPrint('Failed to add to local:$e');
        }
      } on Exception catch (e) {
        errorMessage = 'failed to add the item: $e';
      } finally {
        notifyListeners();
      }
    }
  }

  Future<void> removeFromCart(Post item) async {
    errorMessage = null;
    final userId = _authProvider.currentUserId;
    if (userId == null) {
      errorMessage = 'Please log in to view your cart.';
      notifyListeners();
      return;
    }
    try {
      await _service.removeFromCart(item: item, userid: userId);
      cartItems.removeWhere((element) => element.id == item.id);
      try {
        await _service.removeFromCache(item);
      } catch (e) {
        debugPrint('Failed to remove from Cache:$e'); //الفيتش الجاي بصلحه
      }
    } on Exception catch (e) {
      errorMessage = 'failed to remove the item: $e';
    } finally {
      notifyListeners();
    }
  }

  Future<void> fetchCartItems() async {
    errorMessage = null;
    if (_authProvider.currentUserId == null) {
      cartItems = [];
      errorMessage = 'Please log in to view your cart.';
      _isLoading = false;
      notifyListeners();
      return;
    }
    _isLoading = true;
    notifyListeners();
    try {
      cartItems = await _service.fetchCartItems(
        userid: _authProvider.currentUserId!,
      );
      try {
        await _service.saveLocalItems(cartItems);
      } catch (e) {
        debugPrint(e.toString());
      }
    } on Exception catch (e) {
      try {
        cartItems = await _service.readLocalItems();
        errorMessage = 'an error occurred: $e';
      } on Exception catch (e) {
        errorMessage = 'Failed to load latest updates: $e';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool isInCart(Post item) {
    return cartItems.any((cartItem) => cartItem.id == item.id);
  }

  double get totalPrice {
    return cartItems.fold(0.0, (total, item) => total + item.price);
  }

  Future<void> clearCart() async {
    cartItems = [];
    errorMessage = null;
    _isLoading = false;
    notifyListeners();
    try {
      await _service.clearLocalItems();
    } catch (e) {
      debugPrint('Failed to clear local cart: $e');
    }
  }
}
