// lib/admin/mark_attendance_page.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart'; // For date formatting

// You'll need these packages in your pubspec.yaml:
// cloud_firestore: ^latest_version (should already be there)
// table_calendar: ^latest_version
// google_fonts: ^latest_version

class MarkAttendancePage extends StatefulWidget {
  const MarkAttendancePage({super.key});

  @override
  State<MarkAttendancePage> createState() => _MarkAttendancePageState();
}

class _MarkAttendancePageState extends State<MarkAttendancePage> with TickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- Theme Colors for Rustic Charm ---
  final Color _primaryColor = const Color(0xFF8B4513); // Saddle Brown
  final Color _secondaryColor = const Color(0xFFD2B48C); // Tan
  final Color _accentColor = const Color(0xFF6B8E23); // Olive Drab
  final Color _backgroundColor = const Color(0xFFFDF5E6); // Old Lace
  final Color _cardColor = Colors.white; // Clean white for cards
  final Color _textColor = Colors.grey.shade800;
  final Color _hintColor = Colors.grey.shade600;
  final Color _borderColor = const Color(0xFFBDB76B); // Dark Khaki for borders
  final Color _errorColor = const Color(0xFFDC143C); // Crimson

  // --- Course Selection ---
  String? _selectedCourseId;
  String? _selectedCourseTitle;
  List<Map<String, dynamic>> _courses = [];

  // --- Date Selection for marking ---
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  // --- Student List & Attendance Status for the selected class/date ---
  List<Map<String, dynamic>> _studentsInCourse = [];
  Map<String, String> _attendanceStatus = {}; // studentId -> 'present'/'absent'

  // --- Manual Attendance Input ---
  final TextEditingController _manualStudentNameController = TextEditingController();
  final TextEditingController _manualStudentRollIdController = TextEditingController();

  bool _isLoading = false;

  // Animation controllers for the form and list headers
  late AnimationController _formAnimController;
  late Animation<double> _formOpacity;
  late Animation<Offset> _formOffset;

  late AnimationController _listHeaderAnimController;
  late Animation<double> _listHeaderOpacity;
  late Animation<Offset> _listHeaderOffset;

  @override
  void initState() {
    super.initState();
    _fetchCourses();

    _formAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _formOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _formAnimController, curve: Curves.easeOut),
    );
    _formOffset = Tween<Offset>(begin: const Offset(0.0, 0.1), end: Offset.zero).animate(
      CurvedAnimation(parent: _formAnimController, curve: Curves.easeOut),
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

    _formAnimController.forward();
    _listHeaderAnimController.forward();
  }

  @override
  void dispose() {
    _manualStudentNameController.dispose();
    _manualStudentRollIdController.dispose();
    _formAnimController.dispose();
    _listHeaderAnimController.dispose();
    super.dispose();
  }

  // Helper for consistent SnackBar messages
  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.openSans(color: _cardColor)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(10),
      ),
    );
  }

  // Helper for consistent input decoration styling (Rustic Charm theme)
  InputDecoration _inputDecoration(String label, {IconData? icon, String? hintText}) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      prefixIcon: icon!= null? Icon(icon, color: _accentColor) : null,
      labelStyle: GoogleFonts.openSans(color: _hintColor, fontSize: 15),
      hintStyle: GoogleFonts.openSans(color: Colors.grey.shade400),
      floatingLabelStyle: GoogleFonts.openSans(color: _primaryColor, fontWeight: FontWeight.w600),
      filled: true,
      fillColor: _cardColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: _borderColor, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: _borderColor, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: _primaryColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: _errorColor, width: 2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: _errorColor, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
    );
  }

  // --- Fetch Courses for Dropdown ---
  Future<void> _fetchCourses() async {
    setState(() { _isLoading = true; });
    try {
      final snapshot = await _firestore.collection('courses').get();
      setState(() {
        _courses = snapshot.docs.map((doc) => {
          'id': doc.id,
          'title': doc['title'],
          'code': doc['code'],
          'instructor': doc['instructor']
        }).toList();

        if (_courses.isNotEmpty && _selectedCourseId == null) {
          _selectedCourseId = _courses[0]['id'];
          _selectedCourseTitle = _courses[0]['title'];
        }
        if (_selectedCourseId!= null) {
          _fetchStudentsAndAttendance();
        }
      });
    } catch (e) {
      _showSnackBar('Failed to load courses: $e', _errorColor);
    } finally {
      setState(() { _isLoading = false; });
    }
  }

  // --- Fetch Students and their Attendance for the selected Course and Date ---
  Future<void> _fetchStudentsAndAttendance() async {
    if (_selectedCourseId == null) return;

    setState(() {
      _isLoading = true;
      _studentsInCourse = []; // Clear previous student list
      _attendanceStatus = {}; // Clear previous attendance status
    });

    try {
      // NOTE: For a real app, optimize this. This currently fetches ALL students.
      // A better approach is to fetch students who are *enrolled* in the selected course.
      final studentsSnapshot = await _firestore.collection('students').get();
      _studentsInCourse = studentsSnapshot.docs.map((doc) => {
        'id': doc.id,
        'name': doc['name'], // Assuming 'name' field exists in student doc
      }).toList();

      final dateString = DateFormat('yyyy-MM-dd').format(_selectedDay); // YYYY-MM-DD
      final attendanceSnapshot = await _firestore
        .collection('attendance_records')
        .where('courseId', isEqualTo: _selectedCourseId)
        .where('date', isEqualTo: dateString)
        .get();

      Map<String, String> currentAttendance = {};
      for (var doc in attendanceSnapshot.docs) {
        currentAttendance[doc['studentId']] = doc['status'];
      }

      setState(() {
        _attendanceStatus = currentAttendance;
      });

    } catch (e) {
      _showSnackBar('Failed to load students or attendance: $e', _errorColor);
    } finally {
      setState(() { _isLoading = false; });
    }
  }

  // --- Mark a single student's attendance ---
  void _markStudentAttendance(String studentId, String studentName, String status) async {
    if (_selectedCourseId == null) {
      _showSnackBar('Please select a course and date first.', _errorColor);
      return;
    }

    setState(() { _isLoading = true; });

    try {
      final dateString = DateFormat('yyyy-MM-dd').format(_selectedDay);
      final docId = '${_selectedCourseId}_${dateString}_$studentId';

      await _firestore.collection('attendance_records').doc(docId).set({
        'courseId': _selectedCourseId,
        'date': dateString,
        'studentId': studentId,
        'studentName': studentName, // Store student name with attendance
        'status': status,
        'markedBy': 'admin_id_placeholder', // TODO: Replace with actual admin ID
        'markedAt': FieldValue.serverTimestamp(),
      });

      setState(() {
        _attendanceStatus[studentId] = status;
        // If manually added, add to _studentsInCourse for display until refresh
        if (!_studentsInCourse.any((s) => s['id'] == studentId)) {
          _studentsInCourse.add({'id': studentId, 'name': studentName});
        }
      });

      _showSnackBar('Attendance marked for $studentName ($studentId) as $status.', _accentColor);
      _manualStudentNameController.clear();
      _manualStudentRollIdController.clear();

    } catch (e) {
      _showSnackBar('Failed to mark attendance: $e', _errorColor);
    } finally {
      setState(() { _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: Text(
          'Mark Daily Attendance',
          style: GoogleFonts.lora( // Rustic font for app bar title
            fontWeight: FontWeight.w700,
            color: _cardColor,
            fontSize: 20,
          ),
        ),
        centerTitle: false,
        backgroundColor: _primaryColor,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient( // Subtle gradient for depth
              colors: [_primaryColor, _primaryColor.withOpacity(0.8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded, color: _cardColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SlideTransition(
              position: _formOffset,
              child: FadeTransition(
                opacity: _formOpacity,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Attendance Registry",
                        style: GoogleFonts.lora( // Rustic font for section titles
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: _primaryColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Select a course and date to manage student presence.",
                        style: GoogleFonts.openSans( // Clean sans-serif for body text
                          fontSize: 15,
                          color: _hintColor,
                        ),
                      ),
                      const SizedBox(height: 30),

                      // --- Course Selector ---
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                        decoration: BoxDecoration(
                          color: _cardColor,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: _borderColor, width: 1),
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
                            decoration: InputDecoration(
                              labelText: 'Select Course',
                              labelStyle: GoogleFonts.openSans(color: _hintColor, fontSize: 15),
                              floatingLabelStyle: GoogleFonts.openSans(color: _primaryColor, fontWeight: FontWeight.w600),
                              border: InputBorder.none,
                              prefixIcon: Icon(Icons.book_rounded, color: _primaryColor),
                              contentPadding: EdgeInsets.zero,
                            ),
                            initialValue: _selectedCourseId,
                            items: _courses.map((course) {
                              return DropdownMenuItem<String>(
                                value: course['id'],
                                child: Text('${course['code']} - ${course['title']}', style: GoogleFonts.openSans(color: _textColor)),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedCourseId = value;
                                _selectedCourseTitle = _courses.firstWhere((course) => course['id'] == value)['title'];
                              });
                              _fetchStudentsAndAttendance(); // Fetch students/attendance for new course
                            },
                            validator: (value) => value == null? 'Please select a course' : null,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // --- Calendar for Date Selection ---
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _cardColor,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: _borderColor, width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              blurRadius: 5,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: _buildCalendar(),
                      ),
                      const SizedBox(height: 30),

                      Text(
                        "Manual Entry",
                        style: GoogleFonts.lora(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: _primaryColor,
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextFormField(
                        controller: _manualStudentNameController,
                        decoration: _inputDecoration('Student Name', icon: Icons.person_outline_rounded, hintText: 'e.g., John Doe'),
                        style: GoogleFonts.openSans(fontSize: 16, color: _textColor),
                      ),
                      const SizedBox(height: 15),
                      TextFormField(
                        controller: _manualStudentRollIdController,
                        decoration: _inputDecoration('Student Roll ID', icon: Icons.badge_outlined, hintText: 'e.g., 2023CSE001'),
                        style: GoogleFonts.openSans(fontSize: 16, color: _textColor),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                if (_manualStudentNameController.text.isNotEmpty && _manualStudentRollIdController.text.isNotEmpty) {
                                  _markStudentAttendance(_manualStudentRollIdController.text.trim(), _manualStudentNameController.text.trim(), 'present');
                                } else {
                                  _showSnackBar('Please enter both name and roll ID for manual entry.', _errorColor);
                                }
                              },
                              icon: const Icon(Icons.check_circle_outline, size: 24),
                              label: Text('Mark Present', style: GoogleFonts.openSans(fontWeight: FontWeight.w600)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green.shade600,
                                foregroundColor: _cardColor,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                elevation: 4,
                              ),
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                if (_manualStudentNameController.text.isNotEmpty && _manualStudentRollIdController.text.isNotEmpty) {
                                  _markStudentAttendance(_manualStudentRollIdController.text.trim(), _manualStudentNameController.text.trim(), 'absent');
                                } else {
                                  _showSnackBar('Please enter both name and roll ID for manual entry.', _errorColor);
                                }
                              },
                              icon: const Icon(Icons.cancel_outlined, size: 24),
                              label: Text('Mark Absent', style: GoogleFonts.openSans(fontWeight: FontWeight.w600)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red.shade600,
                                foregroundColor: _cardColor,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                elevation: 4,
                              ),
                            ),
                          ),
                        ],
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
                    "Students in Selected Course",
                    style: GoogleFonts.lora(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: _primaryColor,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 15),
            _buildStudentAttendanceList(), // The list is now built in its own widget function
            const SizedBox(height: 20), // Extra space at bottom
          ],
        ),
      ),
    );
  }

  // --- Calendar Builder for visual feedback (Rustic Charm styled) ---
  Widget _buildCalendar() {
    return TableCalendar(
      firstDay: DateTime.utc(2023, 1, 1),
      lastDay: DateTime.utc(2030, 12, 31),
      focusedDay: _focusedDay,
      selectedDayPredicate: (day) {
        return isSameDay(_selectedDay, day);
      },
      onDaySelected: (selectedDay, focusedDay) {
        setState(() {
          _selectedDay = selectedDay;
          _focusedDay = focusedDay; // update `_focusedDay` as well
        });
        _fetchStudentsAndAttendance(); // Reload attendance for new date
      },
      calendarStyle: CalendarStyle(
        outsideDaysVisible: false, // Cleaner
        weekendTextStyle: GoogleFonts.openSans(color: Colors.grey.shade600),
        defaultTextStyle: GoogleFonts.openSans(color: _textColor),
        todayDecoration: BoxDecoration(
          color: _accentColor.withOpacity(0.6), // Muted green for today
          shape: BoxShape.circle,
        ),
        selectedDecoration: BoxDecoration(
          color: _primaryColor, // Saddle Brown for selected day
          shape: BoxShape.circle,
        ),
        markerDecoration: BoxDecoration(
          color: _secondaryColor, // Tan for markers
          shape: BoxShape.circle,
        ),
      ),
      headerStyle: HeaderStyle(
        formatButtonVisible: false,
        titleCentered: true,
        titleTextStyle: GoogleFonts.lora(fontWeight: FontWeight.bold, fontSize: 18, color: _primaryColor),
        // These two lines have been removed as they caused the error:
        // leftMakersAutoVisibility: false,
        // rightMakersAutoVisibility: false,
        leftChevronIcon: Icon(Icons.chevron_left, color: _primaryColor),
        rightChevronIcon: Icon(Icons.chevron_right, color: _primaryColor),
      ),
      daysOfWeekStyle: DaysOfWeekStyle(
        weekdayStyle: GoogleFonts.openSans(color: _primaryColor, fontWeight: FontWeight.w600),
        weekendStyle: GoogleFonts.openSans(color: _accentColor, fontWeight: FontWeight.w600),
      ),
    );
  }

  // --- UI to select students and mark attendance ---
  Widget _buildStudentAttendanceList() {
    if (_selectedCourseId == null) {
      return Padding(
        padding: const EdgeInsets.all(20.0),
        child: Center(child: Text('Please select a course above.', style: GoogleFonts.openSans(color: _hintColor))),
      );
    }
    if (_isLoading) {
      return Center(child: CircularProgressIndicator(color: _primaryColor));
    }
    if (_studentsInCourse.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(20.0),
        child: Center(
            child: Column(
          children: [
            Icon(Icons.people_alt_outlined, size: 60, color: _hintColor.withOpacity(0.5)),
            const SizedBox(height: 10),
            Text(
              'No students found for this course. Try manual entry!',
              textAlign: TextAlign.center,
              style: GoogleFonts.openSans(color: _hintColor),
            ),
          ],
        )),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: constraints.maxHeight > 0? constraints.maxHeight : 300), // Max height to prevent infinite height error
          child: ListView.builder(
            shrinkWrap: true, // Use shrinkWrap here since it's inside SingleChildScrollView
            physics: const NeverScrollableScrollPhysics(), // Disable internal scrolling
            itemCount: _studentsInCourse.length,
            itemBuilder: (context, index) {
              final student = _studentsInCourse[index];
              final status = _attendanceStatus[student['id']]?? 'unmarked'; // Default to unmarked

              return _AttendanceListTile(
                studentId: student['id']?? 'N/A',
                studentName: student['name']?? 'Unknown Student',
                status: status,
                onMarkAttendance: _markStudentAttendance,
                primaryColor: _primaryColor,
                secondaryColor: _secondaryColor,
                accentColor: _accentColor,
                errorColor: _errorColor,
                borderColor: _borderColor,
                cardColor: _cardColor,
                index: index, // For staggered animation
              );
            },
          ),
        );
      }
    );
  }
}

// Dedicated Widget for a single Attendance List Tile (Rustic Charm styled)
class _AttendanceListTile extends StatefulWidget {
  final String studentId;
  final String studentName;
  final String status; // 'present', 'absent', 'unmarked'
  final Function(String studentId, String studentName, String status) onMarkAttendance;
  final int index;

  // Theme colors
  final Color primaryColor;
  final Color secondaryColor;
  final Color accentColor;
  final Color errorColor;
  final Color borderColor;
  final Color cardColor;

  const _AttendanceListTile({
    required this.studentId,
    required this.studentName,
    required this.status,
    required this.onMarkAttendance,
    required this.index,
    required this.primaryColor,
    required this.secondaryColor,
    required this.accentColor,
    required this.errorColor,
    required this.borderColor,
    required this.cardColor,
  });

  @override
  State<_AttendanceListTile> createState() => _AttendanceListTileState();
}

class _AttendanceListTileState extends State<_AttendanceListTile> with SingleTickerProviderStateMixin {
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
    Color statusColor;
    String statusText;
    switch (widget.status) {
      case 'present':
        statusColor = Colors.green.shade600;
        statusText = 'Present';
        break;
      case 'absent':
        statusColor = widget.errorColor;
        statusText = 'Absent';
        break;
      default:
        statusColor = Colors.grey.shade500;
        statusText = 'Unmarked';
        break;
    }

    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _opacityAnimation,
        child: Card(
          margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: widget.borderColor.withOpacity(0.5), width: 1), // Subtle rustic border
          ),
          clipBehavior: Clip.antiAlias,
          color: widget.cardColor,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: statusColor.withOpacity(0.2), // Light version of status color
                  radius: 25,
                  child: Text(
                    widget.studentName[0].toUpperCase(),
                    style: GoogleFonts.lora(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.studentName,
                        style: GoogleFonts.lora(
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                          color: widget.primaryColor,
                        ),
                      ),
                      Text(
                        'ID: ${widget.studentId}',
                        style: GoogleFonts.openSans(fontSize: 13, color: Colors.grey.shade700),
                      ),
                      Text(
                        'Status: $statusText',
                        style: GoogleFonts.openSans(fontSize: 13, color: statusColor, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Present Button
                    ElevatedButton(
                      onPressed: widget.status == 'present'? null : () => widget.onMarkAttendance(widget.studentId, widget.studentName, 'present'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: widget.status == 'present'? Colors.green.shade600 : Colors.green.shade200,
                        foregroundColor: widget.status == 'present'? widget.cardColor : Colors.green.shade800,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        elevation: widget.status == 'present'? 2 : 1,
                      ),
                      child: Text('P', style: GoogleFonts.openSans(fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 8),
                    // Absent Button
                    ElevatedButton(
                      onPressed: widget.status == 'absent'? null : () => widget.onMarkAttendance(widget.studentId, widget.studentName, 'absent'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: widget.status == 'absent'? widget.errorColor : Colors.red.shade200,
                        foregroundColor: widget.status == 'absent'? widget.cardColor : widget.errorColor,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        elevation: widget.status == 'absent'? 2 : 1,
                      ),
                      child: Text('A', style: GoogleFonts.openSans(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}