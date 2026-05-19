import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'detail_page.dart';

class FavoritePage extends StatelessWidget {
  const FavoritePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // ValueListenableBuilder membuat UI otomatis me-refresh jika ada perubahan data di Hive
    return Scaffold(
      appBar: AppBar(
        title: const Text('Library Anda', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.black,
        elevation: 0,
        automaticallyImplyLeading: false, 
      ),
      // Body akan menampilkan daftar favorit yang disimpan di Hive
      body: ValueListenableBuilder(
        // Listen ke Hive box 'favoritesBox' untuk perubahan data
        valueListenable: Hive.box('favoritesBox').listenable(),
        builder: (context, Box box, _) {
          if (box.isEmpty) {
            return const Center(
              child: Text('Belum ada show favorit.', style: TextStyle(color: Colors.white)),
            );
          }

          return ListView.builder(
            itemCount: box.length,
            itemBuilder: (context, index) {
              // Mengambil key dan value dari Hive berdasarkan index
              final key = box.keyAt(index);
              final item = box.get(key);

              // Menyiapkan data untuk ditampilkan
              final imageUrl = item['thumbnail'] != null && item['thumbnail'].toString().isNotEmpty 
                  ? item['thumbnail'] 
                  : 'https://via.placeholder.com/150x200?text=No+Image';
              final title = item['title'] ?? 'No Title';
              final genre = item['genre'] ?? 'No Title';
              final platform = item['platform'] ?? 'No Title';
              

              return GestureDetector(
                onTap: () {
                  // Navigasi ke Detail Page saat item diklik
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DetailPage(showId: item['id']),
                    ),
                  );
                },
                child: Card(
                  color: Colors.grey[900],
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(8),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Image.network(
                        imageUrl,
                        width: 50,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
                    ),
                    title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(genre, style: const TextStyle(color: Colors.white70)),
                        Text(platform, style: const TextStyle(color: Colors.white70)),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        // Menghapus data dari Hive
                        box.delete(key);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Dihapus dari Favorit')),
                        );
                      },
                    ),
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