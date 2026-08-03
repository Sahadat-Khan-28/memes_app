import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:meme_app/models/meme_model.dart';
import 'package:meme_app/screens/authentication/login_screen.dart';
import 'package:meme_app/services/meme_service.dart';
import 'package:meme_app/widgets/favorite_card.dart';
import 'package:meme_app/widgets/meme_card.dart';

class MemeHomePage extends StatefulWidget {
  const MemeHomePage({super.key});

  @override
  State<MemeHomePage> createState() => _MemeHomePageState();
}

class _MemeHomePageState extends State<MemeHomePage> {
  List<Meme> memes = [];
  bool isLoading = true;

  final ScrollController _scrollController = ScrollController();
  bool isLoadingMore = false;

  @override
  void initState() {
    super.initState();

    fetchMemes();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 300) {
        loadMoreMemes();
      }
    });
  }

  Future<void> fetchMemes() async {
    final fetchMemes = await MemeService.fetchMemes(context);
    setState(() {
      memes = fetchMemes!;
      isLoading = false;
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> loadMoreMemes() async {
    if (isLoadingMore) return;

    isLoadingMore = true;

    final newMemes = await MemeService.fetchMemes(context);

    if (newMemes != null) {
      setState(() {
        memes.addAll(newMemes);
      });
    }

    isLoadingMore = false;
  }

  Future<void> refreshMemes() async {
    final newMemes = await MemeService.fetchMemes(context);

    if (newMemes != null) {
      setState(() {
        memes = newMemes;
      });
    }
  }

  int index = 0;
  List<String> items = ["MEMES HUB", "FAVORITES"];
  List<Widget> pages = [const SizedBox(), const FavoriteCard()];

  FirebaseAuth auth = FirebaseAuth.instance;
  void logout() async {
    try {
      await auth.signOut();
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => LoginScreen()),
        (value) => false,
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.purple.shade50,
        onTap: (value) {
          setState(() {
            index = value;
          });
        },
        currentIndex: index,
        items: [
          BottomNavigationBarItem(
            label: "Home",
            icon: Icon(CupertinoIcons.home, color: Colors.deepPurple),
          ),
          BottomNavigationBarItem(
            label: "Favorites",
            icon: Icon(CupertinoIcons.heart_fill, color: Colors.deepPurple),
          ),
        ],
      ),

      backgroundColor: Colors.purple.shade50,
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    title: Text("Logout"),
                    icon: Icon(Icons.logout),
                    iconColor: Colors.red,
                    content: Text("Are you sure, want to logout?"),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: Text("No", style: TextStyle(color: Colors.blue)),
                      ),
                      TextButton(
                        onPressed: () {
                          logout();
                          Navigator.pop(context);
                        },
                        child: Text("Yes", style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  );
                },
              );
            },
            icon: Icon(Icons.logout, color: Colors.white),
          ),
        ],
        backgroundColor: Colors.deepPurple,
        centerTitle: true,
        title: Text(
          items[index],
          style: TextStyle(
            color: Colors.white,
            fontWeight: .bold,
            letterSpacing: 3,
          ),
        ),
      ),

      body: index == 0
          ? isLoading
                ? const Center(child: CircularProgressIndicator())
                : memes.isEmpty
                ? const Center(child: Text("NO MEMES AVAILABLE"))
                : RefreshIndicator(
                    onRefresh: refreshMemes,
                    child: ListView.builder(
                      controller: _scrollController,
                      itemCount: memes.length,
                      itemBuilder: (context, index) {
                        final meme = memes[index];

                        return MemeCard(
                          title: meme.title,
                          imageUrl: meme.url,
                          ups: meme.ups,
                          postLink: meme.postLink,
                        );
                      },
                    ),
                  )
          : pages[index],
    );
  }
}
