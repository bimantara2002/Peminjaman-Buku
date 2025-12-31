import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final _client = Supabase.instance.client;

  // --- AUTH ---
  Future<void> signIn(String email, String password) async =>
      await _client.auth.signInWithPassword(email: email, password: password);
  Future<void> signUp(String email, String password, String name) async =>
      await _client.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': name},
      );
  Future<void> signOut() async => await _client.auth.signOut();

  // --- CRUD BUKU ---
  Future<void> addBook(
    String title,
    String author,
    String desc,
    String url,
  ) async {
    await _client.from('books').insert({
      'title': title,
      'author': author,
      'description': desc,
      'cover_url': url,
      'is_available': true,
    });
  }

  Future<List<dynamic>> getBooks() async => await _client
      .from('books')
      .select()
      .order('created_at', ascending: false);

  // INI YANG ERROR TADI: Pastikan parameternya ada 5
  Future<void> updateBook(
    String id,
    String title,
    String author,
    String desc,
    String url,
  ) async {
    await _client
        .from('books')
        .update({
          'title': title,
          'author': author,
          'description': desc,
          'cover_url': url,
        })
        .eq('id', id);
  }

  Future<void> deleteBook(String id) async =>
      await _client.from('books').delete().eq('id', id);

  // --- PEMINJAMAN ---
  Future<void> borrowBook(String bookId) async {
    final userId = _client.auth.currentUser!.id;
    await _client.from('loans').insert({
      'user_id': userId,
      'book_id': bookId,
      'status': 'borrowed',
    });
    await _client
        .from('books')
        .update({'is_available': false})
        .eq('id', bookId);
  }

  Future<List<dynamic>> getMyActiveLoans() async {
    final userId = _client.auth.currentUser!.id;
    return await _client
        .from('loans')
        .select('*, books(*)')
        .eq('user_id', userId)
        .eq('status', 'borrowed');
  }

  Future<void> returnBook(String loanId, String bookId) async {
    await _client
        .from('loans')
        .update({
          'status': 'returned',
          'return_date': DateTime.now().toIso8601String(),
        })
        .eq('id', loanId);
    await _client.from('books').update({'is_available': true}).eq('id', bookId);
  }
}
