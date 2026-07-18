import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/phone_provider.dart';
import '../../../core/models/phone_history_model.dart';

class PhoneHistoryScreen extends StatefulWidget {
  final int phoneId;
  const PhoneHistoryScreen({super.key, required this.phoneId});

  @override
  State<PhoneHistoryScreen> createState() => _PhoneHistoryScreenState();
}

class _PhoneHistoryScreenState extends State<PhoneHistoryScreen> {
  List<PhoneHistoryModel> _history = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final history = await context
        .read<PhoneProvider>()
        .getPhoneHistory(widget.phoneId);
    setState(() {
      _history = history;
      _loading = false;
    });
  }

  Future<void> _addNote() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Note'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Write a note about this phone...',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty && mounted) {
      await context.read<PhoneProvider>().addCustomHistory(
            widget.phoneId,
            'Note',
            result,
          );
      await _load();
    }
  }

  IconData _actionIcon(String action) {
    switch (action.toLowerCase()) {
      case 'added':
        return Icons.add_circle;
      case 'sold':
        return Icons.sell;
      case 'updated':
        return Icons.edit;
      case 'reserved':
        return Icons.bookmark;
      case 'note':
        return Icons.note;
      default:
        return Icons.info;
    }
  }

  Color _actionColor(String action) {
    switch (action.toLowerCase()) {
      case 'added':
        return Colors.blue;
      case 'sold':
        return Colors.red;
      case 'updated':
        return Colors.orange;
      case 'reserved':
        return Colors.purple;
      case 'note':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final phone = context.read<PhoneProvider>().getPhoneById(widget.phoneId);

    return Scaffold(
      appBar: AppBar(
        title: Text('${phone?.brand ?? ''} ${phone?.model ?? ''} History'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _history.isEmpty
              ? const Center(
                  child: Text('No history yet', style: TextStyle(color: Colors.grey)),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _history.length,
                  itemBuilder: (context, index) {
                    final item = _history[index];
                    final date = DateTime.tryParse(item.createdAt);
                    final formatted = date != null
                        ? DateFormat('dd MMM yyyy, HH:mm').format(date)
                        : item.createdAt;

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor:
                                  _actionColor(item.action).withOpacity(0.15),
                              child: Icon(_actionIcon(item.action),
                                  color: _actionColor(item.action), size: 18),
                            ),
                            if (index < _history.length - 1)
                              Container(
                                  width: 2, height: 40, color: Colors.grey[300]),
                          ],
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.action,
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: _actionColor(item.action))),
                                if (item.description != null)
                                  Text(item.description!),
                                Text(formatted,
                                    style: const TextStyle(
                                        color: Colors.grey, fontSize: 12)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNote,
        child: const Icon(Icons.add_comment),
      ),
    );
  }
}
