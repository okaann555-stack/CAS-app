// lib/student/student_courses_page.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';

// Assuming you have a detailed view page for a single course, e.g.
import 'course_detail_page.dart'; // Create this file as a placeholder if it doesn't exist

class StudentCoursesPage extends StatefulWidget {
  const StudentCoursesPage({super.key});

  @override
  State<StudentCoursesPage> createState() => _StudentCoursesPageState();
}

class _StudentCoursesPageState extends State<StudentCoursesPage> with TickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Animation controllers for the header sections
  late AnimationController _headerAnimController;
  late Animation<double> _headerOpacity;
  late Animation<Offset> _headerOffset;

  late AnimationController _listHeaderAnimController;
  late Animation<double> _listHeaderOpacity;
  late Animation<Offset> _listHeaderOffset;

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

  // Helper for consistent input decoration styling
  InputDecoration _inputDecoration(String label, {IconData? icon, String? hintText}) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      prefixIcon: icon!= null? Icon(icon, color: Colors.teal.shade400) : null, // Student-themed color
      labelStyle: GoogleFonts.poppins(color: Colors.grey.shade700, fontSize: 15),
      hintStyle: GoogleFonts.poppins(color: Colors.grey.shade400),
      floatingLabelStyle: GoogleFonts.poppins(color: Colors.teal, fontWeight: FontWeight.w600), // Student-themed color
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.teal, width: 2), // Student-themed color
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.redAccent, width: 2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
    );
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(10),
      ),
    );
  }

  // Placeholder for student-specific course action (e.g., view details)
  void _viewCourseDetails(Map<String, dynamic> courseData, String courseId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CourseDetailPage(courseData: courseData, courseId: courseId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal.shade50, // Student-themed background color
      appBar: AppBar(
        title: Text(
          "My Courses",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w800,
            color: Colors.white,
            fontSize: 22,
          ),
        ),
        centerTitle: false,
        backgroundColor: Colors.teal, // Student-themed app bar color
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.teal, Colors.cyan.shade700], // Student-themed gradient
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
                        "Your Learning Hub",
                        style: GoogleFonts.poppins(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Colors.teal.shade800, // Student-themed color
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Explore your enrolled courses, track progress, and discover new learning opportunities.",
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 30),

                      // Student-specific search/filter for courses
                      TextFormField(
                        // controller: _searchController, // You can add a controller for search
                        decoration: _inputDecoration('Search Courses', icon: Icons.search_rounded, hintText: 'e.g., Data Structures'),
                        style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87),
                        onChanged: (value) {
                          // Implement search logic here to filter the stream
                        },
                      ),
                      const SizedBox(height: 20),
                      // Optional: Filter buttons (e.g., "Enrolled", "Completed", "Recommended")
                      // Row(... ),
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
                    "Available Courses", // Or "My Enrolled Courses" if you filter
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.teal.shade800, // Student-themed color
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 15),
            StreamBuilder<QuerySnapshot>(
              stream: _firestore.collection('courses').orderBy('code').snapshots(), // Fetches all courses
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Text(
                        'Error loading courses: ${snapshot.error}',
                        style: GoogleFonts.poppins(color: Colors.redAccent),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Colors.teal)); // Student-themed loader
                }

                final courses = snapshot.data!.docs;

                if (courses.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(30.0),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.school_outlined, size: 80, color: Colors.cyan.shade200), // Student-themed icon
                          const SizedBox(height: 20),
                          Text(
                            "No courses available yet!",
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              color: Colors.grey[600],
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
                  itemCount: courses.length,
                  itemBuilder: (context, index) {
                    final courseData = courses[index].data() as Map<String, dynamic>;
                    final courseId = courses[index].id;
                    return StudentCourseListTile(
                      courseData: courseData,
                      courseId: courseId,
                      onViewDetails: _viewCourseDetails, // Student-specific action
                      index: index,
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

// Dedicated Widget for a single Student Course List Tile
class StudentCourseListTile extends StatefulWidget {
  final Map<String, dynamic> courseData;
  final String courseId;
  final Function(Map<String, dynamic>, String) onViewDetails; // Student action
  final int index;

  const StudentCourseListTile({
    super.key,
    required this.courseData,
    required this.courseId,
    required this.onViewDetails,
    required this.index,
  });

  @override
  State<StudentCourseListTile> createState() => _StudentCourseListTileState();
}

class _StudentCourseListTileState extends State<StudentCourseListTile> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _opacityAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300 + widget.index * 50),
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
    // Determine enrollment status (example logic, replace with actual)
    bool isEnrolled = widget.courseData['enrollmentStatus'] == 'enrolled'; // Placeholder
    Color tileColor = isEnrolled? Colors.teal.shade50 : Colors.white; // Visual cue for enrolled courses
    Color accentColor = isEnrolled? Colors.teal.shade600 : Colors.blueGrey.shade400;

    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _opacityAnimation,
        child: Card(
          margin: const EdgeInsets.only(bottom: 12.0),
          elevation: 5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          clipBehavior: Clip.antiAlias,
          color: tileColor, // Apply dynamic background color
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            leading: CircleAvatar(
              backgroundColor: accentColor, // Themed color
              child: Text(
                widget.courseData['code']?.substring(0, 2)?? '??',
                style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            title: Text(
              widget.courseData['title']?? 'No Title',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                fontSize: 17,
                color: Colors.teal.shade800, // Themed color
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Instructor: ${widget.courseData['instructor']?? 'N/A'} | Credits: ${widget.courseData['credits']?? 'N/A'}',
                  style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[700]),
                ),
                Text(
                  'Semester: ${widget.courseData['semester']?? 'N/A'}',
                  style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[700]),
                ),
                if (isEnrolled) // Show enrolled status
                  Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(
                      'ENROLLED',
                      style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.green.shade600),
                    ),
                  ),
              ],
            ),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Divider(color: Colors.grey[200], height: 20, thickness: 1),
                    Text(
                      widget.courseData['description']?? 'No description provided.',
                      style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[800], height: 1.5),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => widget.onViewDetails(widget.courseData, widget.courseId),
                          icon: const Icon(Icons.info_outline_rounded, size: 20),
                          label: Text('View Details', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal.shade400, // Student-themed action color
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            elevation: 3,
                          ),
                        ),
                        const SizedBox(width: 10),
                        // Example action for students: Enroll/Unenroll
                        ElevatedButton.icon(
                          onPressed: () {
                            // Implement enroll/unenroll logic
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(isEnrolled? 'Unenrolling from ${widget.courseData['code']}' : 'Enrolling in ${widget.courseData['code']}', style: GoogleFonts.poppins()),
                                backgroundColor: isEnrolled? Colors.orange : Colors.green,
                              ),
                            );
                          },
                          icon: Icon(isEnrolled? Icons.how_to_reg_rounded : Icons.person_add_alt_1_rounded, size: 20),
                          label: Text(isEnrolled? 'Unenroll' : 'Enroll', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isEnrolled? Colors.orange.shade400 : Colors.green.shade400,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            elevation: 3,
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

// Placeholder for course_detail_page.dart
// Create this file: lib/student/course_detail_page.dart
/*
import 'package:flutter/material.dart';

class CourseDetailPage extends StatelessWidget {
  final Map<String, dynamic> courseData;
  final String courseId;

  const CourseDetailPage({Key? key, required this.courseData, required this.courseId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(courseData['title']?? 'Course Details'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Course Code: ${courseData['code']}', style: TextStyle(fontSize: 20)),
              SizedBox(height: 10),
              Text('Instructor: ${courseData['instructor']}', style: TextStyle(fontSize: 18)),
              SizedBox(height: 10),
              Text('Description: ${courseData['description']}', textAlign: TextAlign.center),
              // Add more course details here
            ],
          ),
        ),
      ),
    );
  }
}
*/