import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import '../models/note.dart';
import '../services/storage_service.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final String studentName;
  final String studentId;

  const HomeScreen({super.key, required this.studentName, required this.studentId});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late StorageService _storage;
  List<Note> _notes = [];
  List<Note> _filtered = [];
  String _query = '';

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    _storage = await StorageService.getInstance();
    _loadNotes();
  }

  void _loadNotes() {
    final notes = _storage.loadNotes();
    setState(() {
      _notes = notes..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      _applyFilter();
    });
  }

  void _applyFilter() {
    if (_query.isEmpty) {
      _filtered = List.from(_notes);
    } else {
      _filtered = _notes.where((n) => n.title.toLowerCase().contains(_query.toLowerCase())).toList();
    }
  }

  Future<void> _openDetail({Note? note}) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetailScreen(note: note)));
    _loadNotes();
  }

  Future<bool?> _confirmDelete(BuildContext ctx) async {
    return showDialog<bool>(context: ctx, builder: (c) {
      return AlertDialog(
        title: const Text('Xác nhận'),
        content: const Text('Bạn có chắc chắn muốn xóa ghi chú này không?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: const Text('Hủy')),
          TextButton(onPressed: () => Navigator.of(c).pop(true), child: const Text('OK')),
        ],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final title = 'Smart Note - ${widget.studentName} - ${widget.studentId}';
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Tìm kiếm tiêu đề...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.grey.shade100,
              contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
            ),
            onChanged: (v) => setState(() {
              _query = v;
              _applyFilter();
            }),
          ),
        ),
        Expanded(child: _buildBody()),
      ]),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openDetail(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody() {
    if (_filtered.isEmpty) {
      return Center(
        child: Opacity(
          opacity: 0.6,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.note_add, size: 120, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            const Text('Bạn chưa có ghi chú nào, hãy tạo mới nhé!', style: TextStyle(fontSize: 16)),
          ]),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: MasonryGridView.count(
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        itemCount: _filtered.length,
        itemBuilder: (context, index) {
          final note = _filtered[index];
          return Dismissible(
            key: Key(note.id),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 16),
              color: Colors.red,
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            confirmDismiss: (direction) async {
              final ok = await _confirmDelete(context);
              if (ok == true) {
                await _storage.delete(note.id);
                _loadNotes();
                return true;
              }
              return false;
            },
            child: GestureDetector(
              onTap: () => _openDetail(note: note),
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 2,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(note.title.isEmpty ? '(Không có tiêu đề)' : note.title,
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(note.content, maxLines: 3, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey.shade700)),
                    const SizedBox(height: 12),
                    Align(
                        alignment: Alignment.bottomRight,
                        child: Text(DateFormat('dd/MM/yyyy HH:mm').format(note.updatedAt), style: TextStyle(fontSize: 12, color: Colors.grey.shade600))),
                  ]),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
