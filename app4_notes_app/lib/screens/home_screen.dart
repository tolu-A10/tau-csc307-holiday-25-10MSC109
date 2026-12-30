import 'package:material_ui/material_ui.dart';
import '../models/note.dart';
import '../utils/storage_helper.dart';
import 'add_edit_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Note> _notes = [];
  bool _isLoading = true;

  String _searchText = '';
  String _filter = 'All';

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final savedNotes = await StorageHelper.loadNotes();

    if (!mounted) return;

    setState(() {
      _notes = savedNotes;
      _isLoading = false;
    });
  }

  Future<void> _saveItems() async {
    await StorageHelper.saveNotes(_notes);
  }

  Future<void> _openEditor({Note? note}) async {
    final result = await Navigator.push<Note>(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditScreen(note: note),
      ),
    );

    if (result == null) return;

    setState(() {
      final index = _notes.indexWhere(
            (item) => item.id == result.id,
      );

      if (index == -1) {
        _notes.add(result);
      } else {
        _notes[index] = result;
      }
    });

    await _saveItems();
  }

  Future<void> _togglePin(Note note) async {
    setState(() {
      final index = _notes.indexWhere(
            (item) => item.id == note.id,
      );

      _notes[index] = note.copyWith(
        isPinned: !note.isPinned,
        updatedAt: DateTime.now(),
      );
    });

    await _saveItems();
  }

  Future<void> _toggleCompleted(Note note) async {
    setState(() {
      final index = _notes.indexWhere(
            (item) => item.id == note.id,
      );

      _notes[index] = note.copyWith(
        isCompleted: !note.isCompleted,
        updatedAt: DateTime.now(),
      );
    });

    await _saveItems();
  }

  Future<void> _deleteItem(Note note) async {
    final index = _notes.indexWhere(
          (item) => item.id == note.id,
    );

    if (index == -1) return;

    setState(() {
      _notes.removeAt(index);
    });

    await _saveItems();

    if (!mounted) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Item deleted'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () async {
            setState(() {
              _notes.insert(
                index.clamp(0, _notes.length),
                note,
              );
            });

            await _saveItems();
          },
        ),
      ),
    );
  }

  List<Note> get _filteredNotes {
    final filtered = _notes.where((note) {
      final matchesSearch =
          note.title.toLowerCase().contains(_searchText.toLowerCase()) ||
              note.content.toLowerCase().contains(_searchText.toLowerCase());

      final matchesFilter = _filter == 'All' ||
          (_filter == 'Notes' && !note.isTask) ||
          (_filter == 'Tasks' && note.isTask);

      return matchesSearch && matchesFilter;
    }).toList();

    filtered.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }

      return b.updatedAt.compareTo(a.updatedAt);
    });

    return filtered;
  }

  int get _completedTasks {
    return _notes.where(
          (note) => note.isTask && note.isCompleted,
    ).length;
  }

  int get _totalTasks {
    return _notes.where((note) => note.isTask).length;
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();

    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return 'Today';
    }

    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF356859),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your workspace',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${_notes.length} saved items',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$_completedTasks of $_totalTasks tasks completed',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.folder_open_outlined,
            color: Colors.white,
            size: 45,
          ),
        ],
      ),
    );
  }

  Widget _buildItemCard(Note note) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _openEditor(note: note),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (note.isTask)
                Padding(
                  padding: const EdgeInsets.only(right: 10, top: 2),
                  child: Checkbox(
                    value: note.isCompleted,
                    onChanged: (_) => _toggleCompleted(note),
                  ),
                )
              else
                Container(
                  width: 38,
                  height: 38,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE7F1ED),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.description_outlined,
                    color: Color(0xFF356859),
                  ),
                ),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            note.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              decoration: note.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: note.isCompleted
                                  ? Colors.grey
                                  : const Color(0xFF20332D),
                            ),
                          ),
                        ),
                        if (note.isPinned)
                          const Icon(
                            Icons.push_pin,
                            size: 16,
                            color: Color(0xFF356859),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      note.content,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                        decoration: note.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(
                          note.isTask
                              ? Icons.check_circle_outline
                              : Icons.note_alt_outlined,
                          size: 14,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          note.isTask ? 'Task' : 'Note',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          Icons.access_time,
                          size: 13,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatDate(note.updatedAt),
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'pin') {
                    _togglePin(note);
                  } else if (value == 'delete') {
                    _deleteItem(note);
                  } else if (value == 'edit') {
                    _openEditor(note: note);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: const Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 19),
                        SizedBox(width: 10),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'pin',
                    child: Row(
                      children: [
                        Icon(
                          note.isPinned
                              ? Icons.push_pin_outlined
                              : Icons.push_pin,
                          size: 19,
                        ),
                        const SizedBox(width: 10),
                        Text(note.isPinned ? 'Unpin' : 'Pin'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline,
                            color: Colors.red, size: 19),
                        SizedBox(width: 10),
                        Text('Delete'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayedNotes = _filteredNotes;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Notes',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: _loadItems,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
                children: [
                  _buildSummaryCard(),

                  const SizedBox(height: 22),

                  const Text(
                    'Stay organised',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF20332D),
                    ),
                  ),

                  const SizedBox(height: 14),

                  TextField(
                    onChanged: (value) {
                      setState(() {
                        _searchText = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search notes and tasks...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Wrap(
                    spacing: 8,
                    children: ['All', 'Notes', 'Tasks'].map((filter) {
                      return ChoiceChip(
                        label: Text(filter),
                        selected: _filter == filter,
                        onSelected: (_) {
                          setState(() {
                            _filter = filter;
                          });
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Your items',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${displayedNotes.length} items',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  if (displayedNotes.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 45),
                      child: Column(
                        children: [
                          Icon(
                            Icons.note_alt_outlined,
                            size: 55,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _searchText.isNotEmpty
                                ? 'No matching items found'
                                : 'Nothing here yet',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Tap the button below to add something.',
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...displayedNotes.map(_buildItemCard),
                ],
              ),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add),
        label: const Text('Add Item'),
      ),
    );
  }
}
