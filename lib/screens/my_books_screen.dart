import 'package:flutter/material.dart';
import '../widgets/glass_card.dart';
import '../services/supabase_service.dart';

class MyBooksScreen extends StatefulWidget {
  const MyBooksScreen({super.key});
  @override
  State<MyBooksScreen> createState() => _MyBooksScreenState();
}

class _MyBooksScreenState extends State<MyBooksScreen> {
  final _service = SupabaseService();
  late Future<List<dynamic>> _loanFuture;

  @override
  void initState() {
    super.initState();
    _loanFuture = _service.getMyActiveLoans(); // Inisialisasi future
  }

  void _refreshList() {
    setState(() {
      _loanFuture = _service.getMyActiveLoans(); // Paksa re-fetch data
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Buku Yang Dipinjam"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F2027), Color(0xFF2C5364)],
          ),
        ),
        child: FutureBuilder<List<dynamic>>(
          future: _loanFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting)
              return const Center(child: CircularProgressIndicator());
            final loans = snapshot.data ?? [];
            if (loans.isEmpty)
              return const Center(
                child: Text(
                  "Gak ada buku dipinjam bang.",
                  style: TextStyle(color: Colors.white60),
                ),
              );

            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(15, 100, 15, 15),
              itemCount: loans.length,
              itemBuilder: (context, i) {
                final loan = loans[i];
                final book = loan['books'];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GlassCard(
                    child: ListTile(
                      leading: Image.network(
                        book['cover_url'],
                        width: 50,
                        errorBuilder: (c, e, s) => const Icon(Icons.book),
                      ),
                      title: Text(
                        book['title'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: const Text(
                        "Status: Dipinjam",
                        style: TextStyle(color: Colors.cyanAccent),
                      ),
                      trailing: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                        ),
                        onPressed: () async {
                          // 1. PROSES KEMBALIKAN
                          await _service.returnBook(loan['id'], book['id']);
                          // 2. REFRESH TOTAL: Buku bakal hilang karena filter status != borrowed
                          _refreshList();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Buku Berhasil Dikembalikan!"),
                            ),
                          );
                        },
                        child: const Text("KEMBALIKAN"),
                      ),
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
