import 'package:flutter/material.dart';
import '../widgets/glass_card.dart';
import '../services/supabase_service.dart';

class ManageBookScreen extends StatefulWidget {
  final dynamic book;
  const ManageBookScreen({super.key, this.book});

  @override
  State<ManageBookScreen> createState() => _ManageBookScreenState();
}

class _ManageBookScreenState extends State<ManageBookScreen> {
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _descController = TextEditingController();
  final _urlController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.book != null) {
      _titleController.text = widget.book['title'] ?? '';
      _authorController.text = widget.book['author'] ?? '';
      _descController.text = widget.book['description'] ?? '';
      _urlController.text = widget.book['cover_url'] ?? '';
    }
  }

  void _saveData() async {
    setState(() => _isLoading = true);
    final service = SupabaseService();
    try {
      if (widget.book == null) {
        await service.addBook(
          _titleController.text,
          _authorController.text,
          _descController.text,
          _urlController.text,
        );
      } else {
        // PERBAIKAN DI SINI: Panggil dengan 5 parameter
        await service.updateBook(
          widget.book['id'],
          _titleController.text,
          _authorController.text,
          _descController.text,
          _urlController.text,
        );
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(widget.book == null ? "Tambah Koleksi" : "Edit Buku"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F2027), Color(0xFF2C5364)],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            children: [
              const SizedBox(height: 100),
              GlassCard(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _input(_titleController, "Judul"),
                      _input(_authorController, "Penulis"),
                      _input(_descController, "Deskripsi", lines: 3),
                      _input(_urlController, "URL Cover Gambar"),
                      const SizedBox(height: 20),
                      _isLoading
                          ? const CircularProgressIndicator()
                          : ElevatedButton(
                              onPressed: _saveData,
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size(double.infinity, 50),
                              ),
                              child: const Text("SIMPAN"),
                            ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _input(TextEditingController c, String l, {int lines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: c,
        maxLines: lines,
        decoration: InputDecoration(
          labelText: l,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
