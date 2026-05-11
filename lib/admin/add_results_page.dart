// lib/admin/add_results_page.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart'; // For clean typography
import 'package:intl/intl.dart'; // For date formatting
import 'package:url_launcher/url_launcher.dart'; // For launching URLs

class AddResultsPage extends StatefulWidget {
  const AddResultsPage({super.key});

  @override
  State<AddResultsPage> createState() => _AddResultsPageState();
}

class _AddResultsPageState extends State<AddResultsPage> with TickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- Controllers for the Add/Edit form ---
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _studentIdController = TextEditingController();
  final TextEditingController _courseCodeController = TextEditingController();
  final TextEditingController _marksController = TextEditingController();
  final TextEditingController _gradeController = TextEditingController();

  bool _isLoading = false; // For saving result to Firebase
  String? _editingResultId; // To track which result is being edited

  // Animation controllers for the form and list headers
  late AnimationController _formAnimController;
  late Animation<double> _formOpacity;
  late Animation<Offset> _formOffset;

  late AnimationController _listHeaderAnimController;
  late Animation<double> _listHeaderOpacity;
  late Animation<Offset> _listHeaderOffset;

  // Minimalist Zen theme colors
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
    _studentIdController.dispose();
    _courseCodeController.dispose();
    _marksController.dispose();
    _gradeController.dispose();
    _formAnimController.dispose();
    _listHeaderAnimController.dispose();
    super.dispose();
  }

  // --- Save Result (Add/Update) ---
  Future<void> _saveResult() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final Map<String, dynamic> resultData = {
          'studentId': _studentIdController.text.trim(),
          'courseCode': _courseCodeController.text.trim().toUpperCase(),
          'marks': int.tryParse(_marksController.text.trim())?? 0,
          'grade': _gradeController.text.trim().toUpperCase(),
          'submissionDate': Timestamp.now(),
          'adminId': 'admin_id_placeholder', // TODO: Replace with actual admin user ID
        };

        if (_editingResultId == null) {
          await _firestore.collection('results').add(resultData);
          _showSnackBar('Result added successfully!', Colors.green);
        } else {
          await _firestore.collection('results').doc(_editingResultId).update(resultData);
          _showSnackBar('Result updated successfully!', Colors.green);
        }
        _resetForm();
      } catch (e) {
        _showSnackBar('Failed to save result: $e', _errorColor);
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // --- Edit Result Handler ---
  void _editResult(Map<String, dynamic> result) {
    setState(() {
      _editingResultId = result['id'];
      _studentIdController.text = result['studentId']?? '';
      _courseCodeController.text = result['courseCode']?? '';
      _marksController.text = result['marks'].toString();
      _gradeController.text = result['grade']?? '';
    });
    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      alignment: 0.0,
    );
  }

  // --- Delete Result Handler ---
  Future<void> _deleteResult(String resultId) async {
    bool confirmDelete = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          backgroundColor: _cardColor,
          title: Text(
            "Confirm Deletion",
            style: GoogleFonts.inter(fontWeight: FontWeight.w700, color: _accentColor),
          ),
          content: Text(
            "Are you absolutely sure you want to delete this result entry? This action cannot be undone.",
            style: GoogleFonts.inter(color: _textColor),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              style: TextButton.styleFrom(foregroundColor: _hintColor),
              child: Text("Cancel", style: GoogleFonts.inter()),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: _errorColor,
                foregroundColor: _cardColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 3,
              ),
              child: Text("Delete", style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
            ),
          ],
        );
      },
    )?? false;

    if (confirmDelete) {
      try {
        await _firestore.collection('results').doc(resultId).delete();
        _showSnackBar('Result entry deleted successfully!', _primaryColor);
      } catch (e) {
        _showSnackBar('Failed to delete result: $e', _errorColor);
      }
    }
  }

  // --- Reset Form ---
  void _resetForm() {
    setState(() {
      _studentIdController.clear();
      _courseCodeController.clear();
      _marksController.clear();
      _gradeController.clear();
      _editingResultId = null;
    });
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

  // Helper for consistent input decoration styling (Minimalist Zen theme)
  InputDecoration _inputDecoration(String label, {IconData? icon, String? hintText}) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      prefixIcon: icon!= null? Icon(icon, color: _accentColor) : null,
      labelStyle: GoogleFonts.inter(color: _textColor, fontSize: 15),
      hintStyle: GoogleFonts.inter(color: _hintColor),
      floatingLabelStyle: GoogleFonts.inter(color: _primaryColor, fontWeight: FontWeight.w600),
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
          _editingResultId == null? "Manage Results" : "Edit Result",
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w700,
            color: _textColor,
            fontSize: 20,
          ),
        ),
        centerTitle: false,
        backgroundColor: _cardColor, // White app bar
        elevation: 0.5, // Subtle shadow for AppBar
        actions: [
          if (_editingResultId!= null)
            FadeTransition(
              opacity: _formOpacity,
              child: IconButton(
                icon: Icon(Icons.cancel_outlined, color: _hintColor),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _editingResultId == null? "Record New Result" : "Update Student Result",
                        style: GoogleFonts.inter(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: _textColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _editingResultId == null
                       ? "Enter details for a new student examination result."
                            : "Modify the selected result entry.",
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          color: _hintColor,
                        ),
                      ),
                      const SizedBox(height: 30),

                      TextFormField(
                        controller: _studentIdController,
                        decoration: _inputDecoration('Student ID', icon: Icons.person_outline_rounded, hintText: 'e.g., STD12345'),
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Student ID is required';
                          return null;
                        },
                        style: GoogleFonts.inter(fontSize: 16, color: _textColor),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _courseCodeController,
                        decoration: _inputDecoration('Course Code', icon: Icons.book_outlined, hintText: 'e.g., MA101'),
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Course code is required';
                          return null;
                        },
                        style: GoogleFonts.inter(fontSize: 16, color: _textColor),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _marksController,
                        decoration: _inputDecoration('Marks Obtained', icon: Icons.score_outlined, hintText: 'e.g., 85'),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty || int.tryParse(value) == null) {
                            return 'Enter valid marks';
                          }
                          return null;
                        },
                        style: GoogleFonts.inter(fontSize: 16, color: _textColor),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _gradeController,
                        decoration: _inputDecoration('Grade', icon: Icons.star_outline_rounded, hintText: 'e.g., A+'),
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Grade is required';
                          return null;
                        },
                        style: GoogleFonts.inter(fontSize: 16, color: _textColor),
                      ),
                      const SizedBox(height: 40),

                      Center(
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _isLoading? null : _saveResult,
                            icon: _isLoading
                               ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Icon(_editingResultId == null? Icons.add_task_rounded : Icons.save_alt_rounded, size: 24),
                            label: Text(
                              _isLoading? 'Saving...' : (_editingResultId == null? 'Add Result' : 'Update Result'),
                              style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 18),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _editingResultId == null? _primaryColor : _accentColor,
                              foregroundColor: _cardColor,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              elevation: 4,
                              shadowColor: (_editingResultId == null? _primaryColor : _accentColor).withOpacity(0.3),
                            ),
                          ),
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
                    "Recorded Results",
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
              stream: _firestore.collection('results').orderBy('submissionDate', descending: true).snapshots(),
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
                            "No results recorded yet. Add one!",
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
                    return ResultListTile(
                      resultData: resultData,
                      resultId: resultId,
                      onEdit: _editResult,
                      onDelete: _deleteResult,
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

// Dedicated Widget for a single Result List Tile (styled for Minimalist Zen)
class ResultListTile extends StatefulWidget {
  final Map<String, dynamic> resultData;
  final String resultId;
  final Function(Map<String, dynamic>) onEdit;
  final Function(String) onDelete;
  final int index;
  // Theme colors passed down
  final Color primaryColor;
  final Color accentColor;
  final Color cardColor;
  final Color textColor;
  final Color hintColor;
  final Color errorColor;
  final Color borderColor;

  const ResultListTile({
    super.key,
    required this.resultData,
    required this.resultId,
    required this.onEdit,
    required this.onDelete,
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
  State<ResultListTile> createState() => _ResultListTileState();
}

class _ResultListTileState extends State<ResultListTile> with SingleTickerProviderStateMixin {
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
    final String studentId = widget.resultData['studentId']?? 'N/A';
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
              '$courseCode - $studentId',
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
                      'Detailed feedback or remarks for this result could be displayed here. Example: "Student showed strong understanding in unit 3, needs improvement in unit 1."',
                      style: GoogleFonts.inter(fontSize: 14, color: widget.textColor, height: 1.5),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => widget.onEdit({'id': widget.resultId,...widget.resultData}),
                          icon: Icon(Icons.edit_outlined, size: 20, color: widget.accentColor),
                          label: Text('Edit', style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: widget.accentColor)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: widget.cardColor,
                            elevation: 1, // Subtle elevation
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: widget.accentColor.withOpacity(0.5))),
                            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton.icon(
                          onPressed: () => widget.onDelete(widget.resultId),
                          icon: Icon(Icons.delete_outline_rounded, size: 20, color: widget.errorColor),
                          label: Text('Delete', style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: widget.errorColor)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: widget.cardColor,
                            elevation: 1,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: widget.errorColor.withOpacity(0.5))),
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