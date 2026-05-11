// lib/admin/add_timetable_page.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart'; // For modern typography
import 'package:intl/intl.dart'; // For time formatting

class AddTimetablePage extends StatefulWidget {
  const AddTimetablePage({super.key});

  @override
  State<AddTimetablePage> createState() => _AddTimetablePageState();
}

class _AddTimetablePageState extends State<AddTimetablePage> with TickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- Controllers for the Add/Edit form ---
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _courseTitleController = TextEditingController();
  final TextEditingController _instructorController = TextEditingController();
  final TextEditingController _roomController = TextEditingController();
  final TextEditingController _batchController = TextEditingController(); // Optional: for filtering by batch

  String _selectedDay = 'Monday'; // Default day
  TimeOfDay _selectedStartTime = TimeOfDay.now();
  TimeOfDay _selectedEndTime = TimeOfDay.now();

  final List<String> _daysOfWeek = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday'
  ];

  bool _isLoading = false; // For saving entry to Firebase
  String? _editingEntryId; // To track which entry is being edited

  // Animation controllers for the form and list headers
  late AnimationController _formAnimController;
  late Animation<double> _formOpacity;
  late Animation<Offset> _formOffset;

  late AnimationController _listHeaderAnimController;
  late Animation<double> _listHeaderOpacity;
  late Animation<Offset> _listHeaderOffset;

  // Tech Gradient theme colors
  final Color _primaryColor = const Color(0xFF42A5F5); // Blue
  final Color _secondaryColor = const Color(0xFF26C6DA); // Cyan/Teal
  final Color _accentColor = const Color(0xFF673AB7); // Deep Purple
  final Color _backgroundColor = const Color(0xFFE3F2FD); // Light Blue Background

  @override
  void initState() {
    super.initState();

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
    _courseTitleController.dispose();
    _instructorController.dispose();
    _roomController.dispose();
    _batchController.dispose();
    _formAnimController.dispose();
    _listHeaderAnimController.dispose();
    super.dispose();
  }

  // --- Time Pickers (Themed) ---
  Future<void> _selectTime(BuildContext context, bool isStartTime) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isStartTime? _selectedStartTime : _selectedEndTime,
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: _primaryColor, // Header background color
              onPrimary: Colors.white, // Header text color
              onSurface: Colors.black87, // Body text color
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: _primaryColor, // Button text color
                textStyle: GoogleFonts.poppins(),
              ),
            ),
            textTheme: TextTheme(
              bodyLarge: GoogleFonts.poppins(),
              bodyMedium: GoogleFonts.poppins(),
              titleLarge: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked!= null) {
      setState(() {
        if (isStartTime) {
          _selectedStartTime = picked;
        } else {
          _selectedEndTime = picked;
        }
      });
    }
  }

  // --- Save Entry (Add/Update) ---
  Future<void> _saveEntry() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final Map<String, dynamic> entryData = {
          'courseTitle': _courseTitleController.text.trim(),
          'instructor': _instructorController.text.trim(),
          'dayOfWeek': _selectedDay,
          'startTime': _selectedStartTime.format(context),
          'endTime': _selectedEndTime.format(context),
          'room': _roomController.text.trim(),
          'batch': _batchController.text.trim().isEmpty? 'All' : _batchController.text.trim(), // Default batch if empty
          'creationDate': Timestamp.now(),
          'adminId': 'admin_id_placeholder', // TODO: Replace with actual admin user ID
        };

        if (_editingEntryId == null) {
          await _firestore.collection('timetables').add(entryData);
          _showSnackBar('Timetable entry added successfully!', Colors.green.shade600);
        } else {
          await _firestore.collection('timetables').doc(_editingEntryId).update(entryData);
          _showSnackBar('Timetable entry updated successfully!', Colors.green.shade600);
        }
        _resetForm();
      } catch (e) {
        _showSnackBar('Failed to save timetable entry: $e', Colors.redAccent);
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // --- Edit Entry Handler ---
  void _editEntry(Map<String, dynamic> entry) {
    setState(() {
      _editingEntryId = entry['id'];
      _courseTitleController.text = entry['courseTitle']?? '';
      _instructorController.text = entry['instructor']?? '';
      _roomController.text = entry['room']?? '';
      _batchController.text = entry['batch'] == 'All'? '' : entry['batch']?? '';
      _selectedDay = entry['dayOfWeek']?? 'Monday';

      // Parse time strings back to TimeOfDay
      final String? startTimeStr = entry['startTime'];
      if (startTimeStr!= null && startTimeStr.contains(':')) {
        final List<String> parts = startTimeStr.split(':');
        _selectedStartTime = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
      } else {
        _selectedStartTime = TimeOfDay.now(); // Fallback
      }

      final String? endTimeStr = entry['endTime'];
      if (endTimeStr!= null && endTimeStr.contains(':')) {
        final List<String> parts = endTimeStr.split(':');
        _selectedEndTime = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
      } else {
        _selectedEndTime = TimeOfDay.now(); // Fallback
      }
    });
    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      alignment: 0.0,
    );
  }

  // --- Delete Entry Handler ---
  Future<void> _deleteEntry(String entryId) async {
    bool confirmDelete = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          backgroundColor: Colors.white,
          title: Text(
            "Confirm Deletion",
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: _accentColor),
          ),
          content: Text(
            "Are you absolutely sure you want to delete this timetable entry? This action cannot be undone.",
            style: GoogleFonts.poppins(color: Colors.grey[700]),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              style: TextButton.styleFrom(foregroundColor: Colors.grey),
              child: Text("Cancel", style: GoogleFonts.poppins()),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 3,
              ),
              child: Text("Delete", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            ),
          ],
        );
      },
    )?? false;

    if (confirmDelete) {
      try {
        await _firestore.collection('timetables').doc(entryId).delete();
        _showSnackBar('Timetable entry deleted successfully!', Colors.deepOrange);
      } catch (e) {
        _showSnackBar('Failed to delete timetable entry: $e', Colors.redAccent);
      }
    }
  }

  // --- Reset Form ---
  void _resetForm() {
    setState(() {
      _courseTitleController.clear();
      _instructorController.clear();
      _roomController.clear();
      _batchController.clear();
      _selectedDay = 'Monday';
      _selectedStartTime = TimeOfDay.now();
      _selectedEndTime = TimeOfDay.now();
      _editingEntryId = null;
    });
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

  // Helper for consistent input decoration styling (Tech Gradient theme)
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: Text(
          _editingEntryId == null? "Add Timetable Entry" : "Edit Timetable Entry",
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
        actions: [
          if (_editingEntryId!= null)
            FadeTransition(
              opacity: _formOpacity,
              child: IconButton(
                icon: const Icon(Icons.cancel_rounded, color: Colors.white),
                onPressed: _resetForm,
                tooltip: 'Cancel Edit',
              ),
            ),
        ],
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
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _editingEntryId == null? "New Schedule Slot" : "Adjust Schedule Slot",
                          style: GoogleFonts.poppins(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: _accentColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _editingEntryId == null
                             ? "Define a new class, lab, or meeting time."
                              : "Update the details for this timetable entry.",
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 30),

                        TextFormField(
                          controller: _courseTitleController,
                          decoration: _inputDecoration('Course Title', icon: Icons.book_rounded, hintText: 'e.g., CS101 - Intro to Programming'),
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Course title is required';
                            return null;
                          },
                          style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _instructorController,
                          decoration: _inputDecoration('Instructor Name', icon: Icons.person_rounded, hintText: 'e.g., Dr. Alice Smith'),
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Instructor name is required';
                            return null;
                          },
                          style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87),
                        ),
                        const SizedBox(height: 20),

                        // Day of Week Dropdown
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
                              initialValue: _selectedDay,
                              icon: Icon(Icons.arrow_drop_down, color: _primaryColor),
                              decoration: InputDecoration(
                                labelText: 'Day of Week',
                                labelStyle: GoogleFonts.poppins(color: Colors.grey.shade700, fontSize: 15),
                                floatingLabelStyle: GoogleFonts.poppins(color: _accentColor, fontWeight: FontWeight.w600),
                                border: InputBorder.none,
                                prefixIcon: Icon(Icons.calendar_today_rounded, color: _primaryColor),
                                contentPadding: EdgeInsets.zero, // Remove default content padding
                              ),
                              items: _daysOfWeek.map((String day) {
                                return DropdownMenuItem<String>(
                                  value: day,
                                  child: Text(day, style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87)),
                                );
                              }).toList(),
                              onChanged: (String? newValue) {
                                setState(() {
                                  _selectedDay = newValue!;
                                });
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Start and End Time Pickers
                        Row(
                          children: [
                            Expanded(
                              child: _buildTimePickerButton(
                                context,
                                label: 'Start Time',
                                value: _selectedStartTime.format(context),
                                icon: Icons.schedule_rounded,
                                onTap: () => _selectTime(context, true),
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: _buildTimePickerButton(
                                context,
                                label: 'End Time',
                                value: _selectedEndTime.format(context),
                                icon: Icons.access_time_rounded,
                                onTap: () => _selectTime(context, false),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _roomController,
                          decoration: _inputDecoration('Room/Venue', icon: Icons.location_on_rounded, hintText: 'e.g., Lecture Hall 101'),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter a room or venue';
                            }
                            return null;
                          },
                          style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _batchController,
                          decoration: _inputDecoration('Batch (Optional)', icon: Icons.group_rounded, hintText: 'e.g., 2024-B, leave empty for All'),
                          style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87),
                        ),
                        const SizedBox(height: 40),

                        Center(
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _isLoading? null : _saveEntry,
                              icon: _isLoading
                                 ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Icon(_editingEntryId == null? Icons.add_rounded : Icons.save_rounded, size: 24),
                              label: Text(
                                _isLoading? 'Saving Entry...' : (_editingEntryId == null? 'Add Entry' : 'Update Entry'),
                                style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _editingEntryId == null? _primaryColor : _secondaryColor,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                elevation: 8,
                                shadowColor: _editingEntryId == null? _primaryColor.withOpacity(0.4) : _secondaryColor.withOpacity(0.4),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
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
                    "Current Timetable Slots",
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
              stream: _firestore.collection('timetables').orderBy('dayOfWeek').orderBy('startTime').snapshots(),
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

                final entries = snapshot.data!.docs;

                if (entries.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(30.0),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.calendar_today_outlined, size: 80, color: _primaryColor.withOpacity(0.3)),
                          const SizedBox(height: 20),
                          Text(
                            "No timetable entries created yet!",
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
                    return TimetableListTile(
                      entryData: entryData,
                      entryId: entryId,
                      onEdit: _editEntry,
                      onDelete: _deleteEntry,
                      index: index,
                      primaryColor: _primaryColor, // Pass theme colors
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

  // Helper widget for Time picker buttons
  Widget _buildTimePickerButton(BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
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
        child: Row(
          children: [
            Icon(icon, color: _primaryColor),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  Text(
                    value,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Dedicated Widget for a single Timetable List Tile (styled for Tech Gradient)
class TimetableListTile extends StatefulWidget {
  final Map<String, dynamic> entryData;
  final String entryId;
  final Function(Map<String, dynamic>) onEdit;
  final Function(String) onDelete;
  final int index;
  // Theme colors passed down
  final Color primaryColor;
  final Color accentColor;
  final Color secondaryColor;

  const TimetableListTile({
    super.key,
    required this.entryData,
    required this.entryId,
    required this.onEdit,
    required this.onDelete,
    required this.index,
    required this.primaryColor,
    required this.accentColor,
    required this.secondaryColor,
  });

  @override
  State<TimetableListTile> createState() => _TimetableListTileState();
}

class _TimetableListTileState extends State<TimetableListTile> with SingleTickerProviderStateMixin {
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
              width: 50, // Fixed width for day abbreviation
              height: 50,
              decoration: BoxDecoration(
                color: widget.primaryColor.withOpacity(0.1), // Light background for day
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: widget.primaryColor.withOpacity(0.3), width: 1),
              ),
              child: Center(
                child: Text(
                  dayOfWeek.substring(0, 3).toUpperCase(), // E.g., MON, TUE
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
                      'More details could go here, specific to this timetable entry or course.',
                      style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[800], height: 1.5),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => widget.onEdit({'id': widget.entryId,...widget.entryData}),
                          icon: const Icon(Icons.edit_rounded, size: 20),
                          label: Text('Edit', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: widget.secondaryColor, // Themed edit button
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            elevation: 3,
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton.icon(
                          onPressed: () => widget.onDelete(widget.entryId),
                          icon: const Icon(Icons.delete_forever_rounded, size: 20),
                          label: Text('Delete', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.shade400, // Standard delete red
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