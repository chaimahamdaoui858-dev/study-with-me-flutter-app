import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/language_service.dart';

class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key});

  static const Color primaryColor = Color(0xFF7777EE);

  @override
  Widget build(BuildContext context) {
    final langService = Provider.of<LanguageService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Langue",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryColor,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          
          // Description
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.language, color: primaryColor, size: 30),
                  const SizedBox(width: 15),
                  const Expanded(
                    child: Text(
                      "Choisissez votre langue préférée",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 20),

          _buildLanguageTile(
            context,
            "🇫🇷 Français",
            langService.currentLanguage == "fr",
            () => langService.changeLanguage("fr"),
          ),

          _buildLanguageTile(
            context,
            "🇬🇧 English",
            langService.currentLanguage == "en",
            () => langService.changeLanguage("en"),
          ),

          _buildLanguageTile(
            context,
            "🇹🇳 العربية",
            langService.currentLanguage == "ar",
            () => langService.changeLanguage("ar"),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageTile(
    BuildContext context,
    String language,
    bool selected,
    VoidCallback onTap,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      decoration: BoxDecoration(
        color: selected ? primaryColor.withValues(alpha: 0.1) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected ? primaryColor : Colors.grey[300]!,
          width: selected ? 2 : 1,
        ),
      ),
      child: ListTile(
        title: Text(
          language,
          style: TextStyle(
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            color: selected ? primaryColor : Colors.grey[800],
            fontSize: 16,
          ),
        ),
        trailing: selected
            ? Icon(Icons.check_circle, color: primaryColor, size: 28)
            : Icon(Icons.circle_outlined, color: Colors.grey[400], size: 28),
        onTap: onTap,
      ),
    );
  }
}
