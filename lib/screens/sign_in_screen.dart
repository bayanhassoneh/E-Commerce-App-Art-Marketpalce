//import 'dart:math';
//import 'dart:nativewrappers/_internal/vm/lib/ffi_native_type_patch.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:art_marketplace/providers/auth_provider.dart';
import 'package:provider/provider.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailcontroller = TextEditingController();
  // final TextEditingController _usernamecontroller = TextEditingController();
  final TextEditingController _passwordcontroller = TextEditingController();

  @override
  void dispose() {
    _emailcontroller.dispose();
    _passwordcontroller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    print("SIGN IN SCREEN BUILD");
    //final auth = Provider.of<AuthProvider>(context, listen: false);
    return Scaffold(
      resizeToAvoidBottomInset: false,
      //do not resize the screen when the keyboard appears
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        shape: const Border(
          bottom: BorderSide(color: Color(0xFFE5E7EB), width: 1),
        ),
        elevation: 0,
        title: Text(
          "sign in",
          style: TextStyle(color: CupertinoColors.inactiveGray, fontSize: 20),
          // textAlign: TextAlign.center,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(35.0),

        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            // mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Container(height: 60),
              Align(
                alignment: AlignmentDirectional.topCenter,
                child: ShaderMask(
                  shaderCallback: (bounds) {
                    return const LinearGradient(
                      colors: <Color>[
                        Color.fromARGB(255, 2, 2, 255),
                        Color.fromARGB(255, 179, 132, 233), // البنفسجي,
                      ],
                      begin: Alignment.centerLeft, // بيبدأ الأزرق من اليسار
                      end: Alignment.centerRight, // بينتهي البنفسجي على اليمين
                    ).createShader(
                      Rect.fromLTWH(0, 0, bounds.width, bounds.height),
                    );
                    // السطر اللي فوق بضمن إنه الـ 0 و 0 هي أول النص، والجرادينت بيمشي على قد عرض النص بالظبط
                  },
                  child: const Text(
                    'PaintPay',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 25,
                      color: Colors
                          .white, // ضروري يكون أبيض عشان الشيدر يطبع الألوان عليه صح
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 50),
              CustomTextFeild(
                hint: "Email",
                controller: _emailcontroller,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Email is required';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              CustomTextFeild(
                hint: "Password",
                controller: _passwordcontroller,
                ispassword: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Password is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              Consumer<AuthProvider>(
                builder: (context, auth, child) {
                  return CustomButton(
                    text: "Log in",
                    isLoading: auth.isLoading,
                    onPressed: auth.isLoading
                        ? null
                        : () async {
                            if (!_formKey.currentState!.validate()) {
                              return;
                            }
                            try {
                              await auth.signIn(
                                _emailcontroller.text.trim(),
                                _passwordcontroller.text,
                              );
                            } on Exception catch (e) {
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(e.toString())),
                              );
                            }
                          },
                  );
                },
              ),
              const SizedBox(height: 10),

              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: Colors.black,
                  overlayColor: const Color.fromARGB(255, 214, 213, 213),
                ),
                onPressed: () {
                  Navigator.pushNamed(context, '/forgetPassword');
                },
                child: Text(
                  "Forgot password?",
                  style: TextStyle(
                    color: const Color.fromARGB(255, 72, 78, 239),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 30),
              Consumer<AuthProvider>(
                builder: (context, auth, child) {
                  return SizedBox(
                    height: 50,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.black,
                        overlayColor: Colors.blueAccent,
                      ),
                      onPressed: auth.isLoading
                          ? null
                          : () {
                              auth.googleSignIn();
                            },
                      child: auth.isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'assets/images/Google_logo.webp',
                                  height: 20,
                                  width: 20,
                                  fit: BoxFit.contain,
                                ),
                                const SizedBox(width: 10),
                                const Text(
                                  "Continue with Google",
                                  style: TextStyle(fontSize: 16),
                                ),
                              ],
                            ),
                    ),
                  );
                },
              ),

              // SizedBox(height: 170),
              Spacer(),
              SizedBox(
                height: 60,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [
                    Text(
                      'New to PaintPay? ',
                      style: TextStyle(
                        fontSize: 16,
                        color: const Color.fromARGB(255, 124, 124, 124),
                        // fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero, //مسافه زايده
                        minimumSize: Size.zero, //الحد الادنى للعرض والطول
                        tapTargetSize: MaterialTapTargetSize
                            .shrinkWrap, //لمسة على قد الكلمه
                        overlayColor: Colors.grey,
                        splashFactory: NoSplash.splashFactory,
                      ),
                      onPressed: () {
                        Navigator.pushNamed(context, '/SignUp');
                      },
                      child: Text(
                        'Sign up',
                        style: TextStyle(
                          color: const Color.fromARGB(255, 72, 78, 239),
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
