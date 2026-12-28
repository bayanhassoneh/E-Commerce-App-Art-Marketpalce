import 'package:art_marketplace/providers/cart_provider.dart';
import 'package:art_marketplace/providers/search_provider.dart';
import 'package:art_marketplace/screens/cart_screen.dart';
import 'package:art_marketplace/screens/product_screen.dart';
import 'package:art_marketplace/screens/profile_screen.dart';
import 'package:art_marketplace/screens/forgot_password_screen.dart';
import 'package:art_marketplace/screens/reset_password_screen.dart';
import 'package:art_marketplace/services/Isar_service.dart';
import 'package:flutter/material.dart';
// import 'package:flutter/cupertino.dart';
//import 'package:flutter/foundation.dart';
////for DebugDefaultTargetPlatformOverride,could use for compute function(processing heavy stuff)
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_wrapper.dart';
import 'InternetCheckerWrapper.dart';
import 'package:art_marketplace/screens/sign_in_screen.dart';
import 'package:art_marketplace/screens/home_screen.dart';
import 'package:art_marketplace/screens/sign_up_screen.dart';
import 'package:art_marketplace/providers/auth_provider.dart';
import 'package:provider/provider.dart';
import 'package:art_marketplace/screens/Completeprofilescreen.dart';
import 'core/navigation.dart';
import 'package:art_marketplace/providers/theme_provider.dart';
import 'package:art_marketplace/screens/edit_profile_screen.dart';
import 'package:art_marketplace/providers/post_provider.dart';
import 'package:art_marketplace/providers/profile_provider.dart';
import 'package:art_marketplace/screens/create_post_screen.dart';
import 'package:art_marketplace/screens/search_screen.dart';
import 'package:art_marketplace/services/cart_service.dart';

// void main() {
//   debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
//   runApp(MyApp());
// }
//i use it to check ios emulater
void main() async {
  WidgetsFlutterBinding.ensureInitialized(); //it accure when runapp,but i used await so i should ensure first
  //
  try {
    await Supabase.initialize(
      url: 'https://pjvkgmqbztlgzzacesob.supabase.co',
      publishableKey: 'sb_publishable_W3U1Q1UZj3SyKcZTGfkCTA_a3Sy1CvP',
    );
  } catch (e) {
    print("Supabase Initialization Error: $e");
    return;
  }
  try {
    await IsarService.initIsar();
  } catch (e) {
    print("isar Initialization Error: $e");
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..init()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()..loadTheme()),
        //.. >>casecade operator
        ChangeNotifierProvider(create: (_) => PostProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProxyProvider<AuthProvider, CartProvider>(
          create: (context) => CartProvider(
            CartService(IsarService.isar),
            authProvider: context.read<AuthProvider>(),
          ),
          update: (context, value, previous) {
            //value> authprovider
            //previous> cartprovider
            previous!.onUserChanged(value.currentUserId);
            return previous;
          },
        ),
        ChangeNotifierProvider(create: (_) => SearchProvider()),
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  MyApp({super.key});
  ThemeData buildTheme(Brightness brightness) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color.fromARGB(255, 182, 180, 210),
        brightness: brightness,
      ),
      useMaterial3: true,
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    return MaterialApp(
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: themeProvider.themeMode,
      navigatorKey: navigatorKey,
      initialRoute: '/',
      routes: {
        '/': (context) => const AuthWrapper(),
        '/home': (context) => const HomePage(),
        '/SignIn': (context) => const SignInScreen(),
        '/SignUp': (context) => const SignUpScreen(),
        '/Wrappr': (context) => const AuthWrapper(),
        '/Profile': (context) => ProfileScreen(
          profileUserId: context.read<AuthProvider>().currentUserId ?? "",
        ),
        '/Cart': (context) => const CartScreen(),
        '/Product': (context) => const ProductScreen(),
        '/forgetPassword': (context) =>
            const forgotPasswordScreen(title: "forgot password"),
        '/setpassword': (context) =>
            const SetPasswordScreen(title: "set password"),
        '/CompleteProfile': (context) => const CompleteProfileScreen(),
        '/EditProfile': (context) => const EditProfileScreen(),
        '/CreatPost': (context) => const CreatePostScreen(),
        '/search': (context) => const SearchScreen(),
      },

      debugShowCheckedModeBanner: false,
      title: 'PayPaint',
      builder: (context, child) {
        return InternetCheckerWrapper(child: child!);
      },
      //البيلدر هون بتيحلي ويدجيت  يغلف محتوى التطبيق كله
      //الشايلد هون هو الويدجيت اللي بمررها فلاتر للبيلدر (اي محتوى التطبيق )
    );
  }
}
