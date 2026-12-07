import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/candi_data.dart';
import '../models/candi.dart';
import '../widgets/item_card.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  List<Candi> _favoriteCandiList = [];

  @override
  void initState() {
    super.initState();
    _loadFavoriteCandi();
  }

  Future _loadFavoriteCandi() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool isSignedIn = prefs.getBool('isSignedIn') ?? false;

    if (!isSignedIn) {
      setState(() {
        _favoriteCandiList = [];
      });
      return;
    }

    final List<Candi> favorites = [];
    for (final candi in candiList) {
      final bool isFav = prefs.getBool('favorite_${candi.name}') ?? false;
      if (isFav) {
        favorites.add(candi);
      }
    }

    setState(() {
      _favoriteCandiList = favorites;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorite')),
      body: _favoriteCandiList.isEmpty
          ? const Center(
              child: Text('Belum ada candi favorit.'),
            )
          : GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
              ),
              padding: const EdgeInsets.all(8),
              itemCount: _favoriteCandiList.length,
              itemBuilder: (context, index) {
                return ItemCard(candi: _favoriteCandiList[index]);
              },
            ),
    );
  }
}