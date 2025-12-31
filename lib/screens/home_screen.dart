import 'package:flutter/material.dart';
import '../widgets/glass_card.dart';
import '../services/supabase_service.dart';
import 'detail_screen.dart';
import 'auth_screen.dart';
import 'my_books_screen.dart';
import 'manage_book_screen.dart'; // File untuk Tambah/Edit Buku

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SupabaseService _service = SupabaseService();

  // Fungsi untuk menyegarkan data dari Supabase
  void _refreshData() {
    setState(() {});
  }

  // Fungsi DELETE: Menghapus buku dari database
  void _confirmDelete(String id, String title) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A2A3A),
        title: const Text("Hapus Buku?", style: TextStyle(color: Colors.white)),
        content: Text(
          "Apakah kamu yakin ingin menghapus buku '$title'?",
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("BATAL"),
          ),
          TextButton(
            onPressed: () async {
              await _service.deleteBook(id);
              Navigator.pop(context);
              _refreshData();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Buku berhasil dihapus")),
              );
            },
            child: const Text(
              "HAPUS",
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          "Katalog Perpustakaan",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          // TOMBOL MENU: Buku yang sedang dipinjam
          IconButton(
            icon: const Icon(
              Icons.inventory_2_outlined,
              color: Colors.cyanAccent,
            ),
            tooltip: "Buku Saya",
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MyBooksScreen()),
              );
              _refreshData();
            },
          ),
          // TOMBOL LOGOUT
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            onPressed: () async {
              await _service.signOut();
              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const AuthScreen()),
                );
              }
            },
          ),
          const SizedBox(width: 10),
        ],
      ),
      // --- CREATE: Tombol Tambah Buku Baru ---
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.cyanAccent,
        child: const Icon(Icons.add, color: Colors.black, size: 30),
        onPressed: () async {
          final res = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ManageBookScreen()),
          );
          if (res == true) _refreshData(); // Refresh jika berhasil simpan
        },
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        // --- READ: Menampilkan daftar buku ---
        child: FutureBuilder<List<dynamic>>(
          future: _service.getBooks(),
          builder: (context, snapshot) {
            final double topPadding =
                MediaQuery.of(context).padding.top + kToolbarHeight + 10;

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.cyanAccent),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Text(
                  "Error: ${snapshot.error}",
                  style: const TextStyle(color: Colors.white70),
                ),
              );
            }

            final books = snapshot.data ?? [];

            return GridView.builder(
              padding: EdgeInsets.fromLTRB(20, topPadding, 20, 100),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                childAspectRatio: 0.65,
              ),
              itemCount: books.length,
              itemBuilder: (context, index) {
                final book = books[index];
                final bool isAvailable = book['is_available'] ?? false;

                return GestureDetector(
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailScreen(book: book),
                      ),
                    );
                    _refreshData();
                  },
                  child: GlassCard(
                    child: Stack(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Gambar Cover
                            Expanded(
                              child: ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(20),
                                ),
                                child: Image.network(
                                  book['cover_url'] ??
                                      'https://via.placeholder.com/150',
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Container(
                                        color: Colors.white10,
                                        child: const Icon(
                                          Icons.broken_image,
                                          color: Colors.white30,
                                        ),
                                      ),
                                ),
                              ),
                            ),
                            // Info Buku
                            Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    book['title'] ?? "No Title",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    book['author'] ?? "Anonim",
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.white70,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  // Status Badge
                                  Text(
                                    isAvailable ? "● Tersedia" : "● Dipinjam",
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: isAvailable
                                          ? Colors.greenAccent
                                          : Colors.redAccent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        // --- UPDATE & DELETE Overlay Buttons ---
                        Positioned(
                          top: 5,
                          left: 5,
                          child: Row(
                            children: [
                              // Tombol Edit (Update)
                              GestureDetector(
                                onTap: () async {
                                  final res = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          ManageBookScreen(book: book),
                                    ),
                                  );
                                  if (res == true) _refreshData();
                                },
                                child: CircleAvatar(
                                  radius: 14,
                                  backgroundColor: Colors.black45,
                                  child: Icon(
                                    Icons.edit,
                                    size: 14,
                                    color: Colors.orangeAccent,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 5),
                              // Tombol Hapus (Delete)
                              GestureDetector(
                                onTap: () =>
                                    _confirmDelete(book['id'], book['title']),
                                child: CircleAvatar(
                                  radius: 14,
                                  backgroundColor: Colors.black45,
                                  child: Icon(
                                    Icons.delete,
                                    size: 14,
                                    color: Colors.redAccent,
                                  ),
                                ),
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
      ),
    );
  }
}
