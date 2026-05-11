import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart'; // Ensure this is in pubspec.yaml

// You'll need google_fonts in your pubspec.yaml

class AddAssignmentsPage extends StatefulWidget {
  const AddAssignmentsPage({super.key});

  @override
  State<AddAssignmentsPage> createState() => _AddAssignmentsPageState();
}

class _AddAssignmentsPageState extends State<AddAssignmentsPage> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _courseController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _fileUrlController = TextEditingController();
  final TextEditingController _uploadedByController = TextEditingController();

  DateTime? _selectedDueDate;
  bool _isLoading = false;

  late AnimationController _formAnimationController;
  late Animation<double> _formOpacity;
  late Animation<Offset> _formOffset;

  @override
  void initState() {
    super.initState();
    _formAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _formOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _formAnimationController, curve: Curves.easeOut),
    );
    _formOffset = Tween<Offset>(begin: const Offset(0.0, 0.2), end: Offset.zero).animate(
      CurvedAnimation(parent: _formAnimationController, curve: Curves.easeOut),
    );

    _formAnimationController.forward();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _courseController.dispose();
    _descriptionController.dispose();
    _fileUrlController.dispose();
    _uploadedByController.dispose();
    _formAnimationController.dispose();
    super.dispose();
  }

  Future<void> _selectDueDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(DateTime.now().year + 5),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: Colors.deepPurple, // Header background color
            colorScheme: const ColorScheme.light(primary: Colors.deepPurple, onPrimary: Colors.white), // Selected day color
            buttonTheme: const ButtonThemeData(textTheme: ButtonTextTheme.primary), dialogTheme: DialogThemeData(backgroundColor: Colors.white),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDueDate) {
      setState(() {
        _selectedDueDate = picked;
      });
    }
  }

  Future<void> _addAssignment() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        await FirebaseFirestore.instance.collection('assignments').add({
          'title': _titleController.text.trim(),
          'course': _courseController.text.trim(),
          'description': _descriptionController.text.trim(),
          'fileUrl': _fileUrlController.text.trim().isEmpty ? null : _fileUrlController.text.trim(),
          'dueDate': _selectedDueDate != null ? Timestamp.fromDate(_selectedDueDate!) : null,
          'uploadedAt': Timestamp.now(),
          'uploadedBy': _uploadedByController.text.trim().isEmpty ? 'Admin' : _uploadedByController.text.trim(),
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Assignment Added Successfully!',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            margin: const EdgeInsets.all(10),
          ),
        );

        // Clear form fields
        _titleController.clear();
        _courseController.clear();
        _descriptionController.clear();
        _fileUrlController.clear();
        _uploadedByController.clear();
        setState(() {
          _selectedDueDate = null;
        });
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to add assignment: $e',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            margin: const EdgeInsets.all(10),
          ),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Custom Input Decoration
  InputDecoration _inputDecoration(String label, {IconData? icon, String? hintText}) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      prefixIcon: icon != null ? Icon(icon, color: Colors.deepPurple.shade400) : null,
      labelStyle: GoogleFonts.poppins(color: Colors.grey.shade700, fontSize: 15),
      hintStyle: GoogleFonts.poppins(color: Colors.grey.shade400),
      floatingLabelStyle: GoogleFonts.poppins(color: Colors.deepPurple, fontWeight: FontWeight.w600),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none, // No border by default
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.deepPurple, width: 2),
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
      backgroundColor: Colors.indigo.shade50, // Consistent background
      appBar: AppBar(
        title: Text(
          "Add New Assignment",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w800,
            color: Colors.white,
            fontSize: 22,
          ),
        ),
        centerTitle: false,
        backgroundColor: Colors.deepPurple, // Consistent primary color
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepPurple, Colors.indigo.shade700],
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
      body: SlideTransition(
        position: _formOffset,
        child: FadeTransition(
          opacity: _formOpacity,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Assignment Details",
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.deepPurple.shade800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Fill in the information below to create a new assignment for your students.",
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Title
                  TextFormField(
                    controller: _titleController,
                    decoration: _inputDecoration('Assignment Title', icon: Icons.title_rounded),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a title';
                      }
                      return null;
                    },
                    style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87),
                  ),
                  const SizedBox(height: 20),

                  // Course
                  TextFormField(
                    controller: _courseController,
                    decoration: _inputDecoration('Course Name', icon: Icons.class_rounded),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter the course name';
                      }
                      return null;
                    },
                    style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87),
                  ),
                  const SizedBox(height: 20),

                  // Description
                  TextFormField(
                    controller: _descriptionController,
                    decoration: _inputDecoration('Description', icon: Icons.description_rounded, hintText: 'e.g., Read chapter 5 and submit a summary'),
                    maxLines: 4,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a description';
                      }
                      return null;
                    },
                    style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87),
                  ),
                  const SizedBox(height: 20),

                  // Due Date Picker
                  GestureDetector(
                    onTap: () => _selectDueDate(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.grey.shade200, width: 1),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.calendar_today_rounded, color: Colors.deepPurple.shade400),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _selectedDueDate == null
                                  ? 'Select Due Date'
                                  : 'Due Date: ${_selectedDueDate!.day}/${_selectedDueDate!.month}/${_selectedDueDate!.year}',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                color: _selectedDueDate == null ? Colors.grey.shade700 : Colors.black87,
                                fontWeight: _selectedDueDate == null ? FontWeight.normal : FontWeight.w500,
                              ),
                            ),
                          ),
                          Icon(Icons.arrow_drop_down_circle_outlined, color: Colors.deepPurple.shade400),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // File URL (Optional)
                  TextFormField(
                    controller: _fileUrlController,
                    decoration: _inputDecoration('File URL (Optional)', icon: Icons.link_rounded, hintText: 'e.g., https://example.com/assignment.pdf'),
                    style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87),
                  ),
                  const SizedBox(height: 20),

                  // Uploaded By (Optional)
                  TextFormField(
                    controller: _uploadedByController,
                    decoration: _inputDecoration('Uploaded By (Optional)', icon: Icons.person_rounded, hintText: 'e.g., Prof. Smith'),
                    style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87),
                  ),
                  const SizedBox(height: 40),

                  // Submit Button
                  Center(
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _addAssignment,
                        icon: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.send_rounded, size: 24),
                        label: Text(
                          _isLoading ? 'Adding Assignment...' : 'Add Assignment',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple.shade600,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          elevation: 8,
                          shadowColor: Colors.deepPurple.shade300,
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
    );
  }
}