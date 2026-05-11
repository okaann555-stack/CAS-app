// lib/student/course_detail_page.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// You might want to import other student-specific pages
// import 'student_assignments_page.dart';
// import 'student_grades_page.dart';

class CourseDetailPage extends StatelessWidget {
  final Map<String, dynamic> courseData;
  final String courseId;

  const CourseDetailPage({
    super.key,
    required this.courseData,
    required this.courseId,
  });

  @override
  Widget build(BuildContext context) {
    // Extract course details, providing defaults if null
    final String code = courseData['code']?? 'N/A';
    final String title = courseData['title']?? 'Course Title';
    final String description = courseData['description']?? 'No description available.';
    final String instructor = courseData['instructor']?? 'N/A';
    final int credits = courseData['credits']?? 0;
    final String semester = courseData['semester']?? 'N/A';
    // You might also have 'prerequisites', 'learningOutcomes', etc.

    // A consistent accent color for this page
    final Color primaryAccentColor = Colors.teal.shade600;
    final Color secondaryAccentColor = Colors.teal.shade300;

    return Scaffold(
      backgroundColor: Colors.white, // Clean white background for detail page
      appBar: AppBar(
        title: Text(
          title, // Display course title in app bar
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            color: Colors.white,
            fontSize: 20,
          ),
          overflow: TextOverflow.ellipsis, // Handle long titles
        ),
        centerTitle: false,
        backgroundColor: primaryAccentColor,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [primaryAccentColor, secondaryAccentColor],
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Course Title (repeated for emphasis below app bar)
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            // Course Code
            Text(
              'Course Code: $code',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 20),

            // Overview Card
            _buildInfoCard(
              icon: Icons.person_outline_rounded,
              label: 'Instructor',
              value: instructor,
              color: primaryAccentColor,
            ),
            const SizedBox(height: 12),
            _buildInfoCard(
              icon: Icons.bookmark_outline_rounded,
              label: 'Credits',
              value: credits.toString(),
              color: Colors.blue.shade600,
            ),
            const SizedBox(height: 12),
            _buildInfoCard(
              icon: Icons.calendar_today_rounded,
              label: 'Semester',
              value: semester,
              color: Colors.purple.shade600,
            ),
            const SizedBox(height: 30),

            // Description Section
            Text(
              'Course Description',
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Text(
                description,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  height: 1.6,
                  color: Colors.grey.shade800,
                ),
              ),
            ),
            const SizedBox(height: 30),

            // Student Actions Section
            Text(
              'Quick Actions',
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildActionButton(
                  context,
                  icon: Icons.assignment_outlined,
                  text: 'Assignments',
                  color: Colors.orange.shade600,
                  onTap: () {
                    // Navigator.push(context, MaterialPageRoute(builder: (_) => StudentAssignmentsPage(courseId: courseId)));
                    _showComingSoonSnackBar(context, 'Assignments');
                  },
                ),
                _buildActionButton(
                  context,
                  icon: Icons.grade_outlined,
                  text: 'My Grades',
                  color: Colors.red.shade600,
                  onTap: () {
                    // Navigator.push(context, MaterialPageRoute(builder: (_) => StudentGradesPage(courseId: courseId)));
                    _showComingSoonSnackBar(context, 'Grades');
                  },
                ),
                _buildActionButton(
                  context,
                  icon: Icons.mail_outline_rounded,
                  text: 'Contact Instructor',
                  color: Colors.blue.shade600,
                  onTap: () {
                    // Implement email or messaging functionality
                    _showComingSoonSnackBar(context, 'Contact Instructor');
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            // You can add more sections here like:
            // - Course Material (links to PDFs, videos)
            // - Discussion Forum
            // - Learning Outcomes
          ],
        ),
      ),
    );
  }

  // Helper widget for displaying key course info in cards
  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 17,
                  color: Colors.black87,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Helper widget for action buttons
  Widget _buildActionButton(BuildContext context, {
    required IconData icon,
    required String text,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: color.withOpacity(0.3), width: 1),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 30),
              const SizedBox(height: 8),
              Text(
                text,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showComingSoonSnackBar(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature feature coming soon!', style: GoogleFonts.poppins()),
        backgroundColor: Colors.blueAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(10),
      ),
    );
  }
}