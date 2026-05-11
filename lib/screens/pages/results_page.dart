// lib/student/student_results_page.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart'; // For clean typography
import 'package:intl/intl.dart'; // For date formatting
import 'package:url_launcher/url_launcher.dart'; // For launching URLs

class StudentResultsPage extends StatefulWidget {
  const StudentResultsPage({super.key});

  @override
  State<StudentResultsPage> createState() => _StudentResultsPageState();
}

class _StudentResultsPageState extends State<StudentResultsPage> with TickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Placeholder for the current student's ID
  // In a real app, you'd get this from FirebaseAuth or your user management system.
  final String _currentStudentId = FirebaseAuth.instance.currentUser!.uid;

  // Animation controllers for the header sections
  late AnimationController _headerAnimController;
  late Animation<double> _headerOpacity;
  late Animation<Offset> _headerOffset;

  late AnimationController _listHeaderAnimController;
  late Animation<double> _listHeaderOpacity;
  late Animation<Offset> _listHeaderOffset;

  // Minimalist Zen theme colors (consistent with admin results)
  final Color _primaryColor = const Color(0xFF4CAF50); // Muted Green
  final Color _secondaryColor = const Color(0xFF8BC34A); // Lighter Green
  final Color _accentColor = const Color(0xFF607D8B); // Cool Grey
  final Color _backgroundColor = const Color(0xFFF5F5F5); // Off-White
  final Color _cardColor = Colors.white; // Pure White for cards
  final Color _textColor = Colors.grey.shade800;
  final Color _hintColor = Colors.grey.shade500;
  final Color _borderColor = Colors.grey.shade300;
  final Color _errorColor = const Color(0xFFEF5350); // Soft Red for errors

  @override
  void initState() {
    super.initState();

    _headerAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _headerOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _headerAnimController, curve: Curves.easeOut),
    );
    _headerOffset = Tween<Offset>(begin: const Offset(0.0, 0.1), end: Offset.zero).animate(
      CurvedAnimation(parent: _headerAnimController, curve: Curves.easeOut),
    );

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

    _headerAnimController.forward();
    _listHeaderAnimController.forward();
  }

  @override
  void dispose() {
    _headerAnimController.dispose();
    _listHeaderAnimController.dispose();
    super.dispose();
  }

  // Helper for consistent SnackBar messages
  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.inter(color: _cardColor)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(10),
      ),
    );
  }

  // Function to launch URL
  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      _showSnackBar('Could not launch $url', _errorColor);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: Text(
          "My Results",
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w700,
            color: _textColor,
            fontSize: 20,
          ),
        ),
        centerTitle: false,
        backgroundColor: _cardColor, // White app bar
        elevation: 0.5, // Subtle shadow for AppBar
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.grey),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SlideTransition(
              position: _headerOffset,
              child: FadeTransition(
                opacity: _headerOpacity,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Your Academic Performance",
                        style: GoogleFonts.inter(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: _textColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Review your grades, track your progress, and celebrate your achievements.",
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          color: _hintColor,
                        ),
                      ),
                      const SizedBox(height: 30),

                      // Your requested "Check Results" button
                      Center(
                        child: SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => _launchURL('https://cselnr223.ccbp.tech/'),
                            icon: Icon(Icons.open_in_new_rounded, color: _primaryColor, size: 24),
                            label: Text(
                              'Check Results Online',
                              style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 18, color: _primaryColor),
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              side: BorderSide(color: _primaryColor, width: 2),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
            SlideTransition(
              position: _listHeaderOffset,
              child: FadeTransition(
                opacity: _listHeaderOpacity,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Text(
                    "My Recorded Grades",
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: _textColor,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 15),
            StreamBuilder<QuerySnapshot>(
              // Filter by current student's ID
              stream: _firestore
                 .collection('results')
                 .where('studentId', isEqualTo: _currentStudentId) // Important filter!
                 .orderBy('submissionDate', descending: true)
                 .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Text(
                        'Error loading results: ${snapshot.error}',
                        style: GoogleFonts.inter(color: _errorColor),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: _primaryColor));
                }

                final results = snapshot.data!.docs;

                if (results.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(30.0),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.assignment_turned_in_outlined, size: 80, color: _hintColor.withOpacity(0.5)),
                          const SizedBox(height: 20),
                          Text(
                            "No results available for you yet!",
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              color: _hintColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16.0),
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final resultData = results[index].data() as Map<String, dynamic>;
                    final resultId = results[index].id;
                    return StudentResultListTile( // Using StudentResultListTile
                      resultData: resultData,
                      resultId: resultId,
                      // Students won't edit/delete here, so no callbacks for that
                      index: index,
                      primaryColor: _primaryColor,
                      accentColor: _accentColor,
                      cardColor: _cardColor,
                      textColor: _textColor,
                      hintColor: _hintColor,
                      errorColor: _errorColor,
                      borderColor: _borderColor,
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// Dedicated Widget for a single Student Result List Tile (styled for Minimalist Zen)
// This replaces the Admin's ResultListTile
class StudentResultListTile extends StatefulWidget {
  final Map<String, dynamic> resultData;
  final String resultId;
  final int index;
  // Theme colors passed down
  final Color primaryColor;
  final Color accentColor;
  final Color cardColor;
  final Color textColor;
  final Color hintColor;
  final Color errorColor;
  final Color borderColor;

  const StudentResultListTile({
    super.key,
    required this.resultData,
    required this.resultId,
    required this.index,
    required this.primaryColor,
    required this.accentColor,
    required this.cardColor,
    required this.textColor,
    required this.hintColor,
    required this.errorColor,
    required this.borderColor,
  });

  @override
  State<StudentResultListTile> createState() => _StudentResultListTileState();
}

class _StudentResultListTileState extends State<StudentResultListTile> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _opacityAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300 + widget.index * 50), // Staggered animation
    );
    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );
    _slideAnimation = Tween<Offset>(begin: const Offset(0.0, 0.1), end: Offset.zero).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String courseCode = widget.resultData['courseCode']?? 'N/A';
    final int marks = widget.resultData['marks']?? 0;
    final String grade = widget.resultData['grade']?? 'N/A';
    final DateTime submissionDate = (widget.resultData['submissionDate'] as Timestamp?)?.toDate()?? DateTime.now();
    final String formattedDate = DateFormat('MMM d, yyyy').format(submissionDate);

    // Determine color based on grade for a subtle visual cue
    Color gradeColor;
    if (grade.startsWith('A')) {
      gradeColor = widget.primaryColor;
    } else if (grade.startsWith('B')) {
      gradeColor = Colors.lightGreen.shade600;
    } else if (grade.startsWith('C')) {
      gradeColor = Colors.amber.shade600;
    } else {
      gradeColor = widget.errorColor;
    }

    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _opacityAnimation,
        child: Card(
          margin: const EdgeInsets.only(bottom: 12.0),
          elevation: 2, // Subtle elevation
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: widget.borderColor, width: 1), // Minimalist border
          ),
          clipBehavior: Clip.antiAlias,
          color: widget.cardColor,
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            leading: CircleAvatar(
              backgroundColor: gradeColor.withOpacity(0.1), // Light version of grade color
              child: Text(
                grade,
                style: GoogleFonts.inter(color: gradeColor, fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            title: Text(
              courseCode, // Only course code as title for students
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w700,
                fontSize: 17,
                color: widget.textColor,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Marks: $marks | Grade: $grade',
                  style: GoogleFonts.inter(fontSize: 13, color: widget.hintColor),
                ),
                Text(
                  'Submitted: $formattedDate',
                  style: GoogleFonts.inter(fontSize: 13, color: widget.hintColor),
                ),
              ],
            ),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Divider(color: widget.borderColor, height: 20, thickness: 1),
                    Text(
                      'Here you might see detailed feedback or remarks specific to your performance in this course. Example: "Excellent work on the final project. Consider reviewing concepts on [topic X] for better understanding."',
                      style: GoogleFonts.inter(fontSize: 14, color: widget.textColor, height: 1.5),
                    ),
                    const SizedBox(height: 15),
                    // Optional student actions, e.g., "Request Re-evaluation", "View Course Syllabus"
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () {
                            // Implement view course syllabus or other student action
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Viewing syllabus for $courseCode', style: GoogleFonts.inter()),
                                backgroundColor: widget.accentColor,
                              ),
                            );
                          },
                          icon: Icon(Icons.menu_book_outlined, size: 20, color: widget.accentColor),
                          label: Text('View Syllabus', style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: widget.accentColor)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: widget.cardColor,
                            elevation: 1,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: widget.accentColor.withOpacity(0.5))),
                            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}