// lib/admin/add_notes_page.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart'; // For elegant typography
import 'package:intl/intl.dart'; // For date formatting

class AddNotesPage extends StatefulWidget {
  const AddNotesPage({super.key});

  @override
  State<AddNotesPage> createState() => _AddNotesPageState();
}

class _AddNotesPageState extends State<AddNotesPage> with TickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- Controllers for the Add/Edit form ---
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _tagsController = TextEditingController(); // For optional tags

  bool _isLoading = false; // For saving note to Firebase
  String? _editingNoteId; // To track which note is being edited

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
    _titleController.dispose();
    _contentController.dispose();
    _tagsController.dispose();
    _formAnimController.dispose();
    _listHeaderAnimController.dispose();
    super.dispose();
  }

  // --- Save Note (Add/Update) ---
  Future<void> _saveNote() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final Map<String, dynamic> noteData = {
          'title': _titleController.text.trim(),
          'content': _contentController.text.trim(),
          'tags': _tagsController.text.trim().split(',').map((tag) => tag.trim()).where((tag) => tag.isNotEmpty).toList(),
          'lastModified': Timestamp.now(),
          'adminId': 'admin_id_placeholder', // TODO: Replace with actual admin user ID
        };

        if (_editingNoteId == null) {
          // Add new note
          await _firestore.collection('notes').add(noteData);
          _showSnackBar('Note added successfully!', Colors.green.shade700);
        } else {
          // Update existing note
          await _firestore.collection('notes').doc(_editingNoteId).update(noteData);
          _showSnackBar('Note updated successfully!', Colors.green.shade700);
        }
        _resetForm(); // Clear form after save
      } catch (e) {
        _showSnackBar('Failed to save note: $e', Colors.redAccent);
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // --- Edit Note Handler ---
  void _editNote(Map<String, dynamic> note) {
    setState(() {
      _editingNoteId = note['id'];
      _titleController.text = note['title']?? '';
      _contentController.text = note['content']?? '';
      _tagsController.text = (note['tags'] as List<dynamic>?)?.join(', ')?? '';
    });
    // Scroll to the top of the form for editing
    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      alignment: 0.0,
    );
  }

  // --- Delete Note Handler ---
  Future<void> _deleteNote(String noteId) async {
    bool confirmDelete = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          backgroundColor: Colors.white,
          title: Text(
            "Confirm Deletion",
            style: GoogleFonts.merriweather(fontWeight: FontWeight.w700, color: const Color(0xFF4A4A4A)),
          ),
          content: Text(
            "Are you absolutely sure you want to delete this note? This action cannot be undone.",
            style: GoogleFonts.montserrat(color: Colors.grey[700]),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              style: TextButton.styleFrom(foregroundColor: Colors.grey),
              child: Text("Cancel", style: GoogleFonts.montserrat()),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC42828), // Deep red
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 3,
              ),
              child: Text("Delete", style: GoogleFonts.montserrat(fontWeight: FontWeight.w600)),
            ),
          ],
        );
      },
    )?? false;

    if (confirmDelete) {
      try {
        await _firestore.collection('notes').doc(noteId).delete();
        _showSnackBar('Note deleted successfully!', Colors.brown.shade700);
      } catch (e) {
        _showSnackBar('Failed to delete note: $e', Colors.redAccent);
      }
    }
  }

  // --- Reset Form ---
  void _resetForm() {
    setState(() {
      _titleController.clear();
      _contentController.clear();
      _tagsController.clear();
      _editingNoteId = null;
    });
  }

  // Helper for consistent SnackBar messages
  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.montserrat(color: Colors.white)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(10),
      ),
    );
  }

  // Helper for consistent input decoration styling (Old Money theme)
  InputDecoration _inputDecoration(String label, {IconData? icon, String? hintText}) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      prefixIcon: icon!= null? Icon(icon, color: const Color(0xFF6B584E)) : null, // Dark brown/goldish icon
      labelStyle: GoogleFonts.montserrat(color: Colors.grey.shade700, fontSize: 15),
      hintStyle: GoogleFonts.montserrat(color: Colors.grey.shade400),
      floatingLabelStyle: GoogleFonts.montserrat(color: const Color(0xFF4A4A4A), fontWeight: FontWeight.w600), // Darker label
      filled: true,
      fillColor: const Color(0xFFF9F6F0), // Creamy background
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10), // Slightly less rounded
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF4A4A4A), width: 2), // Dark accent border
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFC42828), width: 2), // Deep red for error
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFC42828), width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFE8DA), // Muted cream background
      appBar: AppBar(
        title: Text(
          _editingNoteId == null? "Add New Note" : "Edit Note",
          style: GoogleFonts.merriweather( // Classic serif font for app bar title
            fontWeight: FontWeight.w800,
            color: Colors.white,
            fontSize: 22,
          ),
        ),
        centerTitle: false,
        backgroundColor: const Color(0xFF4A4A4A), // Dark charcoal/brown
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient( // Subtle gradient for depth
              colors: [const Color(0xFF4A4A4A), const Color(0xFF6B584E)], // Dark charcoal to rich brown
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
          if (_editingNoteId!= null)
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
                          _editingNoteId == null? "Jot Down a New Idea" : "Refine Your Thoughts",
                          style: GoogleFonts.merriweather( // Classic serif for section titles
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF4A4A4A), // Dark accent
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _editingNoteId == null
                          ? "Capture your insights and important details."
                              : "Update the selected note with new information.",
                          style: GoogleFonts.montserrat( // Clean sans-serif for body text
                            fontSize: 15,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        const SizedBox(height: 30),

                        TextFormField(
                          controller: _titleController,
                          decoration: _inputDecoration('Note Title', icon: Icons.title_rounded, hintText: 'e.g., Meeting with Dept Head'),
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Note title is required';
                            return null;
                          },
                          style: GoogleFonts.montserrat(fontSize: 16, color: Colors.black87),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _contentController,
                          decoration: _inputDecoration('Content', icon: Icons.edit_note_rounded, hintText: 'Detailed content of your note...'),
                          maxLines: 8, // More lines for content
                          style: GoogleFonts.montserrat(fontSize: 16, color: Colors.black87),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _tagsController,
                          decoration: _inputDecoration('Tags (comma-separated)', icon: Icons.local_offer_rounded, hintText: 'e.g., important, research, urgent'),
                          style: GoogleFonts.montserrat(fontSize: 16, color: Colors.black87),
                        ),
                        const SizedBox(height: 40),

                        Center(
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _isLoading? null : _saveNote,
                              icon: _isLoading
                              ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Icon(_editingNoteId == null? Icons.save_rounded : Icons.system_update_alt_rounded, size: 24),
                              label: Text(
                                _isLoading? 'Saving Note...' : (_editingNoteId == null? 'Save Note' : 'Update Note'),
                                style: GoogleFonts.merriweather(fontWeight: FontWeight.w700, fontSize: 18), // Classic font for button
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _editingNoteId == null? const Color(0xFF6B584E) : const Color(0xFF2E6A8A), // Rich brown/deep blue
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10), // Less rounded for elegance
                                ),
                                elevation: 8,
                                shadowColor: _editingNoteId == null? const Color(0xFF6B584E).withOpacity(0.4) : const Color(0xFF2E6A8A).withOpacity(0.4),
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
                    "Your Collected Notes",
                    style: GoogleFonts.merriweather(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF4A4A4A),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 15),
            StreamBuilder<QuerySnapshot>(
              stream: _firestore.collection('notes').orderBy('lastModified', descending: true).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Text(
                        'Error loading notes: ${snapshot.error}',
                        style: GoogleFonts.montserrat(color: const Color(0xFFC42828)),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF6B584E))); // Themed loader
                }

                final notes = snapshot.data!.docs;

                if (notes.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(30.0),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.notes_outlined, size: 80, color: Colors.grey.shade400),
                          const SizedBox(height: 20),
                          Text(
                            "No notes recorded yet. Start writing!",
                            textAlign: TextAlign.center,
                            style: GoogleFonts.montserrat(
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
                  itemCount: notes.length,
                  itemBuilder: (context, index) {
                    final noteData = notes[index].data() as Map<String, dynamic>;
                    final noteId = notes[index].id;
                    return NoteListTile(
                      noteData: noteData,
                      noteId: noteId,
                      onEdit: _editNote,
                      onDelete: _deleteNote,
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

// Dedicated Widget for a single Note List Tile (styled for Old Money)
class NoteListTile extends StatefulWidget {
  final Map<String, dynamic> noteData;
  final String noteId;
  final Function(Map<String, dynamic>) onEdit;
  final Function(String) onDelete;
  final int index;

  const NoteListTile({
    super.key,
    required this.noteData,
    required this.noteId,
    required this.onEdit,
    required this.onDelete,
    required this.index,
  });

  @override
  State<NoteListTile> createState() => _NoteListTileState();
}

class _NoteListTileState extends State<NoteListTile> with SingleTickerProviderStateMixin {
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
    final DateTime lastModified = (widget.noteData['lastModified'] as Timestamp?)?.toDate()?? DateTime.now();
    final String formattedDate = DateFormat('MMM d, yyyy').format(lastModified);
    final List<String> tags = (widget.noteData['tags'] as List<dynamic>?)?.map((tag) => tag.toString()).toList()?? [];

    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _opacityAnimation,
        child: Card(
          margin: const EdgeInsets.only(bottom: 12.0),
          elevation: 4, // Subtle elevation
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12), // Elegant rounding
            side: BorderSide(color: Colors.grey.shade300, width: 0.8), // Subtle border
          ),
          clipBehavior: Clip.antiAlias,
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            leading: CircleAvatar(
              backgroundColor: const Color(0xFF6B584E), // Rich brown
              child: Icon(Icons.note_alt_outlined, color: Colors.white.withOpacity(0.8)), // Subtle icon
            ),
            title: Text(
              widget.noteData['title']?? 'Untitled Note',
              style: GoogleFonts.merriweather( // Classic font for title
                fontWeight: FontWeight.w700,
                fontSize: 17,
                color: const Color(0xFF4A4A4A), // Dark accent
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Last Modified: $formattedDate',
                  style: GoogleFonts.montserrat(fontSize: 13, color: Colors.grey[700]),
                ),
                if (tags.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Wrap(
                      spacing: 6.0,
                      runSpacing: 4.0,
                      children: tags.map((tag) => Chip(
                        label: Text(tag, style: GoogleFonts.montserrat(fontSize: 11, color: const Color(0xFF6B584E))),
                        backgroundColor: const Color(0xFFF0EAE4), // Creamy background for tags
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6), side: BorderSide(color: Colors.grey.shade300)),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      )).toList(),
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
                      widget.noteData['content']?? 'No content provided.',
                      style: GoogleFonts.montserrat(fontSize: 14, color: Colors.grey[800], height: 1.5),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => widget.onEdit({'id': widget.noteId,...widget.noteData}),
                          icon: const Icon(Icons.edit_rounded, size: 20),
                          label: Text('Edit', style: GoogleFonts.montserrat(fontWeight: FontWeight.w600)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2E6A8A), // Deep blue
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            elevation: 3,
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton.icon(
                          onPressed: () => widget.onDelete(widget.noteId),
                          icon: const Icon(Icons.delete_forever_rounded, size: 20),
                          label: Text('Delete', style: GoogleFonts.montserrat(fontWeight: FontWeight.w600)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFC42828), // Deep red
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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