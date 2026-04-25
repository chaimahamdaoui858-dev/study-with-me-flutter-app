// ============================================
// HELP CENTER PAGE
// ============================================
import 'package:flutter/material.dart';

class HelpCenterPage extends StatelessWidget {
  const HelpCenterPage({super.key});

  static const Color primaryColor = Color(0xFF7777EE);
  static const Color primaryLight = Color(0xFF9999FF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Centre d'aide",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primaryColor, primaryLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                children: [
                  Icon(Icons.help_outline, color: Colors.white, size: 40),
                  SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Besoin d'aide ?",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          "Trouvez les réponses à vos questions",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 30),
            
            // Questions fréquentes
            const Text(
              "Questions fréquentes",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 15),
            
            _buildFAQItem(
              icon: Icons.school,
              question: "Comment utiliser l'application ?",
              answer: "Study with Me est une application de gestion d'études. Créez vos matières, planifiez vos sessions avec le Pomodoro Timer, et suivez votre progression.",
            ),
            
            _buildFAQItem(
              icon: Icons.person,
              question: "Comment modifier mon profil ?",
              answer: "Allez dans Paramètres > Compte > Modifier le profil. Vous pouvez y changer votre nom d'affichage.",
            ),
            
            _buildFAQItem(
              icon: Icons.language,
              question: "Comment changer la langue ?",
              answer: "Allez dans Paramètres > Compte > Langue. Vous pouvez choisir entre Français, English et العربية.",
            ),
            
            _buildFAQItem(
              icon: Icons.timer,
              question: "Comment fonctionne le Pomodoro ?",
              answer: "Le Pomodoro Timer vous aide à rester concentré avec des sessions de 25 minutes de travail suivies de 5 minutes de pause.",
            ),
            
            _buildFAQItem(
              icon: Icons.calendar_today,
              question: "Comment utiliser le calendrier ?",
              answer: "Ajoutez vos DS, présentations et révisions dans le calendrier pour mieux organiser votre temps d'étude.",
            ),
            
            _buildFAQItem(
              icon: Icons.music_note,
              question: "À quoi sert l'Ambiance sonore ?",
              answer: "Créez l'ambiance parfaite pour étudier avec nos sons relaxants : musique calme, café, pluie, nature, etc.",
            ),
            
            const SizedBox(height: 30),
            
            // Contact support
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Column(
                children: [
                  Icon(Icons.support_agent, color: primaryColor, size: 40),
                  const SizedBox(height: 10),
                  const Text(
                    "Vous ne trouvez pas votre réponse ?",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    "Notre équipe de support est là pour vous aider",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13),
                  ),
                  const SizedBox(height: 15),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.pushNamed(context, '/contact'),
                    icon: const Icon(Icons.email, color: Colors.white),
                    label: const Text(
                      "Contactez-nous",
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAQItem({
    required IconData icon,
    required String question,
    required String answer,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: ExpansionTile(
        leading: Icon(icon, color: primaryColor),
        title: Text(
          question,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              answer,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}