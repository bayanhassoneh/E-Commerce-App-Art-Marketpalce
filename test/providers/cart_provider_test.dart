import 'dart:math';

import 'package:art_marketplace/models/post.dart';
import 'package:art_marketplace/providers/auth_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:art_marketplace/providers/cart_provider.dart';
import 'package:art_marketplace/services/cart_service.dart';
import 'package:provider/provider.dart';
//import 'package:supabase_flutter/supabase_flutter.dart';
import '../helpers/test_data.dart';

class MockCartService extends Mock implements CartService {}

class MockAuthProvider extends Mock implements AuthProvider {}
//نسخه مزيفه من السيرفيس عشان التيست ما يتواصل مع قاعدة البيانات بشكل مباشر ويفحص البروفايدر فقط
//بتمثل السيرفس الحقيقية بس بدون ما تنفذ أي كود حقيقي.

//class FakePost extends Fake implements Post {}
//نحتاج نمرر منتج وهمي داخل الاختبارات لاحقاً، بنحتاج نعرف لـ mocktail كيف يتعامل مع كلاس الـ Post.
//بستخدم فيك بوست لو كان كلاسه معقد و جواته مراجع او قاعدة بيانات معقده

void main() {
  late MockCartService mockCartService;
  late MockAuthProvider mockAuthProvider;
  late CartProvider cartProvider;
  final userId = 'user';
  final item = TestPost(id: '0', price: 1.0);
  void stubAddSuccess() {
    when(
      () => mockCartService.addToCart(
        item: any(named: 'item'),
        userid: any(named: 'userId'),
      ),
    ).thenAnswer((_) async {});
  }

  void stubRemoveSuccess() {
    when(
      () => mockCartService.removeFromCart(
        item: any(named: "item"),
        userid: any(named: 'userId'),
      ),
    ).thenAnswer((_) async {});
  }

  // void cacheRemovestub() {
  //   when(
  //     () => mockCartService.removeFromCache(any(named: 'ittem')),
  //   ).thenAnswer((_) async {});
  // }

  setUpAll(() {
    registerFallbackValue(TestPost(id: '0', price: 12.0));
    registerFallbackValue(<Post>[]);
  });
  setUp(() {
    mockCartService = MockCartService();
    mockAuthProvider = MockAuthProvider();
    when(() => mockAuthProvider.currentUserId).thenReturn(userId);
    when(() => mockCartService.saveLocalItems(any())).thenAnswer((_) async {});
    when(() => mockCartService.removeFromCache(any())).thenAnswer((_) async {});
    cartProvider = CartProvider(
      mockCartService,
      authProvider: mockAuthProvider,
    );
  });

  test('Initial state check', () {
    expect(cartProvider.cartItems.isEmpty, true);
  });
  group('add to cart', () {
    test('adds item, calls service with current user, and notifies', () async {
      stubAddSuccess();
      var notified = 0;
      cartProvider.addListener(() => notified++);
      await cartProvider.addToCart(item);
      expect(cartProvider.cartItems, [item]);
      expect(cartProvider.errorMessage, isEmpty);
      expect(notified, 1);
      verify(
        () => mockCartService.addToCart(item: item, userid: userId),
      ).called(1);
    });
    test(
      'does nothing if an item with the same id is already in the cart',
      () async {
        stubAddSuccess();
        await cartProvider.addToCart(item);
        await cartProvider.addToCart(item);
        expect(cartProvider.cartItems.length, 1);
        verify(
          () => mockCartService.addToCart(
            item: any(named: 'item'),
            userid: any(named: 'userId'),
          ),
        ).called(1);
      },
    );

    test(
      'on service failure: item not added, error set, listeners notified',
      () async {
        when(
          () => mockCartService.addToCart(
            item: any(named: 'item'),
            userid: any(named: 'userId'),
          ),
        ).thenThrow(Exception('boom'));
        var notified = 0;
        cartProvider.addListener(() => notified++);
        await cartProvider.addToCart(item);
        expect(cartProvider.cartItems, isEmpty);
        expect(cartProvider.errorMessage, contains('failed to add the item'));
        expect(notified, 1);
      },
    );
  });
  group('remove from cart', () {
    Future<void> seed() async {
      stubAddSuccess();
      await cartProvider.addToCart(item);
    }

    test('remove cart items, calls service with current user', () async {
      await seed();
      stubRemoveSuccess();
      await cartProvider.removeFromCart(item);
      expect(cartProvider.errorMessage, isEmpty);
      expect(cartProvider.cartItems, isEmpty);
      verify(
        () => mockCartService.removeFromCart(item: item, userid: userId),
      ).called(1);
    });
    test('server failer: items stays in cart ,error is set', () async {
      await seed();
      when(
        () => mockCartService.removeFromCart(
          item: any(named: 'item'),
          userid: any(named: 'userid'),
        ),
      ).thenThrow(Exception('boom'));
      await cartProvider.removeFromCart(item);
      expect(cartProvider.cartItems, [item]);
      expect(cartProvider.errorMessage, contains('failed to remove item'));
    });

    test('removing item that is not in the cart does not throw', () async {
      stubRemoveSuccess();
      await cartProvider.removeFromCart(TestPost(id: 'notincart'));
      expect(cartProvider.cartItems, isEmpty);
    });
    test('removes by id error when given a different instance', () async {
      await seed();
      await cartProvider.removeFromCart(item);
      expect(cartProvider.cartItems, isEmpty);
    });
  });
}
