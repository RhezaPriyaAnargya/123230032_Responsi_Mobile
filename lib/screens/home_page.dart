// File: lib/screens/home_page.dart
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/game_model.dart';
import 'detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ApiService _apiService = ApiService();
  // Future sekarang menggunakan List<GameModel>
  late Future<List<GameModel>> _showsFuture;

  @override
  void initState() {
    super.initState();
    _showsFuture = _apiService.fetchShows();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Browse Game', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.black,
        elevation: 0,
      ),
      body: FutureBuilder<List<GameModel>>(
        // FutureBuilder sekarang menunggu List<GameModel>
        future: _showsFuture,
        // Builder akan otomatis dipanggil ulang jika future selesai atau terjadi perubahan
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.red));
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.white)));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Tidak ada data', style: TextStyle(color: Colors.white)));
          }
          // Jika data berhasil diambil, tampilkan dalam GridView
          final shows = snapshot.data!; // Sekarang data sudah pasti List<GameModel>

          return GridView.builder(
            padding: const EdgeInsets.all(12.0),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.65,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: shows.length,
            itemBuilder: (context, index) {
              // Mengambil show berdasarkan index, sekarang show adalah instance dari GameModel
              final show = shows[index]; 
              
              // Cek gambar fallback jika kosong
              final displayImage = show.thumbnail.isNotEmpty 
                  ? show.thumbnail 
                  : 'https://via.placeholder.com/210x295?text=No+Image';

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DetailPage(showId: show.id),
                    ),
                  );
                },
                child: Card(
                  color: Colors.grey[900],
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Image.network(
                          displayImage,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              show.title, 
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Column(
                              children: [
                                Text(
                                  show.genre, 
                                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                                ),
                                Text(
                                  show.platform, 
                                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}