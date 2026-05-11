// lib/student/student_attendance_page.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart'; // For date formatting

// You'll need these packages in your pubspec.yaml:
// cloud_firestore: ^latest_version
// table_calendar: ^latest_version
// google_fonts: ^latest_version

class StudentAttendancePage extends StatefulWidget {
  const StudentAttendancePage({super.key});

  @override
  State<StudentAttendancePage> createState() => _StudentAttendancePageState();
}

class _StudentAttendancePageState extends State<StudentAttendancePage> with TickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Placeholder for the current student's ID
  // In a real app, you'd get this from FirebaseAuth or your user management system.
  final String _currentStudentId = 'student_id_placeholder'; // TODO: Replace with actual student user ID

  // --- Theme Colors for Rustic Charm ---
  final Color _primaryColor = const Color(0xFF8B4513); // Saddle Brown
  final Color _secondaryColor = const Color(0xFFD2B48C); // Tan
  final Color _accentColor = const Color(0xFF6B8E23); // Olive Drab
  final Color _backgroundColor = const Color(0xFFFDF5E6); // Old Lace
  final Color _cardColor = Colors.white; // Clean white for cards
  final Color _textColor = Colors.grey.shade800;
  final Color _hintColor = Colors.grey.shade600;
  final Color _borderColor = const Color(0xFFBDB76B); // Dark Khaki for borders
  final Color _presentColor = Colors.green.shade600;
  final Color _absentColor = const Color(0xFFDC143C); // Crimson
  final Color _errorColor = const Color(0xFFDC143C); // Crimson (explicitly defined)

  // --- Course Selection ---
  String? _selectedCourseId;
  String? _selectedCourseTitle;
  List<Map<String, dynamic>> _courses = [];

  // --- Date Selection for viewing ---
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  // --- Attendance Status for the selected student, course, and date ---
  String _studentAttendanceStatus = 'unmarked'; // Default status
  String _attendanceMarkedBy = 'N/A';
  DateTime? _attendanceMarkedAt;

  // Store all attendance records for the calendar markers
  final Map<DateTime, List<String>> _events = {}; // Map<Date, List<Status>> for markers
  final Map<DateTime, Map<String, String>> _rawAttendanceData = {}; // Stores status per course per day

  // Animation controllers for the header sections
  late AnimationController _headerAnimController;
  late Animation<double> _headerOpacity;
  late Animation<Offset> _headerOffset;

  late AnimationController _statusAnimController;
  late Animation<double> _statusOpacity;
  late Animation<Offset> _statusOffset;

  // Loading state for fetching data (replaced _isLoading to avoid confusion with admin page)
  bool _isDataLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchCourses();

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

    _statusAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _statusOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _statusAnimController, curve: Curves.easeOut),
    );
    _statusOffset = Tween<Offset>(begin: const Offset(0.0, 0.1), end: Offset.zero).animate(
      CurvedAnimation(parent: _statusAnimController, curve: Curves.easeOut),
    );

    _headerAnimController.forward();
    _statusAnimController.forward();
  }

  @override
  void dispose() {
    _headerAnimController.dispose();
    _statusAnimController.dispose();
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
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
    );
  }

  // --- Fetch Courses for Dropdown ---
  Future<void> _fetchCourses() async {
    setState(() { _isDataLoading = true; }); // Use new loading variable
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
          _fetchStudentAttendanceForCalendar(); // Fetch all attendance for calendar markers
          _fetchAttendanceStatusForSelectedDate(); // Fetch specific status for selected date
        }
      });
    } catch (e) {
      _showSnackBar('Failed to load courses: $e', _errorColor);
    } finally {
      setState(() { _isDataLoading = false; }); // Use new loading variable
    }
  }

  // --- Fetch ALL attendance for the selected student & course (for calendar markers) ---
  Future<void> _fetchStudentAttendanceForCalendar() async {
    if (_selectedCourseId == null || _currentStudentId == 'student_id_placeholder') return;

    setState(() { _isDataLoading = true; }); // Use new loading variable

    try {
      final attendanceSnapshot = await _firestore
       .collection('attendance_records')
       .where('studentId', isEqualTo: _currentStudentId)
       .where('courseId', isEqualTo: _selectedCourseId)
       .get();

      _events.clear();
      _rawAttendanceData.clear();

      for (var doc in attendanceSnapshot.docs) {
        final DateTime date = DateTime.parse(doc['date']);
        final status = doc['status'];
        final normalizedDate = DateTime.utc(date.year, date.month, date.day); // Normalize to UTC

        if (!_events.containsKey(normalizedDate)) {
          _events[normalizedDate] = [];
        }
        _events[normalizedDate]!.add(status); // Add status to list for marker logic

        // Store raw data for easier lookup later
        _rawAttendanceData[normalizedDate] = {
          'status': status,
          'markedBy': doc['markedBy']?? 'N/A',
          'markedAt': (doc['markedAt'] as Timestamp?)?.toDate().toString()?? 'N/A',
        };
      }
      setState(() {}); // Rebuild to show markers
      _fetchAttendanceStatusForSelectedDate(); // Also update for selected day
    } catch (e) {
      _showSnackBar('Failed to load calendar attendance: $e', _errorColor);
    } finally {
      setState(() { _isDataLoading = false; }); // Use new loading variable
    }
  }

  // --- Fetch attendance status for the selected day ---
  Future<void> _fetchAttendanceStatusForSelectedDate() async {
    if (_selectedCourseId == null || _currentStudentId == 'student_id_placeholder') {
      setState(() {
        _studentAttendanceStatus = 'unmarked';
        _attendanceMarkedBy = 'N/A';
        _attendanceMarkedAt = null;
      });
      return;
    }

    final normalizedSelectedDay = DateTime.utc(_selectedDay.year, _selectedDay.month, _selectedDay.day); // Normalize to UTC
    final attendanceRecord = _rawAttendanceData[normalizedSelectedDay];

    setState(() {
      if (attendanceRecord!= null) {
        _studentAttendanceStatus = attendanceRecord['status']!;
        _attendanceMarkedBy = attendanceRecord['markedBy']?? 'N/A';
        _attendanceMarkedAt = DateTime.tryParse(attendanceRecord['markedAt']?? '');
      } else {
        _studentAttendanceStatus = 'unmarked';
        _attendanceMarkedBy = 'N/A';
        _attendanceMarkedAt = null;
      }
    });
  }

  List<String> _getEventsForDay(DateTime day) {
    // Ensuring the day is normalized to UTC for correct map lookup
    return _events[DateTime.utc(day.year, day.month, day.day)]?? [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: Text(
          'My Attendance',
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
              position: _headerOffset,
              child: FadeTransition(
                opacity: _headerOpacity,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Your Attendance Overview",
                        style: GoogleFonts.lora( // Rustic font for section titles
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: _primaryColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Track your presence in classes and stay informed.",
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
                              _fetchStudentAttendanceForCalendar(); // Refetch calendar data for new course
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
                        child: _isDataLoading // Show loader for calendar data
                          ? Center(child: CircularProgressIndicator(color: _primaryColor))
                            : _buildCalendar(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
            SlideTransition(
              position: _statusOffset,
              child: FadeTransition(
                opacity: _statusOpacity,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Text(
                    "Your Status for ${DateFormat('MMM d, yyyy').format(_selectedDay)}",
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
            _buildAttendanceStatusDisplay(), // Displays attendance for selected day
            const SizedBox(height: 20),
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
        _fetchAttendanceStatusForSelectedDate(); // Update status for new selected date
      },
      eventLoader: _getEventsForDay, // Use this to load events for markers

      // THIS IS THE CORRECTED LOCATION FOR markerBuilder IN NEWER VERSIONS
      calendarBuilders: CalendarBuilders(
        markerBuilder: (context, day, events) {
          if (events.isNotEmpty) {
            bool isPresent = events.any((event) => event == 'present');
            bool isAbsent = events.any((event) => event == 'absent');
            return Positioned(
              right: 1,
              bottom: 1,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isPresent? _presentColor : isAbsent? _absentColor : Colors.grey,
                ),
                width: 8.0,
                height: 8.0,
              ),
            );
          }
          return null;
        },
      ),

      calendarStyle: CalendarStyle(
        outsideDaysVisible: false,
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
        // markerDecoration is for a SINGLE, default marker, not dynamic ones.
        // It's still valid if you want a default look when markerBuilder doesn't return anything.
        // For our dynamic markers, markerBuilder in calendarBuilders takes precedence.
        markerDecoration: BoxDecoration( // Removed this line previously by mistake, it's valid for general styling
          color: _secondaryColor, // Tan for markers
          shape: BoxShape.circle,
        ),
      ),
      headerStyle: HeaderStyle(
        formatButtonVisible: false,
        titleCentered: true,
        titleTextStyle: GoogleFonts.lora(fontWeight: FontWeight.bold, fontSize: 18, color: _primaryColor),
        leftChevronIcon: Icon(Icons.chevron_left, color: _primaryColor),
        rightChevronIcon: Icon(Icons.chevron_right, color: _primaryColor),
      ),
      daysOfWeekStyle: DaysOfWeekStyle(
        weekdayStyle: GoogleFonts.openSans(color: _primaryColor, fontWeight: FontWeight.w600),
        weekendStyle: GoogleFonts.openSans(color: _accentColor, fontWeight: FontWeight.w600),
      ),
    );
  }

  // --- Widget to display attendance status for the selected day ---
  Widget _buildAttendanceStatusDisplay() {
    Color statusDisplayColor;
    String statusDisplayText;
    IconData statusDisplayIcon;

    switch (_studentAttendanceStatus) {
      case 'present':
        statusDisplayColor = _presentColor;
        statusDisplayText = 'PRESENT';
        statusDisplayIcon = Icons.check_circle_outline_rounded;
        break;
      case 'absent':
        statusDisplayColor = _absentColor;
        statusDisplayText = 'ABSENT';
        statusDisplayIcon = Icons.cancel_outlined;
        break;
      default:
        statusDisplayColor = _hintColor;
        statusDisplayText = 'UNMARKED';
        statusDisplayIcon = Icons.help_outline_rounded;
        break;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: _borderColor.withOpacity(0.5), width: 1),
        ),
        clipBehavior: Clip.antiAlias,
        color: _cardColor,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(statusDisplayIcon, size: 36, color: statusDisplayColor),
                  const SizedBox(width: 15),
                  Text(
                    statusDisplayText,
                    style: GoogleFonts.lora(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: statusDisplayColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Divider(color: _borderColor.withOpacity(0.5), thickness: 1),
              const SizedBox(height: 10),
              Text(
                'Course: ${_selectedCourseTitle?? 'Select a Course'}',
                style: GoogleFonts.openSans(fontSize: 16, color: _textColor),
              ),
              const SizedBox(height: 5),
              Text(
                'Date: ${DateFormat('EEE, MMM d, yyyy').format(_selectedDay)}',
                style: GoogleFonts.openSans(fontSize: 16, color: _textColor),
              ),
              const SizedBox(height: 5),
              if (_attendanceMarkedAt!= null)
                Text(
                  'Marked At: ${DateFormat('h:mm a, MMM d').format(_attendanceMarkedAt!)}',
                  style: GoogleFonts.openSans(fontSize: 14, color: _hintColor),
                ),
              Text(
                'Marked By: $_attendanceMarkedBy',
                style: GoogleFonts.openSans(fontSize: 14, color: _hintColor),
              ),
              const SizedBox(height: 20),
              Center(
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Implement logic to appeal attendance, or view daily report
                    _showSnackBar('Feature to appeal attendance coming soon!', _accentColor);
                  },
                  icon: const Icon(Icons.feedback_outlined, size: 24),
                  label: Text('Appeal Attendance', style: GoogleFonts.openSans(fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _accentColor,
                    foregroundColor: _cardColor,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}