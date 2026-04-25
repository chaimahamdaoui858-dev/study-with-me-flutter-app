// lib/widgets/motivation_widget.dart
import 'package:flutter/material.dart';
import 'dart:math';
import '../services/quote_service.dart';
import '../services/quote_cache.dart';

class MotivationWidget extends StatefulWidget {
  final bool showRefreshButton;
  final Color? backgroundColor;
  
  const MotivationWidget({
    super.key,
    this.showRefreshButton = true,
    this.backgroundColor,
  });

  @override
  State<MotivationWidget> createState() => _MotivationWidgetState();
}

class _MotivationWidgetState extends State<MotivationWidget>
    with SingleTickerProviderStateMixin {
  String _quote = "Chargement de la citation...";
  String _author = "";
  bool _isLoading = true;
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  static const Color primaryColor = Color(0xFF7777EE);
  // ✅ SUPPRIMÉ: primaryLight n'était pas utilisé

  final List<String> _motivationEmojis = ['💪', '🎯', '🌟', '🚀', '✨', '🔥', '⭐', '🏆'];

  @override
  void initState() {
    super.initState();
    _setupAnimation();
    _loadQuote();
  }

  void _setupAnimation() {
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadQuote() async {
    setState(() => _isLoading = true);

    try {
      final cached = await QuoteCache.loadQuote();
      if (cached != null && mounted) {
        setState(() {
          _quote = cached['quote']!;
          _author = cached['author']!;
          _isLoading = false;
        });
        _animationController.forward();
        return;
      }

      final quoteData = await QuoteService.fetchRandomQuote();
      
      if (mounted) {
        setState(() {
          _quote = quoteData['quote']!;
          _author = quoteData['author']!;
          _isLoading = false;
        });

        await QuoteCache.saveQuote(_quote, _author);
        
        _animationController.forward(from: 0.0);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _quote = "La persévérance est la clé du succès. Continue ! 💪";
          _author = "Study with Me";
          _isLoading = false;
        });
        _animationController.forward();
      }
    }
  }

  String _getRandomEmoji() {
    final random = Random();
    return _motivationEmojis[random.nextInt(_motivationEmojis.length)];
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        padding: const EdgeInsets.all(20),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: primaryColor.withValues(alpha: 0.2),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withValues(alpha: 0.08),
              blurRadius: 15,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: _isLoading
            ? _buildLoadingState()
            : _buildQuoteContent(),
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
        ),
        SizedBox(height: 16),
        Text(
          'Chargement de l\'inspiration...',
          style: TextStyle(
            color: Colors.grey,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildQuoteContent() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _getRandomEmoji(),
                style: const TextStyle(fontSize: 24),
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Citation du jour',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
            ),
            if (widget.showRefreshButton)
              IconButton(
                onPressed: _loadQuote,
                icon: const Icon(Icons.refresh, color: primaryColor),
                tooltip: 'Nouvelle citation',
              ),
          ],
        ),
        
        const SizedBox(height: 16),
        
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '"$_quote"',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                  height: 1.5,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.left,
              ),
              
              if (_author.isNotEmpty) ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '— $_author',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}