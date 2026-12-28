import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:art_marketplace/providers/post_provider.dart';
import 'package:art_marketplace/widgets/post_card.dart';
import 'package:art_marketplace/widgets/BottomNavigationBar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchEditingController =
      TextEditingController();
  @override
  void dispose() {
    _searchEditingController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PostProvider>().fetchFeedPosts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<PostProvider>();
    print('posts count: ${provider.posts.length}');
    print('error: ${provider.error}');
    return Scaffold(
      // resizeToAvoidBottomInset: false,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        shape: const Border(
          bottom: BorderSide(color: Color(0xFFE5E7EB), width: 1),
        ),
        title: ShaderMask(
          shaderCallback: (bounds) {
            return const LinearGradient(
              colors: <Color>[
                Color.fromARGB(255, 2, 2, 255), // الأزرق القوي
                Color.fromARGB(255, 179, 132, 233), // البنفسجي
              ],
              begin: Alignment.centerLeft, // بيبدأ الأزرق من اليسار
              end: Alignment.centerRight, // بينتهي البنفسجي على اليمين
            ).createShader(Rect.fromLTWH(0, 0, bounds.width, bounds.height));
            // السطر اللي فوق بضمن إنه الـ 0 و 0 هي أول النص، والجرادينت بيمشي على قد عرض النص بالظبط
          },
          child: const Text(
            'PaintPay',
            style: TextStyle(
              color: Colors
                  .white, // ضروري يكون أبيض عشان الشيدر يطبع الألوان عليه صح
            ),
          ),
        ),
        automaticallyImplyLeading: false,
      ),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.all(20),
            child: TextFormField(
              readOnly: true,
              // showCursor: false,
              canRequestFocus: false,
              controller: _searchEditingController,
              // validator:(value){

              // } ,
              decoration: InputDecoration(
                labelText: 'search artworks or artists..',
                labelStyle: TextStyle(
                  color: const Color.fromARGB(255, 124, 124, 124),
                ),
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide(color: Colors.grey),
                ),
              ),
              onTap: () {
                Navigator.pushNamed(context, '/search');
              },
            ),
          ),
          if (provider.posts.isNotEmpty && provider.error == null)
            Align(
              alignment: AlignmentDirectional.bottomStart,
              child: Padding(
                padding: const EdgeInsets.only(left: 20),
                child: const Text(
                  'New arrivals',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          SizedBox(height: 5),
          provider.error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(provider.error!),
                      TextButton(
                        onPressed: provider.fetchFeedPosts,
                        child: const Text(
                          'try again',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                )
              : Consumer<PostProvider>(
                  builder: (context, provider, child) {
                    if (provider.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (provider.posts.isEmpty) {
                      return const Center(child: Text("No posts yet"));
                    }

                    return Expanded(
                      child: GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              //  crossAxisSpacing: 5,
                              // //مسافه افقيه
                              // mainAxisSpacing: 0,
                              //مسافه عاموديه
                              childAspectRatio: 0.7,
                            ),
                        itemCount: provider.posts.length,
                        itemBuilder: (context, index) {
                          final artwork = provider.posts[index];
                          return PostCard(post: artwork);
                        },
                      ),
                    );
                  },
                ),
        ],
      ),

      bottomNavigationBar: MainBottomNavigationBar(currentIndex: 0),
    );
  }
}
