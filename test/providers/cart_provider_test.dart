import 'package:art_marketplace/models/post.dart';
import 'package:art_marketplace/providers/auth_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:art_marketplace/providers/cart_provider.dart';
import 'package:art_marketplace/services/cart_service.dart';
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
        userid: any(named: 'userid'),
      ),
    ).thenAnswer((_) async {});
  }

  void stubRemoveSuccess() {
    when(
      () => mockCartService.removeFromCart(
        item: any(named: "item"),
        userid: any(named: 'userid'),
      ),
    ).thenAnswer((_) async {});
  }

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
  group('addToCart', () {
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
            userid: any(named: 'userid'),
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
            userid: any(named: 'userid'),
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
  group('removeFromCart', () {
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
      verify(() => mockCartService.removeFromCache(item)).called(1);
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
      expect(cartProvider.errorMessage, contains('failed to remove the item'));
    });

    test('removing item that is not in the cart does not throw', () async {
      stubRemoveSuccess();
      await cartProvider.removeFromCart(TestPost(id: 'notincart'));
      expect(cartProvider.cartItems, isEmpty);
    });
    test('removes by id error when given a different instance', () async {
      await seed();
      stubRemoveSuccess();
      final differentInstanceSameId = TestPost(id: item.id, price: 2.2);
      await cartProvider.removeFromCart(differentInstanceSameId);
      expect(
        cartProvider.cartItems,
        isEmpty,
      ); ///////////////////////////////////////////
    });
  });

  group('fetchCartItems', () {
    test('loads items from service and caches them locally', () async {
      final items = [TestPost(id: '1'), TestPost(id: '2')];
      when(
        () => mockCartService.fetchCartItems(userid: userId),
      ).thenAnswer((_) async => items);
      await cartProvider.fetchCartItems();
      expect(cartProvider.cartItems, items);
      verify(() => mockCartService.saveLocalItems(items)).called(1);
    });
    test('isLoading is true while fetching & false afterwards', () async {
      when(
        () => mockCartService.fetchCartItems(userid: any(named: 'userid')),
      ).thenAnswer((_) async => [TestPost(id: '0')]);
      final states = <bool>[];
      cartProvider.addListener(
        () => states.add(cartProvider.isLoading),
      ); //Observer Pattern
      await cartProvider.fetchCartItems();
      expect(states.first, isTrue);
      expect(cartProvider.isLoading, isFalse);
    });
    test(' returns fetched items if local caching fails', () async {
      final items = [TestPost(id: '1'), TestPost(id: '2')];
      when(
        () => mockCartService.fetchCartItems(userid: any(named: 'userid')),
      ).thenAnswer((_) async => items);
      when(
        () => mockCartService.saveLocalItems(any()),
      ).thenThrow(Exception('disk'));
      await cartProvider.fetchCartItems();
      expect(cartProvider.cartItems, items);
      expect(
        cartProvider.errorMessage,
        isEmpty,
      ); //Silent Failure, Graceful Degradation
    });

    test('falls back to local items when the fetch fails', () async {
      final cached = [TestPost(id: '1'), TestPost(id: '2')];

      when(
        () => mockCartService.fetchCartItems(userid: any(named: 'userid')),
      ).thenThrow(Exception('offline'));
      when(
        () => mockCartService.readLocalItems(),
      ).thenAnswer((_) async => cached);
      await cartProvider.fetchCartItems();
      expect(cartProvider.cartItems, cached);
      expect(cartProvider.errorMessage, isNotEmpty);
    });
    test('sets failer message when fetch & local read both fail', () async {
      when(
        () => mockCartService.fetchCartItems(userid: any(named: 'userid')),
      ).thenThrow(Exception('offline'));
      when(
        () => mockCartService.readLocalItems(),
      ).thenThrow(Exception('nocached'));
      await cartProvider.fetchCartItems();
      expect(cartProvider.cartItems, isEmpty);
      expect(cartProvider.errorMessage, isNotEmpty);
    });
  });
  group('isInCart', () {
    test('matches on id, not instance', () async {
      stubAddSuccess();
      await cartProvider.addToCart(TestPost(id: '0'));
      expect(cartProvider.isIncart(TestPost(id: '0')), isTrue);
      expect(cartProvider.isIncart(TestPost(id: '1')), isFalse);
    });
  });
  group('totalPrice', () {
    test('is 0.0 for an empty cart', () {
      expect(cartProvider.totalPrice, 0.0);
    });
    test('sums item prices', () async {
      cartProvider.cartItems = [
        TestPost(id: '0', price: 10.5),
        TestPost(id: '1', price: 4.25),
      ];
      expect(cartProvider.totalPrice, closeTo(14.75, 0.0001));
    });
  });
}
