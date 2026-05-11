// lib/student/student_notes_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class StudentNotesPage extends StatefulWidget {
  const StudentNotesPage({super.key});

  @override
  State<StudentNotesPage> createState() => _StudentNotesPageState();
}

class _StudentNotesPageState extends State<StudentNotesPage> with TickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  late AnimationController _listHeaderAnimController;
  late Animation<double> _listHeaderOpacity;
  late Animation<Offset> _listHeaderOffset;

  final Color _primaryColor = const Color(0xFF4A4A4A);
  final Color _accentColor = const Color(0xFF6B584E);
  final Color _backgroundColor = const Color(0xFFEFE8DA);
  final Color _cardColor = Colors.white;

  @override
  void initState() {
    super.initState();
    _listHeaderAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _listHeaderOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _listHeaderAnimController, curve: Curves.easeOut),
    );
    _listHeaderOffset = Tween<Offset>(begin: const Offset(0.0, 0.1), end: Offset.zero).animate(
      CurvedAnimation(parent: _listHeaderAnimController, curve: Curves.easeOut),
    );
    _listHeaderAnimController.forward();
  }

  @override
  void dispose() {
    _listHeaderAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: Text(
          "Class Notes",
          style: GoogleFonts.merriweather(
            fontWeight: FontWeight.w800,
            color: Colors.white,
            fontSize: 22,
          ),
        ),
        centerTitle: false,
        backgroundColor: _primaryColor,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [_primaryColor, _accentColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          SlideTransition(
            position: _listHeaderOffset,
            child: FadeTransition(
              opacity: _listHeaderOpacity,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Text(
                  "Available Notes",
                  style: GoogleFonts.merriweather(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: _primaryColor,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 15),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              // Only show notes admins marked as visible
              stream: _firestore
                 .collection('notes')
                 .where('visibleToStudents', isEqualTo: true)
                 .orderBy('lastModified', descending: true)
                 .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error loading notes: ${snapshot.error}',
                      style: GoogleFonts.montserrat(color: Colors.red),
                    ),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: _accentColor));
                }

                final notes = snapshot.data!.docs;

                if (notes.isEmpty) {
                  return Center(
                    child: Text(
                      "No notes available yet.",
                      style: GoogleFonts.montserrat(fontSize: 16, color: Colors.grey[600]),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: notes.length,
                  itemBuilder: (context, index) {
                    final noteData = notes[index].data() as Map<String, dynamic>;
                    return StudentNoteCard(
                      noteData: noteData,
                      primaryColor: _primaryColor,
                      accentColor: _accentColor,
                      cardColor: _cardColor,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Read-only card
class StudentNoteCard extends StatelessWidget {
  final Map<String, dynamic> noteData;
  final Color primaryColor;
  final Color accentColor;
  final Color cardColor;

  const StudentNoteCard({
    super.key,
    required this.noteData,
    required this.primaryColor,
    required this.accentColor,
    required this.cardColor,
  });

  @override
  Widget build(BuildContext context) {
    final DateTime lastModified = (noteData['lastModified'] as Timestamp?)?.toDate()?? DateTime.now();
    final String formattedDate = DateFormat('MMM d, yyyy').format(lastModified);
    final List<String> tags = (noteData['tags'] as List<dynamic>?)?.map((t) => t.toString()).toList()?? [];

    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade300, width: 0.8),
      ),
      color: cardColor,
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        leading: CircleAvatar(
          backgroundColor: accentColor,
          child: const Icon(Icons.description_outlined, color: Colors.white),
        ),
        title: Text(
          noteData['title']?? 'Untitled Note',
          style: GoogleFonts.merriweather(
            fontWeight: FontWeight.w700,
            fontSize: 17,
            color: primaryColor,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Updated: $formattedDate',
                style: GoogleFonts.montserrat(fontSize: 13, color: Colors.grey[700])),
            if (tags.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Wrap(
                  spacing: 6.0,
                  children: tags
                     .map((tag) => Chip(
                            label: Text(tag, style: GoogleFonts.montserrat(fontSize: 11, color: accentColor)),
                            backgroundColor: Colors.grey.shade200,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                          ))
                     .toList(),
                ),
              ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Text(
              noteData['content']?? 'No content provided.',
              style: GoogleFonts.montserrat(fontSize: 14, color: Colors.grey[800], height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}