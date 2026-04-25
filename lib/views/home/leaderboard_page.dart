import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({super.key});

  Color _medalColor(int rank) {
    switch (rank) {
      case 0:
        return Colors.amber; // gold
      case 1:
        return Colors.grey;  // silver
      case 2:
        return Colors.brown; // bronze
      default:
        return Colors.blueAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final _fire = FirebaseFirestore.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Classement'),
        backgroundColor: const Color(0xFF7777EE),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _fire.collection('users')
            .orderBy('points', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erreur: ${snapshot.error}'));
          }

          final users = snapshot.data?.docs ?? [];
          if (users.isEmpty) {
            return const Center(child: Text('Aucun utilisateur trouvé'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final data = users[index].data();
              final username = data['username'] ?? 'Utilisateur';
              final points = data['points'] ?? 0;
              final color = _medalColor(index);

              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: color,
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(username, style: const TextStyle(fontWeight: FontWeight.w600)),
                  trailing: Text(
                    '$points pts',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
