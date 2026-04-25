import 'package:flutter/material.dart';
import '../../services/subject_service.dart';
import '../../widgets/subject_card.dart';
import '../../models/subject_model.dart';

class SubjectsPage extends StatelessWidget {
  const SubjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final SubjectService subjectService = SubjectService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Subjects'),
      ),
      body: FutureBuilder<List<SubjectModel>>(
        future: subjectService.getSubjects(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No subjects found.'));
          } else {
            final subjects = snapshot.data!;
            return ListView.builder(
              itemCount: subjects.length,
              itemBuilder: (context, index) {
                return SubjectCard(subject: subjects[index]);
              },
            );
          }
        },
      ),
    );
  }
}
