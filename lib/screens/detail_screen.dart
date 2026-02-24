import 'dart:async';

import 'package:flutter/material.dart';

import '../models/note.dart';
import '../services/storage_service.dart';

class DetailScreen extends StatefulWidget {
  final Note? note;

  const DetailScreen({super.key, this.note});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> with WidgetsBindingObserver {
  late Note _note;
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  StorageService? _storage;
  Timer? _autosaveTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _note = widget.note ?? Note.createNew();
    _titleCtrl.text = _note.title;
    _contentCtrl.text = _note.content;
    StorageService.getInstance().then((s) => _storage = s);

    // Periodic autosave (every 5 seconds) to increase chance of persistence
    _autosaveTimer = Timer.periodic(const Duration(seconds: 5), (_) => _saveIfNeeded());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _autosaveTimer?.cancel();
    _saveIfNeeded();
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // When app goes to background or is detached, try to save current note
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive || state == AppLifecycleState.detached) {
      _saveIfNeeded();
    }
  }

  Future<void> _saveIfNeeded() async {
    if (!mounted) return;
    final newTitle = _titleCtrl.text.trim();
    final newContent = _contentCtrl.text;
    _storage ??= await StorageService.getInstance();
    if (newTitle != _note.title || newContent != _note.content) {
      _note.title = newTitle;
      _note.content = newContent;
      _note.updatedAt = DateTime.now();
      await _storage!.addOrUpdate(_note);
    }
  }

  Future<bool> _onWillPop() async {
    await _saveIfNeeded();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Soạn ghi chú'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(children: [
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(hintText: 'Tiêu đề', border: InputBorder.none),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              maxLines: 1,
            ),
            const SizedBox(height: 8),
            Expanded(
              child: TextField(
                controller: _contentCtrl,
                decoration: const InputDecoration(hintText: 'Nội dung...', border: InputBorder.none),
                keyboardType: TextInputType.multiline,
                maxLines: null,
                expands: true,
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
