
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

void main() {
  runApp(const MyApp());
}

// =====================================================
// MODEL POST
// =====================================================

class Post {
  final int id;
  final int userId;
  final String title;
  final String body;
  final DateTime createdAt;

  Post({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.createdAt,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      userId: json['userId'] ?? 1,
      title: json['title'],
      body: json['body'],
      createdAt: DateTime.now(),
    );
  }
}

// =====================================================
// MAIN APP
// =====================================================

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter CRUD Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: Colors.blueGrey[50],
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.indigo[900],
          foregroundColor: Colors.white,
          elevation: 4,
          titleTextStyle: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
      home: const HomePage(),
    );
  }
}

// =====================================================
// HOME PAGE
// =====================================================

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Post? createdPost;
  bool isLoading = false;

  final String baseUrl =
      'https://jsonplaceholder.typicode.com/posts';

  // ===================================================
  // CREATE POST
  // ===================================================

  Future<void> createPost(String title, String body) async {
    setState(() {
      isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode({
          'title': title,
          'body': body,
          'userId': 1,
        }),
      );

      debugPrint('CREATE STATUS: ${response.statusCode}');
      debugPrint('CREATE RESPONSE: ${response.body}');

      if (!mounted) return;

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);

        setState(() {
          createdPost = Post.fromJson(data);
        });

        showMessage(
          'Data berhasil ditambahkan',
          Colors.green,
        );
      } else {
        showMessage(
          'Gagal menambahkan data (${response.statusCode})',
          Colors.red,
        );
      }
    } catch (e) {
      if (!mounted) return;

      showMessage(
        'Terjadi kesalahan: $e',
        Colors.red,
      );

      debugPrint('CREATE ERROR: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ===================================================
  // UPDATE POST
  // ===================================================

  Future<void> updatePost(
      int id,
      String title,
      String body,
      ) async {
    setState(() {
      isLoading = true;
    });

    try {
      // JSONPlaceholder merupakan API simulasi.
      // ID 101 dari POST tidak benar-benar disimpan.
      // Gunakan ID 1 sebagai data contoh untuk PUT.
      final response = await http.put(
        Uri.parse('$baseUrl/1'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode({
          'id': 1,
          'title': title,
          'body': body,
          'userId': 1,
        }),
      );

      debugPrint('UPDATE STATUS: ${response.statusCode}');
      debugPrint('UPDATE RESPONSE: ${response.body}');

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        setState(() {
          createdPost = Post(
            id: id,
            userId: data['userId'] ?? 1,
            title: data['title'],
            body: data['body'],
            createdAt: createdPost!.createdAt,
          );
        });

        showMessage(
          'Data berhasil diperbarui',
          Colors.green,
        );
      } else {
        showMessage(
          'Gagal memperbarui data (${response.statusCode})',
          Colors.red,
        );
      }
    } catch (e) {
      if (!mounted) return;

      showMessage(
        'Terjadi kesalahan: $e',
        Colors.red,
      );

      debugPrint('UPDATE ERROR: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ===================================================
  // DELETE POST
  // ===================================================

  Future<void> deletePost(int id) async {
    setState(() {
      isLoading = true;
    });

    try {
      // Menggunakan ID 1 karena ID 101 hanya simulasi POST.
      final response = await http.delete(
        Uri.parse('$baseUrl/1'),
      );

      debugPrint('DELETE STATUS: ${response.statusCode}');
      debugPrint('DELETE RESPONSE: ${response.body}');

      if (!mounted) return;

      if (response.statusCode == 200 ||
          response.statusCode == 204) {
        setState(() {
          createdPost = null;
        });

        showMessage(
          'Data berhasil dihapus',
          Colors.green,
        );
      } else {
        showMessage(
          'Gagal menghapus data (${response.statusCode})',
          Colors.red,
        );
      }
    } catch (e) {
      if (!mounted) return;

      showMessage(
        'Terjadi kesalahan: $e',
        Colors.red,
      );

      debugPrint('DELETE ERROR: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ===================================================
  // SNACKBAR MESSAGE
  // ===================================================

  void showMessage(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
      ),
    );
  }

  // ===================================================
  // ADD POST DIALOG
  // ===================================================

  Future<void> showAddPostDialog() async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) {
        return const AddPostDialog();
      },
    );

    if (result != null) {
      await createPost(
        result['title']!,
        result['body']!,
      );
    }
  }

  // ===================================================
  // UPDATE POST DIALOG
  // ===================================================

  Future<void> showUpdatePostDialog(Post post) async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) {
        return UpdatePostDialog(
          currentPost: post,
        );
      },
    );

    if (result != null) {
      await updatePost(
        post.id,
        result['title']!,
        result['body']!,
      );
    }
  }

  // ===================================================
  // DELETE CONFIRMATION DIALOG
  // ===================================================

  void showDeleteConfirmationDialog(int id) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Konfirmasi Hapus'),
          content: const Text(
            'Apakah Anda yakin ingin menghapus data ini?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                deletePost(id);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  // ===================================================
  // POST CARD
  // ===================================================

  Widget buildPostCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        elevation: 8,
        shadowColor: Colors.indigo.withOpacity(0.3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      createdPost!.title,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo[900],
                      ),
                    ),
                  ),

                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert),
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'update',
                        child: Row(
                          children: [
                            Icon(
                              Icons.edit,
                              size: 18,
                            ),
                            SizedBox(width: 8),
                            Text('Update'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete,
                              size: 18,
                              color: Colors.red,
                            ),
                            SizedBox(width: 8),
                            Text('Delete'),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (value) {
                      if (createdPost == null) return;

                      if (value == 'update') {
                        showUpdatePostDialog(createdPost!);
                      } else if (value == 'delete') {
                        showDeleteConfirmationDialog(
                          createdPost!.id,
                        );
                      }
                    },
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Text(
                createdPost!.body,
                style: TextStyle(
                  fontSize: 18,
                  height: 1.5,
                  color: Colors.blueGrey[900],
                ),
              ),

              const SizedBox(height: 16),

              const Divider(),

              const SizedBox(height: 8),

              Text(
                'ID: ${createdPost!.id}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.blueGrey[700],
                ),
              ),

              const SizedBox(height: 5),

              Text(
                'User ID: ${createdPost!.userId}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.blueGrey[700],
                ),
              ),

              const SizedBox(height: 5),

              Text(
                'Tanggal: ${DateFormat('dd MMMM yyyy HH:mm').format(createdPost!.createdAt)}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.blueGrey[700],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===================================================
  // BUILD UI
  // ===================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Demo CRUD client-server',
        ),
      ),

      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : createdPost == null
          ? Center(
        child: Text(
          'Demo CRUD client-server di Flutter',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: Colors.indigo[900],
          ),
        ),
      )
          : ListView(
        padding: const EdgeInsets.symmetric(
          vertical: 16,
        ),
        children: [
          buildPostCard(),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: isLoading ? null : showAddPostDialog,
        backgroundColor: Colors.indigo[900],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(
          Icons.add,
          size: 28,
          color: Colors.white,
        ),
      ),
    );
  }
}

// =====================================================
// ADD POST DIALOG
// =====================================================

class AddPostDialog extends StatefulWidget {
  const AddPostDialog({super.key});

  @override
  State<AddPostDialog> createState() => _AddPostDialogState();
}

class _AddPostDialogState extends State<AddPostDialog> {
  final titleController = TextEditingController();
  final bodyController = TextEditingController();

  @override
  void dispose() {
    titleController.dispose();
    bodyController.dispose();
    super.dispose();
  }

  void savePost() {
    final title = titleController.text.trim();
    final body = bodyController.text.trim();

    if (title.isEmpty || body.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Nama dan Pekerjaan harus diisi',
          ),
        ),
      );
      return;
    }

    Navigator.pop(
      context,
      {
        'title': title,
        'body': body,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Post'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: titleController,
            decoration: const InputDecoration(
              labelText: 'Nama',
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 12),

          TextField(
            controller: bodyController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Pekerjaan',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Batal'),
        ),

        ElevatedButton(
          onPressed: savePost,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigo[900],
            foregroundColor: Colors.white,
          ),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

// =====================================================
// UPDATE POST DIALOG
// =====================================================

class UpdatePostDialog extends StatefulWidget {
  final Post currentPost;

  const UpdatePostDialog({
    super.key,
    required this.currentPost,
  });

  @override
  State<UpdatePostDialog> createState() =>
      _UpdatePostDialogState();
}

class _UpdatePostDialogState extends State<UpdatePostDialog> {
  late TextEditingController titleController;
  late TextEditingController bodyController;

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(
      text: widget.currentPost.title,
    );

    bodyController = TextEditingController(
      text: widget.currentPost.body,
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    bodyController.dispose();
    super.dispose();
  }

  void updateData() {
    final title = titleController.text.trim();
    final body = bodyController.text.trim();

    if (title.isEmpty || body.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Nama dan Pekerjaan harus diisi',
          ),
        ),
      );
      return;
    }

    Navigator.pop(
      context,
      {
        'title': title,
        'body': body,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Update Post'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: titleController,
            decoration: const InputDecoration(
              labelText: 'Nama',
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 12),

          TextField(
            controller: bodyController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Pekerjaan',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: updateData,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigo[900],
            foregroundColor: Colors.white,
          ),
          child: const Text('Update'),
        ),
      ],
    );
  }
}