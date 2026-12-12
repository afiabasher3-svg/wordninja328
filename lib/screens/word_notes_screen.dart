import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/word_note.dart';
import '../services/supabase_service.dart';
import '../theme/app_colors.dart';

class WordNotesScreen extends StatefulWidget {
  final int? initialTopicId;
  final String? initialMode;

  const WordNotesScreen({super.key, this.initialTopicId, this.initialMode});

  @override
  State<WordNotesScreen> createState() => _WordNotesScreenState();
}

class _WordNotesScreenState extends State<WordNotesScreen> {
  final FlutterTts _tts = FlutterTts();
  final TextEditingController _searchController = TextEditingController();

  List<WordNote> _allWords = [];
  bool _loading = true;
  String? _error;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _initTts();
    _loadWords();
    _searchController.addListener(() {
      setState(() => _query = _searchController.text.trim().toLowerCase());
    });
  }

  Future<void> _initTts() async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.42);
    await _tts.setPitch(1.0);
  }

  Future<void> _loadWords() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final userId = SupabaseService.client.auth.currentUser?.id;
      if (userId == null) return;

      var query = SupabaseService.client
          .from('word_notes')
          .select()
          .eq('user_id', userId)
          .eq('saved', true);

      if (widget.initialTopicId != null) {
        query = query.eq('topic_id', widget.initialTopicId!);
      }
      if (widget.initialMode != null) {
        query = query.eq('mode', widget.initialMode!);
      }

      final response = await query.order('created_at', ascending: false);
      setState(() {
        _allWords = (response as List)
            .map((row) => WordNote.fromMap(row as Map<String, dynamic>))
            .toList();
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Could not load notebook. Pull to refresh.';
        _loading = false;
      });
    }
  }

  Future<void> _speak(String word) async {
    if (word.isEmpty) return;
    await _tts.stop();
    await _tts.speak(word);
  }

  Future<void> _removeFromNotebook(WordNote note) async {
    setState(() {
      _allWords.removeWhere((w) => w.id == note.id);
    });
    try {
      await SupabaseService.client
          .from('word_notes')
          .update({'saved': false})
          .eq('word', note.word)
          .eq('topic_id', note.topicId)
          .eq('mode', note.mode);
    } catch (_) {
      setState(() => _allWords.insert(0, note));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not remove. Try again.')),
        );
      }
    }
  }

  List<WordNote> get _filteredWords {
    if (_query.isEmpty) return _allWords;
    return _allWords
        .where((w) =>
            w.word.toLowerCase().contains(_query) ||
            w.meaning.toLowerCase().contains(_query))
        .toList();
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'popped':
        return AppColors.success;
      case 'missed':
        return AppColors.danger;
      case 'synonym':
        return AppColors.gold;
      default:
        return AppColors.accent;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'popped':
        return 'Popped ✅';
      case 'missed':
        return 'Missed ❌';
      case 'synonym':
        return 'Synonym ⭐';
      default:
        return status;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = _filteredWords;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        title: const Text('📓 My Notebook',
            style: TextStyle(color: AppColors.textPrimary)),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: TextField(
                controller: _searchController,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Search saved words...',
                  hintStyle: const TextStyle(color: AppColors.textHint),
                  prefixIcon:
                      const Icon(Icons.search, color: AppColors.textHint),
                  filled: true,
                  fillColor: AppColors.card,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            // Word count
            if (!_loading && _error == null)
              Padding(
                padding: const EdgeInsets.only(left: 16, bottom: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${words.length} saved word${words.length == 1 ? '' : 's'}',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13),
                  ),
                ),
              ),

            Expanded(child: _buildBody(words)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(List<WordNote> words) {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.primaryLight));
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!,
                style: const TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 12),
            TextButton(
                onPressed: _loadWords,
                child: const Text('Retry',
                    style: TextStyle(color: AppColors.accent))),
          ],
        ),
      );
    }
    if (words.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('📖', style: TextStyle(fontSize: 48)),
              SizedBox(height: 16),
              Text(
                'No saved words yet.',
                style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'Tap the bookmark icon on word cards\nin the Result Screen to save words here.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primaryLight,
      backgroundColor: AppColors.card,
      onRefresh: _loadWords,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        itemCount: words.length,
        itemBuilder: (context, index) => _wordCard(words[index]),
      ),
    );
  }

  Widget _wordCard(WordNote note) {
    final color = _statusColor(note.status);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(color: color, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(note.word,
                        style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.bold)),
                    if (note.pronunciation.isNotEmpty)
                      Text('/${note.pronunciation}/',
                          style: const TextStyle(
                              color: AppColors.accent,
                              fontSize: 13,
                              fontStyle: FontStyle.italic)),
                  ],
                ),
              ),
              // Status badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: color.withOpacity(0.4)),
                ),
                child: Text(_statusLabel(note.status),
                    style: TextStyle(
                        color: color,
                        fontSize: 11,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(note.meaning,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 14)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // TTS
              IconButton(
                icon: const Icon(Icons.volume_up_rounded,
                    color: AppColors.accent, size: 22),
                onPressed: () => _speak(note.word),
                tooltip: 'Pronounce',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 16),
              // Remove from notebook
              IconButton(
                icon: const Icon(Icons.bookmark_remove_rounded,
                    color: AppColors.danger, size: 22),
                onPressed: () => _removeFromNotebook(note),
                tooltip: 'Remove from notebook',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
