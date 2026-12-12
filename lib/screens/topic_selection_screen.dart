import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/topic.dart';
import 'game_screen.dart';
import '../theme/app_colors.dart';

class TopicSelectionScreen extends StatefulWidget {
  final String mode;
  final String gameType;
  const TopicSelectionScreen(
      {super.key, required this.mode, this.gameType = 'survival'});

  @override
  State<TopicSelectionScreen> createState() => _TopicSelectionScreenState();
}

class _TopicSelectionScreenState extends State<TopicSelectionScreen> {
  List<Map<String, dynamic>> _topics = [];
  bool _loading = true;
  final Set<dynamic> _selectedIds = {};

  @override
  void initState() {
    super.initState();
    _loadTopics();
  }

  Future<void> _loadTopics() async {
    final data =
        await Supabase.instance.client.from('topics').select().order('id');
    setState(() {
      _topics = List<Map<String, dynamic>>.from(data);
      _loading = false;
    });
  }

  Color _hexToColor(String hex) {
    return Color(int.parse('FF$hex', radix: 16));
  }

  void _toggleTopic(dynamic id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _startGame() {
    final selected = _topics
        .where((t) => _selectedIds.contains(t['id']))
        .map((t) => Topic(
              id: t['id'],
              name: t['name'],
              emoji: t['emoji'],
              themeColor: _hexToColor(t['theme_color']),
              bgColor: _hexToColor(t['bg_color']),
            ))
        .toList();
    if (selected.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen(
          mode: widget.mode,
          gameType: widget.gameType,
          topics: selected,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          Positioned(
              top: -120,
              left: -80,
              child: Container(
                  width: 380,
                  height: 380,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary.withOpacity(0.2)))),
          Positioned(
              bottom: -100,
              right: -60,
              child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.accent.withOpacity(0.12)))),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Back button
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_rounded,
                          color: AppColors.textSecondary),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Header
                  Text(
                    widget.mode == 'easy' ? '🟢 Word Pop' : '🔴 Synonym Pop',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 24,
                        fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Select one or more topics to begin',
                    textAlign: TextAlign.center,
                    style:
                        TextStyle(color: AppColors.textSecondary, fontSize: 14),
                  ),
                  const SizedBox(height: 24),

                  // Topics Grid
                  Expanded(
                    child: _loading
                        ? const Center(
                            child: CircularProgressIndicator(
                                color: AppColors.primary))
                        : GridView.builder(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              childAspectRatio: 1.0,
                            ),
                            itemCount: _topics.length,
                            itemBuilder: (context, index) {
                              final topic = _topics[index];
                              final bgColor = _hexToColor(topic['bg_color']);
                              final themeColor =
                                  _hexToColor(topic['theme_color']);
                              final isSelected =
                                  _selectedIds.contains(topic['id']);
                              return GestureDetector(
                                onTap: () => _toggleTopic(topic['id']),
                                child: Stack(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        color: bgColor.withOpacity(0.3),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                            color: themeColor.withOpacity(0.5),
                                            width: 1.5),
                                        boxShadow: [
                                          BoxShadow(
                                              color:
                                                  themeColor.withOpacity(0.2),
                                              blurRadius: 12,
                                              offset: const Offset(0, 4))
                                        ],
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(topic['emoji'],
                                              style: const TextStyle(
                                                  fontSize: 48)),
                                          const SizedBox(height: 12),
                                          Text(topic['name'],
                                              style: const TextStyle(
                                                  color: AppColors.textPrimary,
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.w700)),
                                        ],
                                      ),
                                    ),
                                    if (isSelected)
                                      Positioned(
                                        top: 8,
                                        right: 8,
                                        child: Container(
                                          padding: const EdgeInsets.all(3),
                                          decoration: BoxDecoration(
                                            color: themeColor,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(Icons.check,
                                              color: Colors.white, size: 13),
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 16),

                  // Start button
                  SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _selectedIds.isEmpty ? null : _startGame,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        disabledBackgroundColor: AppColors.card,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: Text(
                        _selectedIds.isEmpty
                            ? 'Select at least 1 topic'
                            : 'Start Game (${_selectedIds.length} topic${_selectedIds.length > 1 ? 's' : ''})',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
