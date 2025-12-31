import 'package:flutter/material.dart';
import '../widgets/glass_card.dart';
import '../services/supabase_service.dart';

class DetailScreen extends StatefulWidget {
  final dynamic book;
  const DetailScreen({super.key, required this.book});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final _service = SupabaseService();
  bool _isLoading = false;

  void _handleBorrow() async {
    setState(() => _isLoading = true);
    try {
      // Menjalankan fungsi Create Loan & Update Book Availability
      await _service.borrowBook(widget.book['id']);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Berhasil meminjam buku!")),
        );
        Navigator.pop(context, true); // Kembali ke Home dengan sinyal refresh
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Gagal meminjam: $e")));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Mengecek ketersediaan buku dari data yang dioper
    final bool isAvailable = widget.book['is_available'] ?? false;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F2027), Color(0xFF2C5364)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        // SOLUSI OVERFLOW: Dibungkus dengan SingleChildScrollView agar bisa di-scroll
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 20,
            bottom: 40,
          ),
          child: Column(
            children: [
              // 1. AREA COVER BUKU (Hero Animation)
              Hero(
                tag: widget.book['id'],
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.5),
                        blurRadius: 40,
                        offset: const Offset(0, 20),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.network(
                      widget.book['cover_url'] ?? '',
                      height: 380,
                      fit: BoxFit.cover,
                      // Penanganan error gambar seperti di gambar yang abang kirim
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 380,
                        width: 250,
                        color: Colors.white10,
                        child: const Icon(
                          Icons.broken_image,
                          size: 80,
                          color: Colors.white30,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // 2. AREA DETAIL BUKU (Glassmorphism Card)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GlassCard(
                  borderRadius: 35,
                  child: Padding(
                    padding: const EdgeInsets.all(25.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Judul & Penulis
                        Text(
                          widget.book['title'] ?? 'No Title',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          "Oleh ${widget.book['author'] ?? 'Unknown'}",
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.cyanAccent,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Divider(color: Colors.white24),
                        ),

                        // Deskripsi
                        const Text(
                          "Sinopsis / Deskripsi",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          widget.book['description'] ??
                              'Tidak ada deskripsi tersedia untuk buku ini.',
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.white70,
                            height: 1.6,
                          ),
                        ),

                        const SizedBox(height: 40),

                        // 3. TOMBOL AKSI (Pinjam)
                        _isLoading
                            ? const Center(
                                child: CircularProgressIndicator(
                                  color: Colors.cyanAccent,
                                ),
                              )
                            : SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: isAvailable ? _handleBorrow : null,
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 18,
                                    ),
                                    backgroundColor: isAvailable
                                        ? Colors.cyanAccent.withOpacity(0.2)
                                        : Colors.white10,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                      side: BorderSide(
                                        color: isAvailable
                                            ? Colors.cyanAccent
                                            : Colors.white24,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    isAvailable
                                        ? "PINJAM SEKARANG"
                                        : "SEDANG DIPINJAM",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: isAvailable
                                          ? Colors.white
                                          : Colors.white38,
                                    ),
                                  ),
                                ),
                              ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
