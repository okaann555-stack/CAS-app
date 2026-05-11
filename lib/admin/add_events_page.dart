// lib/admin/add_events_page.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart'; // For date formatting

class AddEventsPage extends StatefulWidget {
  const AddEventsPage({super.key});

  @override
  State<AddEventsPage> createState() => _AddEventsPageState();
}

class _AddEventsPageState extends State<AddEventsPage> with TickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- Controllers for the Add/Edit form ---
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  bool _isLoading = false; // For saving event to Firebase
  String? _editingEventId; // To track which event is being edited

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

    // Initialize form animations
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

    // Initialize list header animations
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
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _formAnimController.dispose();
    _listHeaderAnimController.dispose();
    super.dispose();
  }

  // --- Date and Time Pickers ---
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)), // Allow past events for context
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)), // 5 years from now
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.deepOrange, // Header background color
              onPrimary: Colors.white, // Header text color
              onSurface: Colors.black87, // Body text color
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Colors.deepOrange, // Button text color
                textStyle: GoogleFonts.poppins(),
              ),
            ),
            textTheme: TextTheme(
              bodyLarge: GoogleFonts.poppins(), // Date picker text
              bodyMedium: GoogleFonts.poppins(),
              titleLarge: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked!= null && picked!= _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.deepOrange, // Header background color
              onPrimary: Colors.white, // Header text color
              onSurface: Colors.black87, // Body text color
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Colors.deepOrange, // Button text color
                textStyle: GoogleFonts.poppins(),
              ),
            ),
            textTheme: TextTheme(
              bodyLarge: GoogleFonts.poppins(), // Time picker text
              bodyMedium: GoogleFonts.poppins(),
              titleLarge: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked!= null && picked!= _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  // --- Save Event (Add/Update) ---
  Future<void> _saveEvent() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final DateTime eventDateTime = DateTime(
          _selectedDate.year,
          _selectedDate.month,
          _selectedDate.day,
          _selectedTime.hour,
          _selectedTime.minute,
        );

        final Map<String, dynamic> eventData = {
          'title': _titleController.text.trim(),
          'description': _descriptionController.text.trim(),
          'location': _locationController.text.trim(),
          'eventDateTime': Timestamp.fromDate(eventDateTime),
          'creationDate': Timestamp.now(),
          'adminId': 'admin_id_placeholder', // TODO: Replace with actual admin user ID
        };

        if (_editingEventId == null) {
          // Add new event
          await _firestore.collection('events').add(eventData);
          _showSnackBar('Event added successfully!', Colors.green);
        } else {
          // Update existing event
          await _firestore.collection('events').doc(_editingEventId).update(eventData);
          _showSnackBar('Event updated successfully!', Colors.green);
        }
        _resetForm(); // Clear form after save
      } catch (e) {
        _showSnackBar('Failed to save event: $e', Colors.redAccent);
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // --- Edit Event Handler ---
  void _editEvent(Map<String, dynamic> event) {
    setState(() {
      _editingEventId = event['id'];
      _titleController.text = event['title']?? '';
      _descriptionController.text = event['description']?? '';
      _locationController.text = event['location']?? '';
      final DateTime eventDateTime = (event['eventDateTime'] as Timestamp).toDate();
      _selectedDate = DateTime(eventDateTime.year, eventDateTime.month, eventDateTime.day);
      _selectedTime = TimeOfDay.fromDateTime(eventDateTime);
    });
    // Scroll to the top of the form for editing
    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      alignment: 0.0,
    );
  }

  // --- Delete Event Handler ---
  Future<void> _deleteEvent(String eventId) async {
    bool confirmDelete = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: Colors.white,
          title: Text(
            "Confirm Deletion",
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: Colors.deepOrange),
          ),
          content: Text(
            "Are you absolutely sure you want to delete this event? This action cannot be undone.",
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
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
        await _firestore.collection('events').doc(eventId).delete();
        _showSnackBar('Event deleted successfully!', Colors.deepOrange);
      } catch (e) {
        _showSnackBar('Failed to delete event: $e', Colors.redAccent);
      }
    }
  }

  // --- Reset Form ---
  void _resetForm() {
    setState(() {
      _titleController.clear();
      _descriptionController.clear();
      _locationController.clear();
      _selectedDate = DateTime.now();
      _selectedTime = TimeOfDay.now();
      _editingEventId = null;
    });
  }

  // Helper for consistent SnackBar messages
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

  // Helper for consistent input decoration styling
  InputDecoration _inputDecoration(String label, {IconData? icon, String? hintText}) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      prefixIcon: icon!= null? Icon(icon, color: Colors.deepOrange.shade400) : null,
      labelStyle: GoogleFonts.poppins(color: Colors.grey.shade700, fontSize: 15),
      hintStyle: GoogleFonts.poppins(color: Colors.grey.shade400),
      floatingLabelStyle: GoogleFonts.poppins(color: Colors.deepOrange, fontWeight: FontWeight.w600),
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
        borderSide: const BorderSide(color: Colors.deepOrange, width: 2),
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
      backgroundColor: Colors.deepOrange.shade50, // Light themed background
      appBar: AppBar(
        title: Text(
          _editingEventId == null? "Add New Event" : "Edit Event",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w800,
            color: Colors.white,
            fontSize: 22,
          ),
        ),
        centerTitle: false,
        backgroundColor: Colors.deepOrange,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepOrange, Colors.redAccent.shade700], // Themed gradient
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
          if (_editingEventId!= null)
            FadeTransition(
              opacity: _formOpacity, // Use form animation for this action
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
                          _editingEventId == null? "Create Event" : "Edit Event Details",
                          style: GoogleFonts.poppins(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: Colors.deepOrange.shade800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _editingEventId == null
                           ? "Fill out the details for a new event."
                              : "Modify the details of the selected event.",
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 30),

                        TextFormField(
                          controller: _titleController,
                          decoration: _inputDecoration('Event Title', icon: Icons.event_note_rounded, hintText: 'e.g., Annual Sports Day'),
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Event title is required';
                            return null;
                          },
                          style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _descriptionController,
                          decoration: _inputDecoration('Description', icon: Icons.description_rounded, hintText: 'What is this event about?'),
                          maxLines: 3,
                          style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _locationController,
                          decoration: _inputDecoration('Location', icon: Icons.location_on_rounded, hintText: 'e.g., College Auditorium'),
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Location is required';
                            return null;
                          },
                          style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87),
                        ),
                        const SizedBox(height: 20),

                        // Date and Time Pickers as stylized buttons
                        Row(
                          children: [
                            Expanded(
                              child: _buildDateTimePickerButton(
                                context,
                                label: 'Select Date',
                                value: DateFormat('EEE, MMM d, yyyy').format(_selectedDate),
                                icon: Icons.calendar_today_rounded,
                                onTap: () => _selectDate(context),
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: _buildDateTimePickerButton(
                                context,
                                label: 'Select Time',
                                value: _selectedTime.format(context),
                                icon: Icons.access_time_rounded,
                                onTap: () => _selectTime(context),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 40),

                        Center(
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _isLoading? null : _saveEvent,
                              icon: _isLoading
                               ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Icon(_editingEventId == null? Icons.add_rounded : Icons.save_rounded, size: 24),
                              label: Text(
                                _isLoading? 'Saving Event...' : (_editingEventId == null? 'Add Event' : 'Update Event'),
                                style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _editingEventId == null? Colors.deepOrange.shade600 : Colors.blue.shade600,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                elevation: 8,
                                shadowColor: _editingEventId == null? Colors.deepOrange.shade300 : Colors.blue.shade300,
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
                    "Upcoming Events",
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.deepOrange.shade800,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 15),
            StreamBuilder<QuerySnapshot>(
              stream: _firestore.collection('events').orderBy('eventDateTime', descending: false).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Text(
                        'Error loading events: ${snapshot.error}',
                        style: GoogleFonts.poppins(color: Colors.redAccent),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Colors.deepOrange));
                }

                final events = snapshot.data!.docs;

                if (events.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(30.0),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.event_available_outlined, size: 80, color: Colors.orange.shade200),
                          const SizedBox(height: 20),
                          Text(
                            "No events scheduled yet!",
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
                  itemCount: events.length,
                  itemBuilder: (context, index) {
                    final eventData = events[index].data() as Map<String, dynamic>;
                    final eventId = events[index].id;
                    return EventListTile(
                      eventData: eventData,
                      eventId: eventId,
                      onEdit: _editEvent,
                      onDelete: _deleteEvent,
                      index: index, // For staggered animation
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 20), // Extra space at bottom
          ],
        ),
      ),
    );
  }

  // Helper widget for Date/Time picker buttons
  Widget _buildDateTimePickerButton(BuildContext context, {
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
            Icon(icon, color: Colors.deepOrange.shade400),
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

// Dedicated Widget for a single Event List Tile (styled)
class EventListTile extends StatefulWidget {
  final Map<String, dynamic> eventData;
  final String eventId;
  final Function(Map<String, dynamic>) onEdit;
  final Function(String) onDelete;
  final int index;

  const EventListTile({
    super.key,
    required this.eventData,
    required this.eventId,
    required this.onEdit,
    required this.onDelete,
    required this.index,
  });

  @override
  State<EventListTile> createState() => _EventListTileState();
}

class _EventListTileState extends State<EventListTile> with SingleTickerProviderStateMixin {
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
    final DateTime eventDateTime = (widget.eventData['eventDateTime'] as Timestamp).toDate();
    final String formattedDate = DateFormat('EEE, MMM d, yyyy').format(eventDateTime);
    final String formattedTime = DateFormat('h:mm a').format(eventDateTime);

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
            leading: CircleAvatar(
              backgroundColor: Colors.deepOrange.shade600,
              child: Text(
                eventDateTime.day.toString(), // Day of the month
                style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            title: Text(
              widget.eventData['title']?? 'No Title',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                fontSize: 17,
                color: Colors.deepOrange.shade800,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Location: ${widget.eventData['location']?? 'N/A'}',
                  style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[700]),
                ),
                Text(
                  'Date: $formattedDate | Time: $formattedTime',
                  style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[700]),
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
                      widget.eventData['description']?? 'No description provided.',
                      style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[800], height: 1.5),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => widget.onEdit({'id': widget.eventId,...widget.eventData}),
                          icon: const Icon(Icons.edit_rounded, size: 20),
                          label: Text('Edit', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade400,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            elevation: 3,
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton.icon(
                          onPressed: () => widget.onDelete(widget.eventId),
                          icon: const Icon(Icons.delete_forever_rounded, size: 20),
                          label: Text('Delete', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.shade400,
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