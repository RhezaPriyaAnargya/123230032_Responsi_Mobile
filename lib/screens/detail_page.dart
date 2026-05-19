// File: lib/screens/detail_page.dart

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../services/api_service.dart';
import '../models/game_model.dart';

class DetailPage extends StatefulWidget {
  final int showId;
  const DetailPage({Key? key, required this.showId}) : super(key: key);

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final ApiService _apiService = ApiService();
  late Future<GameModel> _showDetailFuture;
  late Box _favoritesBox;
  bool _isFavorite = false;
  GameModel? _showData;

  @override
  void initState() {
    super.initState();
    _showDetailFuture = _apiService.fetchShowDetail(widget.showId);
    _favoritesBox = Hive.box('favoritesBox');
    _checkFavorite();
  }

  void _checkFavorite() {
    if (_favoritesBox.containsKey(widget.showId)) {
      setState(() {
        _isFavorite = true;
      });
    }
  }

  void _toggleFavorite() {
    if (_showData == null) return;

    setState(() {
      if (_isFavorite) {
        _favoritesBox.delete(widget.showId);
        _isFavorite = false;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Dihapus dari Favorit')));
      } else {
        // Simpan ke Hive. Hive tetap butuh Map, jadi kita masukkan spesifik data yang dibutuhkan saja.
        final favoriteData = {
          'id': _showData!.id,
          'thumbnail': _showData!.thumbnail,
          'title': _showData!.title,
          'genre': _showData!.genre,
          'platform': _showData!.platform,
        };
        _favoritesBox.put(widget.showId, favoriteData);
        _isFavorite = true;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Ditambahkan ke Favorit')));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Memastikan background full hitam
      appBar: AppBar(
        title: const Text('Detail', style: TextStyle(fontSize: 18)),
        backgroundColor: Colors.black,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: FutureBuilder<GameModel>(
        future: _showDetailFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.blue),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
                style: const TextStyle(color: Colors.white),
              ),
            );
          } else if (!snapshot.hasData) {
            return const Center(
              child: Text(
                'Tidak ada data',
                style: TextStyle(color: Colors.white),
              ),
            );
          }
          // Data berhasil diambil, simpan ke variabel untuk digunakan di seluruh widget
          _showData = snapshot.data!;

          final displayImage = _showData!.thumbnail.isNotEmpty
              ? _showData!.thumbnail
              : (_showData!.thumbnail.isNotEmpty
                    ? _showData!.thumbnail
                    : 'https://via.placeholder.com/400x600?text=No+Image');

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Gambar Hero dengan transisi Gradient Hitam di bawahnya
                Stack(
                  children: [
                    Image.network(
                      displayImage,
                      width: double.infinity,
                      height: 400,
                      fit: BoxFit.cover,
                    ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 150,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.8),
                              Colors.black,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // Konten Teks dan Tombol
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            _showData!.genre,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            _showData!.platform,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      // 2. Judul
                      Text(
                        _showData!.title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),

                      Row(
                        children: [
                          // final int jumlahgambar = _showData!.screenshot.lenght
                          // Image.network(
                          //   _showData!.screenshot[],
                          //   width: double.infinity,
                          //   height: 400,
                          //   fit: BoxFit.cover,
                          // ),
                          Text(
                            _showData!.release_date,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _showData!.publisher,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            _showData!.developer,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),

                      // 5. Baris Tombol (Nonton & Favorite)
                      Row(
                        children: [
                          // Tombol Nonton (Mengisi sisa ruang)
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                InkWell(
                                  onTap: _toggleFavorite,
                                  borderRadius: BorderRadius.circular(8),
                                  child: Row(
                                    children: [
                                      Text('Tambahkan'),
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        child: Icon(
                                          _isFavorite
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          color: _isFavorite
                                              ? Colors.blue
                                              : Colors
                                                    .white, // Jika favorit, warnanya merah
                                          size: 24,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // 6. Overview
                      const Text(
                        'Overview',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _showData!.short_description,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.justify,
                      ),
                      const SizedBox(
                        height: 32,
                      ), // Padding tambahan di bawah agar tidak menabrak batas layar
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
