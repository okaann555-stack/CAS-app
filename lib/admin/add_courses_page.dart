import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';

// Ensure google_fonts is in your pubspec.yaml

class AddCoursesPage extends StatefulWidget {
  const AddCoursesPage({super.key});

  @override
  State<AddCoursesPage> createState() => _AddCoursesPageState();
}

class _AddCoursesPageState extends State<AddCoursesPage> with TickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance; // Correctly initialized here

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _instructorController = TextEditingController();
  final TextEditingController _creditsController = TextEditingController();
  final TextEditingController _semesterController = TextEditingController();

  bool _isLoading = false;
  String? _editingCourseId;

  late AnimationController _formAnimController;
  late Animation<double> _formOpacity;
  late Animation<Offset> _formOffset;

  late AnimationController _listHeaderAnimController;
  late Animation<double> _listHeaderOpacity;
  late Animation<Offset> _listHeaderOffset;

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
    _codeController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    _instructorController.dispose();
    _creditsController.dispose();
    _semesterController.dispose();
    _formAnimController.dispose();
    _listHeaderAnimController.dispose();
    super.dispose();
  }

  Future<void> _saveCourse() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final Map<String, dynamic> courseData = {
          'code': _codeController.text.trim().toUpperCase(),
          'title': _titleController.text.trim(),
          'description': _descriptionController.text.trim(),
          'instructor': _instructorController.text.trim(),
          'credits': int.tryParse(_creditsController.text.trim())?? 0,
          'semester': _semesterController.text.trim(),
          'creationDate': Timestamp.now(),
          'adminId': 'admin_id_placeholder', // TODO: Replace with actual admin user ID
        };

        if (_editingCourseId == null) {
          // FIX: Use _firestore here
          await _firestore.collection('courses').add(courseData);
          _showSnackBar('Course added successfully!', Colors.green);
        } else {
          // FIX: And here
          await _firestore.collection('courses').doc(_editingCourseId).update(courseData);
          _showSnackBar('Course updated successfully!', Colors.green);
        }
        _resetForm();
      } catch (e) {
        _showSnackBar('Failed to save course: $e', Colors.redAccent);
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _editCourse(Map<String, dynamic> course) {
    setState(() {
      _editingCourseId = course['id'];
      _codeController.text = course['code']?? '';
      _titleController.text = course['title']?? '';
      _descriptionController.text = course['description']?? '';
      _instructorController.text = course['instructor']?? '';
      _creditsController.text = course['credits'].toString();
      _semesterController.text = course['semester']?? '';
    });
    // Scroll to the top of the form for editing
    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      alignment: 0.0,
    );
  }

  Future<void> _deleteCourse(String courseId) async {
    bool confirmDelete = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: Colors.white,
          title: Text(
            "Confirm Deletion",
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: Colors.deepPurple),
          ),
          content: Text(
            "Are you absolutely sure you want to delete this course? This action cannot be undone.",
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
        // FIX: Use _firestore here
        await _firestore.collection('courses').doc(courseId).delete();
        _showSnackBar('Course deleted successfully!', Colors.deepOrange);
      } catch (e) {
        _showSnackBar('Failed to delete course: $e', Colors.redAccent);
      }
    }
  }

  void _resetForm() {
    setState(() {
      _codeController.clear();
      _titleController.clear();
      _descriptionController.clear();
      _instructorController.clear();
      _creditsController.clear();
      _semesterController.clear();
      _editingCourseId = null;
    });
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

  InputDecoration _inputDecoration(String label, {IconData? icon, String? hintText}) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      prefixIcon: icon!= null? Icon(icon, color: Colors.deepPurple.shade400) : null,
      labelStyle: GoogleFonts.poppins(color: Colors.grey.shade700, fontSize: 15),
      hintStyle: GoogleFonts.poppins(color: Colors.grey.shade400),
      floatingLabelStyle: GoogleFonts.poppins(color: Colors.deepPurple, fontWeight: FontWeight.w600),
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
      backgroundColor: Colors.indigo.shade50,
      appBar: AppBar(
        title: Text(
          _editingCourseId == null? "Add New Course" : "Edit Course",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w800,
            color: Colors.white,
            fontSize: 22,
          ),
        ),
        centerTitle: false,
        backgroundColor: Colors.deepPurple,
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
        actions: [
          if (_editingCourseId!= null)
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
                          _editingCourseId == null? "Course Creation" : "Edit Course Details",
                          style: GoogleFonts.poppins(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: Colors.deepPurple.shade800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _editingCourseId == null
                            ? "Enter the details for a new course."
                              : "Modify the details of the selected course.",
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 30),

                        TextFormField(
                          controller: _codeController,
                          decoration: _inputDecoration('Course Code', icon: Icons.vpn_key_rounded, hintText: 'e.g., CS101'),
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Course code is required';
                            return null;
                          },
                          style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _titleController,
                          decoration: _inputDecoration('Course Title', icon: Icons.book_rounded),
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Course title is required';
                            return null;
                          },
                          style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _descriptionController,
                          decoration: _inputDecoration('Description', icon: Icons.notes_rounded, hintText: 'Detailed overview of the course content.'),
                          maxLines: 4,
                          style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _instructorController,
                          decoration: _inputDecoration('Instructor Name', icon: Icons.person_rounded),
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Instructor name is required';
                            return null;
                          },
                          style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _creditsController,
                          decoration: _inputDecoration('Credits', icon: Icons.star_rounded, hintText: 'e.g., 3'),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty || int.tryParse(value) == null) {
                              return 'Enter a valid number for credits';
                            }
                            return null;
                          },
                          style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _semesterController,
                          decoration: _inputDecoration('Semester', icon: Icons.calendar_today_rounded, hintText: 'e.g., Fall 2026'),
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Semester is required';
                            return null;
                          },
                          style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87),
                        ),
                        const SizedBox(height: 40),

                        Center(
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _isLoading? null : _saveCourse,
                              icon: _isLoading
                                ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Icon(_editingCourseId == null? Icons.add_rounded : Icons.save_rounded, size: 24),
                              label: Text(
                                _isLoading? 'Saving Course...' : (_editingCourseId == null? 'Add Course' : 'Update Course'),
                                style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _editingCourseId == null? Colors.deepPurple.shade600 : Colors.blue.shade600,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                elevation: 8,
                                shadowColor: _editingCourseId == null? Colors.deepPurple.shade300 : Colors.blue.shade300,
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
                    "All Existing Courses",
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.deepPurple.shade800,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 15),
            StreamBuilder<QuerySnapshot>(
              // FIX: Use _firestore here
              stream: _firestore.collection('courses').orderBy('code').snapshots(),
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
                  return const Center(child: CircularProgressIndicator(color: Colors.deepPurple));
                }

                final courses = snapshot.data!.docs;

                if (courses.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(30.0),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.school_outlined, size: 80, color: Colors.indigo.shade200),
                          const SizedBox(height: 20),
                          Text(
                            "No courses registered yet!",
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
                  shrinkWrap: true, // Important for nested ListView in SingleChildScrollView
                  physics: const NeverScrollableScrollPhysics(), // Disable internal scrolling
                  padding: const EdgeInsets.all(16.0),
                  itemCount: courses.length,
                  itemBuilder: (context, index) {
                    final courseData = courses[index].data() as Map<String, dynamic>;
                    final courseId = courses[index].id;
                    return CourseListTile(
                      courseData: courseData,
                      courseId: courseId,
                      onEdit: _editCourse,
                      onDelete: _deleteCourse,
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
}

// Dedicated Widget for a single Course List Tile
class CourseListTile extends StatefulWidget {
  final Map<String, dynamic> courseData;
  final String courseId;
  final Function(Map<String, dynamic>) onEdit;
  final Function(String) onDelete;
  final int index;

  const CourseListTile({
    super.key,
    required this.courseData,
    required this.courseId,
    required this.onEdit,
    required this.onDelete,
    required this.index,
  });

  @override
  State<CourseListTile> createState() => _CourseListTileState();
}

class _CourseListTileState extends State<CourseListTile> with SingleTickerProviderStateMixin {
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
              backgroundColor: Colors.deepPurple.shade600,
              child: Text(
                widget.courseData['code']?.substring(0, 2)?? '??', // First two letters of code
                style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            title: Text(
              widget.courseData['title']?? 'No Title',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                fontSize: 17,
                color: Colors.deepPurple.shade800,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Code: ${widget.courseData['code']?? 'N/A'} | Instructor: ${widget.courseData['instructor']?? 'N/A'}',
                  style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[700]),
                ),
                Text(
                  'Credits: ${widget.courseData['credits']?? 'N/A'} | Semester: ${widget.courseData['semester']?? 'N/A'}',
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
                      widget.courseData['description']?? 'No description provided.',
                      style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[800], height: 1.5),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => widget.onEdit({'id': widget.courseId,...widget.courseData}),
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
                          onPressed: () => widget.onDelete(widget.courseId),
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