import 'package:flutter/material.dart';
import 'package:wisata_candi/models/candi.dart';
import 'package:wisata_candi/screens/favorite_screen.dart';
import 'package:wisata_candi/screens/home_screen.dart';
import 'package:wisata_candi/screens/profile_screen.dart';
import 'package:wisata_candi/screens/search_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int currentIndex = 0;
  final Set<String> favoriteNames = {};

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    final preferences = await SharedPreferences.getInstance();
    final savedFavorites = candiList
        .where(
          (candi) => preferences.getBool('favorite_${candi.name}') ?? false,
        )
        .map((candi) => candi.name)
        .toSet();
    if (!mounted) return;
    setState(() {
      favoriteNames
        ..clear()
        ..addAll(savedFavorites);
    });
  }

  Future<void> changeFavorite(Candi candi) async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    if (preferences.getBool('isSignedIn') != true) {
      await Navigator.pushNamed(context, '/signin');
      return;
    }

    final key = 'favorite_${candi.name}';
    final newValue = !(preferences.getBool(key) ?? false);
    final saved = await preferences.setBool(key, newValue);
    if (!mounted) return;
    if (!saved) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Status favorit gagal disimpan.')),
      );
      return;
    }
    setState(() {
      if (newValue) {
        favoriteNames.add(candi.name);
      } else {
        favoriteNames.remove(candi.name);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final children = [
      HomeScreen(
        favoriteNames: favoriteNames,
        onFavoriteChanged: changeFavorite,
      ),
      SearchScreen(
        favoriteNames: favoriteNames,
        onFavoriteChanged: changeFavorite,
      ),
      FavoriteScreen(
        favoriteNames: favoriteNames,
        onFavoriteChanged: changeFavorite,
      ),
      const ProfileScreen(),
    ];
    return Scaffold(
      body: children[currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) => setState(() => currentIndex = index),
        selectedItemColor: Colors.deepPurple,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favorite',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
