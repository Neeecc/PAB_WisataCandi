import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wisata_candi/models/candi.dart';

class DetailScreen extends StatefulWidget {
  final Candi candi;
  final bool isFavorite;
  final Future<void> Function()? onFavoritePressed;

  const DetailScreen({
    super.key,
    required this.candi,
    this.isFavorite = false,
    this.onFavoritePressed,
  });

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late bool isFavorite = widget.isFavorite;

  @override
  void initState() {
    super.initState();
    loadFavorite();
  }

  Future<void> loadFavorite() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      isFavorite =
          preferences.getBool('favorite_${widget.candi.name}') ?? false;
    });
  }

  Future<void> toggleFavorite() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    if (preferences.getBool('isSignedIn') != true) {
      await Navigator.pushNamed(context, '/signin');
      return;
    }

    await widget.onFavoritePressed?.call();
    final updatedPreferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      isFavorite =
          updatedPreferences.getBool('favorite_${widget.candi.name}') ?? false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.candi.name),
        actions: [
          IconButton(
            onPressed: toggleFavorite,
            tooltip: isFavorite
                ? 'Hapus ${widget.candi.name} dari favorit'
                : 'Tambah ${widget.candi.name} ke favorit',
            icon: AnimatedScale(
              scale: isFavorite ? 1.12 : 1,
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              child: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
            ),
          ),
        ],
      ),
      body: ListView(
        children: [
          Hero(
            tag: widget.candi.name,
            child: Image.network(
              widget.candi.imageAsset,
              height: 280,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const SizedBox(
                height: 280,
                child: Icon(Icons.temple_hindu, size: 100),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.candi.name,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.deepPurple),
                    const SizedBox(width: 8),
                    Text(widget.candi.location),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  widget.candi.description,
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
