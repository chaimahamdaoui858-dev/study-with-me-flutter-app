// lib/views/motivation_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/quote_service.dart';
import '../services/quote_cache.dart';

class MotivationPage extends StatefulWidget {
  const MotivationPage({super.key});

  @override
  State<MotivationPage> createState() => _MotivationPageState();
}
class _MotivationPageState extends State<MotivationPage> {
  String _currentQuote = "";
  String _currentAuthor = "";
  bool _isLoading = true;
  List<Map<String, String>> _favoriteQuotes = [];
  static const Color primaryColor = Color(0xFF7777EE);
  static const Color primaryLight = Color(0xFF9999FF);
  @override
  void initState() {
    super.initState();
    _loadQuote();
    _loadFavorites();
  }

  Future<void> _loadQuote() async {
    setState(() => _isLoading = true);

    try {
      final cached = await QuoteCache.loadQuote();
      if (cached != null && mounted) {
        setState(() {
          _currentQuote = cached['quote']!;
          _currentAuthor = cached['author']!;
        });
      }

      final quoteData = await QuoteService.fetchRandomQuote();
      if (mounted) {
        setState(() {
          _currentQuote = quoteData['quote']!;
          _currentAuthor = quoteData['author']!;
          _isLoading = false;
        });
                 await QuoteCache.saveQuote(_currentQuote, _currentAuthor);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
               _currentQuote = "Chaque jour est une nouvelle opportunité de progresser.";
              _currentAuthor = "Study with Me";
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadFavorites() async {
    final saved = await QuoteCache.loadQuotesList();
    if (saved != null && mounted) {
      setState(() => _favoriteQuotes = saved);
    }
  }

  void _addToFavorites() {
    if (_currentQuote.isEmpty) return;

    final alreadyExists = _favoriteQuotes.any(
      (q) => q['quote'] == _currentQuote,
    );

    if (alreadyExists) {
      _showSnackBar('Citation déjà dans les favoris');
      return;
    }

    setState(() {
      _favoriteQuotes.add({
        'quote': _currentQuote,
        'author': _currentAuthor,
      });
    });

    QuoteCache.saveQuotesList(_favoriteQuotes);
    _showSnackBar('Ajouté aux favoris ⭐');
  }

  void _removeFavorite(int index) {
    setState(() => _favoriteQuotes.removeAt(index));
    QuoteCache.saveQuotesList(_favoriteQuotes);
    _showSnackBar('Retiré des favoris');
  }

  void _copyToClipboard() {
    final text = '"$_currentQuote"\n— $_currentAuthor';
    Clipboard.setData(ClipboardData(text: text));
    _showSnackBar('Citation copiée 📋');
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Citations Motivantes',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryColor,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              primaryColor.withValues(alpha: 0.05),
              Colors.white,
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCurrentQuoteCard(),
              const SizedBox(height: 30),
              _buildFavoritesSection(),
            ],
          ),
        ),
      ),
    );
  }

          Widget _buildCurrentQuoteCard() {
         return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryColor, primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.white),
            )
          : Column(
              children: [
                const Icon(
                  Icons.format_quote,
                  size: 50,
                  color: Colors.white70,
                ),
                const SizedBox(height: 20),
                
                Text(
                  _currentQuote,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                    height: 1.6,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: 20),
                
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '— $_currentAuthor',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
                
                const SizedBox(height: 30),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildActionButton(
                      icon: Icons.refresh,
                      label: 'Nouvelle',
                      onPressed: _loadQuote,
                    ),
                    _buildActionButton(
                      icon: Icons.favorite_border,
                      label: 'Favoris',
                      onPressed: _addToFavorites,
                    ),
                    _buildActionButton(
                      icon: Icons.copy,
                      label: 'Copier',
                      onPressed: _copyToClipboard,
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFavoritesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.star, color: Colors.amber, size: 28),
            const SizedBox(width: 10),
            const Text(
              'Mes Citations Favorites',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 16),
        if (_favoriteQuotes.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: Column(
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 60,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Aucune citation favorite.\nAppuyez sur ⭐ pour en ajouter !',
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 15,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
                itemCount: _favoriteQuotes.length,
              itemBuilder: (context, index) {
               final quote = _favoriteQuotes[index];
              return _buildFavoriteCard(
                  quote['quote']!,
                quote['author']!,
                index,
              );
            },
          ),
      ],
    );
  }
  Widget _buildFavoriteCard(String quote, String author, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [    Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.format_quote,
                  color: primaryColor,
                  size: 24,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    quote,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _removeFavorite(index),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 34),
              child: Text(
                '— $author',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[600],
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}