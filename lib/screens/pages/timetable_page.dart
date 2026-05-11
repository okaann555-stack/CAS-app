// lib/student/student_timetable_page.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart'; // For modern typography
import 'package:intl/intl.dart'; // For time formatting

// Placeholder for course_detail_page.dart if students can navigate to it from here
// import 'course_detail_page.dart';

class StudentTimetablePage extends StatefulWidget {
  const StudentTimetablePage({super.key});

  @override
  State<StudentTimetablePage> createState() => _StudentTimetablePageState();
}

class _StudentTimetablePageState extends State<StudentTimetablePage> with TickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Animation controllers for the header sections
  late AnimationController _headerAnimController;
  late Animation<double> _headerOpacity;
  late Animation<Offset> _headerOffset;

  late AnimationController _listHeaderAnimController;
  late Animation<double> _listHeaderOpacity;
  late Animation<Offset> _listHeaderOffset;

  // Tech Gradient theme colors (consistent with admin timetable)
  final Color _primaryColor = const Color(0xFF42A5F5); // Blue
  final Color _secondaryColor = const Color(0xFF26C6DA); // Cyan/Teal
  final Color _accentColor = const Color(0xFF673AB7); // Deep Purple
  final Color _backgroundColor = const Color(0xFFE3F2FD); // Light Blue Background

  String _selectedFilterDay = 'All'; // Filter for current day view
  final List<String> _daysOfWeekFilters = [
    'All',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday'
  ];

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
        content: Text(message, style: GoogleFonts.poppins(color: Colors.white)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(10),
      ),
    );
  }

  // Helper for consistent input decoration styling
  InputDecoration _inputDecoration(String label, {IconData? icon, String? hintText}) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      prefixIcon: icon!= null? Icon(icon, color: _primaryColor) : null,
      labelStyle: GoogleFonts.poppins(color: Colors.grey.shade700, fontSize: 15),
      hintStyle: GoogleFonts.poppins(color: Colors.grey.shade400),
      floatingLabelStyle: GoogleFonts.poppins(color: _accentColor, fontWeight: FontWeight.w600),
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
        borderSide: BorderSide(color: _primaryColor, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: Text(
          "My Timetable",
          style: GoogleFonts.poppins(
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
              colors: [_primaryColor, _secondaryColor],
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
                        "Your Daily Schedule",
                        style: GoogleFonts.poppins(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: _accentColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Keep track of your classes, labs, and appointments. Stay organized!",
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 30),

                      // Filter by day of week
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.grey.shade200, width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              blurRadius: 5,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButtonFormField<String>(
                            initialValue: _selectedFilterDay,
                            icon: Icon(Icons.filter_list_rounded, color: _primaryColor),
                            decoration: InputDecoration(
                              labelText: 'Filter by Day',
                              labelStyle: GoogleFonts.poppins(color: Colors.grey.shade700, fontSize: 15),
                              floatingLabelStyle: GoogleFonts.poppins(color: _accentColor, fontWeight: FontWeight.w600),
                              border: InputBorder.none,
                              prefixIcon: Icon(Icons.calendar_today_rounded, color: _primaryColor),
                              contentPadding: EdgeInsets.zero,
                            ),
                            items: _daysOfWeekFilters.map((String day) {
                              return DropdownMenuItem<String>(
                                value: day,
                                child: Text(day, style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87)),
                              );
                            }).toList(),
                            onChanged: (String? newValue) {
                              setState(() {
                                _selectedFilterDay = newValue!;
                              });
                            },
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
                    "Your Classes & Events",
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: _accentColor,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 15),
            StreamBuilder<QuerySnapshot>(
              stream: _firestore
                 .collection('timetables')
                 .orderBy('dayOfWeek') // Order by day first
                 .orderBy('startTime') // Then by start time
                 .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Text(
                        'Error loading timetable: ${snapshot.error}',
                        style: GoogleFonts.poppins(color: Colors.redAccent),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: _primaryColor));
                }

                List<QueryDocumentSnapshot> entries = snapshot.data!.docs;

                // Apply day filter
                if (_selectedFilterDay!= 'All') {
                  entries = entries.where((entry) {
                    final data = entry.data() as Map<String, dynamic>;
                    return data['dayOfWeek'] == _selectedFilterDay;
                  }).toList();
                }

                if (entries.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(30.0),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.event_note_outlined, size: 80, color: _primaryColor.withOpacity(0.3)),
                          const SizedBox(height: 20),
                          Text(
                            "No timetable entries for this day or batch!",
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
                  itemCount: entries.length,
                  itemBuilder: (context, index) {
                    final entryData = entries[index].data() as Map<String, dynamic>;
                    final entryId = entries[index].id;
                    return StudentTimetableListTile( // Using StudentTimetableListTile
                      entryData: entryData,
                      entryId: entryId,
                      onAction: (action, id, data) {
                        if (action == 'View Course') {
                          // Navigate to CourseDetailPage
                          // Navigator.push(context, MaterialPageRoute(builder: (_) => CourseDetailPage(courseData: data, courseId: id)));
                          _showSnackBar('Viewing Course: ${data['courseTitle']}', Colors.blue);
                        } else if (action == 'Add to Calendar') {
                          _showSnackBar('Adding to calendar: ${data['courseTitle']}', Colors.green);
                        }
                      },
                      index: index,
                      primaryColor: _primaryColor,
                      accentColor: _accentColor,
                      secondaryColor: _secondaryColor,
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

// Dedicated Widget for a single Student Timetable List Tile (styled for Tech Gradient)
class StudentTimetableListTile extends StatefulWidget {
  final Map<String, dynamic> entryData;
  final String entryId;
  final Function(String, String, Map<String, dynamic>) onAction; // Student-specific action
  final int index;
  // Theme colors passed down
  final Color primaryColor;
  final Color accentColor;
  final Color secondaryColor;

  const StudentTimetableListTile({
    super.key,
    required this.entryData,
    required this.entryId,
    required this.onAction,
    required this.index,
    required this.primaryColor,
    required this.accentColor,
    required this.secondaryColor,
  });

  @override
  State<StudentTimetableListTile> createState() => _StudentTimetableListTileState();
}

class _StudentTimetableListTileState extends State<StudentTimetableListTile> with SingleTickerProviderStateMixin {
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
    final String dayOfWeek = widget.entryData['dayOfWeek']?? 'N/A';
    final String startTime = widget.entryData['startTime']?? 'N/A';
    final String endTime = widget.entryData['endTime']?? 'N/A';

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
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            leading: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: widget.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: widget.primaryColor.withOpacity(0.3), width: 1),
              ),
              child: Center(
                child: Text(
                  dayOfWeek.substring(0, 3).toUpperCase(),
                  style: GoogleFonts.poppins(
                    color: widget.primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            title: Text(
              widget.entryData['courseTitle']?? 'Untitled Course',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                fontSize: 17,
                color: widget.accentColor,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${DateFormat('h:mm a').format(DateFormat('HH:mm').parse(startTime))} - ${DateFormat('h:mm a').format(DateFormat('HH:mm').parse(endTime))}',
                  style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[700]),
                ),
                Text(
                  'Instructor: ${widget.entryData['instructor']?? 'N/A'} | Room: ${widget.entryData['room']?? 'N/A'}',
                  style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[700]),
                ),
                if (widget.entryData['batch']!= null && widget.entryData['batch']!= 'All')
                  Text('Batch: ${widget.entryData['batch']}', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.w500)),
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
                      'This course covers foundational principles of [subject]. Prepare for interactive lectures and hands-on lab sessions.', // Example student-focused description
                      style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[800], height: 1.5),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => widget.onAction('View Course', widget.entryId, widget.entryData),
                          icon: const Icon(Icons.info_outline_rounded, size: 20),
                          label: Text('View Course', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: widget.secondaryColor, // Themed action button
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            elevation: 3,
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton.icon(
                          onPressed: () => widget.onAction('Add to Calendar', widget.entryId, widget.entryData),
                          icon: const Icon(Icons.add_alert_rounded, size: 20),
                          label: Text('Add to Calendar', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade400, // Action green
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