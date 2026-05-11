import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

void main() {
  runApp(const MemoryMatchApp());
}

class MemoryMatchApp extends StatelessWidget {
  const MemoryMatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Memory Match Game',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF),
          brightness: Brightness.light,
        ),
      ),
      home: const MemoryGameScreen(),
    );
  }
}

class GameCard {
  final int id;
  final String emoji;
  bool isFlipped;
  bool isMatched;

  GameCard({
    required this.id,
    required this.emoji,
    this.isFlipped = false,
    this.isMatched = false,
  });
}

class MemoryGameScreen extends StatefulWidget {
  const MemoryGameScreen({super.key});

  @override
  State<MemoryGameScreen> createState() => _MemoryGameScreenState();
}

class _MemoryGameScreenState extends State<MemoryGameScreen> {
  final List<String> _cardIcons = [
    '🍎',
    '🚀',
    '🎮',
    '⭐',
    '🐼',
    '🎧',
    '⚽',
    '🌈',
  ];

  late List<GameCard> _cards;
  GameCard? _firstCard;
  GameCard? _secondCard;

  int _moves = 0;
  int _score = 0;
  int _seconds = 0;
  bool _isChecking = false;
  bool _gameStarted = false;

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startNewGame() {
    final List<GameCard> newCards = [];
    int id = 0;

    for (final icon in _cardIcons) {
      newCards.add(GameCard(id: id++, emoji: icon));
      newCards.add(GameCard(id: id++, emoji: icon));
    }

    newCards.shuffle(Random());

    setState(() {
      _cards = newCards;
      _firstCard = null;
      _secondCard = null;
      _moves = 0;
      _score = 0;
      _seconds = 0;
      _isChecking = false;
      _gameStarted = false;
    });

    _timer?.cancel();
  }

  void _startTimer() {
    if (_gameStarted) return;

    _gameStarted = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _seconds++;
      });
    });
  }

  void _onCardTap(GameCard selectedCard) {
    if (_isChecking || selectedCard.isFlipped || selectedCard.isMatched) return;

    _startTimer();

    setState(() {
      selectedCard.isFlipped = true;

      if (_firstCard == null) {
        _firstCard = selectedCard;
      } else {
        _secondCard = selectedCard;
        _moves++;
        _checkMatch();
      }
    });
  }

  void _checkMatch() {
    if (_firstCard == null || _secondCard == null) return;

    _isChecking = true;

    if (_firstCard!.emoji == _secondCard!.emoji) {
      Future.delayed(const Duration(milliseconds: 500), () {
        setState(() {
          _firstCard!.isMatched = true;
          _secondCard!.isMatched = true;
          _score += 10;
          _firstCard = null;
          _secondCard = null;
          _isChecking = false;
        });

        _checkGameComplete();
      });
    } else {
      Future.delayed(const Duration(milliseconds: 900), () {
        setState(() {
          _firstCard!.isFlipped = false;
          _secondCard!.isFlipped = false;
          _firstCard = null;
          _secondCard = null;
          _isChecking = false;
        });
      });
    }
  }

  void _checkGameComplete() {
    final bool allMatched = _cards.every((card) => card.isMatched);

    if (allMatched) {
      _timer?.cancel();

      Future.delayed(const Duration(milliseconds: 300), () {
        if (!mounted) return;

        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              title: const Text(
                '🎉 Congratulations!',
                textAlign: TextAlign.center,
              ),
              content: Text(
                'You completed the game!\n\n'
                    'Score: $_score\n'
                    'Moves: $_moves\n'
                    'Time: ${_formatTime(_seconds)}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              actionsAlignment: MainAxisAlignment.center,
              actions: [
                FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _startNewGame();
                  },
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('Play Again'),
                ),
              ],
            );
          },
        );
      });
    }
  }

  String _formatTime(int totalSeconds) {
    final int minutes = totalSeconds ~/ 60;
    final int seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF6C63FF),
              Color(0xFF836FFF),
              Color(0xFFFFC371),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final bool isWide = constraints.maxWidth > 600;
              final double maxGameWidth = isWide ? 500 : constraints.maxWidth;

              return Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxGameWidth),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 16),
                        _buildStatsPanel(),
                        const SizedBox(height: 18),
                        Expanded(child: _buildGameGrid()),
                        const SizedBox(height: 14),
                        _buildRestartButton(),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
      ),
      child: const Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: Colors.white,
            child: Icon(
              Icons.psychology_alt_rounded,
              color: Color(0xFF6C63FF),
              size: 30,
            ),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Memory Match',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Find all matching pairs',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsPanel() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Icons.star_rounded,
            label: 'Score',
            value: _score.toString(),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatCard(
            icon: Icons.touch_app_rounded,
            label: 'Moves',
            value: _moves.toString(),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatCard(
            icon: Icons.timer_rounded,
            label: 'Time',
            value: _formatTime(_seconds),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF6C63FF), size: 25),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              fontSize: 17,
              color: Color(0xFF2D2A4A),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameGrid() {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _cards.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemBuilder: (context, index) {
        return _buildCard(_cards[index]);
      },
    );
  }

  Widget _buildCard(GameCard card) {
    final bool showFront = card.isFlipped || card.isMatched;

    return GestureDetector(
      onTap: () => _onCardTap(card),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: showFront ? Colors.white : const Color(0xFF2D2A4A),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: showFront
                ? Colors.white
                : Colors.white.withValues(alpha: 0.45),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha : 0.20),
              blurRadius: 12,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: showFront
                ? Text(
              card.emoji,
              key: ValueKey(card.id),
              style: const TextStyle(fontSize: 34),
            )
                : const Icon(
              Icons.question_mark_rounded,
              key: ValueKey('back'),
              color: Colors.white,
              size: 38,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRestartButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton.icon(
        onPressed: _startNewGame,
        style: FilledButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF6C63FF),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        icon: const Icon(Icons.restart_alt_rounded),
        label: const Text(
          'Restart Game',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

