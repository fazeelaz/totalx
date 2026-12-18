import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../controllers/user_controller.dart';
import '../models/app_user.dart';

class AddUserDialog extends StatefulWidget {
  final UserController controller;
  const AddUserDialog({super.key, required this.controller});

  @override
  State<AddUserDialog> createState() => _AddUserDialogState();
}

class _AddUserDialogState extends State<AddUserDialog> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _age = TextEditingController();
  Uint8List? _image;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _age.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final s in ImageSource.values)
              ListTile(
                title: Text(s == ImageSource.camera ? 'Camera' : 'Gallery'),
                onTap: () => Navigator.pop(sheet, s),
              ),
          ],
        ),
      ),
    );
    if (source == null) return;
    // Small thumbnail, so it fits comfortably inside a Firestore document.
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 300,
      maxHeight: 300,
      imageQuality: 60,
    );
    final bytes = await file?.readAsBytes();
    if (bytes != null && mounted) setState(() => _image = bytes);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final controller = widget.controller;
    var saved = false;
    try {
      await controller.addUser(
        AppUser(
          name: _name.text.trim(),
          phone: _phone.text,
          age: int.parse(_age.text),
          image: _image,
        ),
      );
      saved = true;
      if (mounted) Navigator.pop(context);
      unawaited(controller.refresh());
    } on TimeoutException catch (error) {
      debugPrint('Add user timed out: $error');
      _showSaveError(
        'No connection. Check your internet connection and try again.',
      );
    } on FirebaseException catch (error) {
      debugPrint('Add user failed (${error.code}): $error');
      final message = switch (error.code) {
        'permission-denied' => 'Permission denied. Check Firestore access.',
        'unavailable' || 'deadline-exceeded' =>
          'No connection. Check your internet connection and try again.',
        'failed-precondition' =>
          'Firestore setup failed. Check the Firebase Console.',
        _ => 'Could not save the user. Please try again.',
      };
      _showSaveError(message);
    } catch (error) {
      debugPrint('Add user failed: $error');
      _showSaveError('Could not save the user. Please try again.');
    } finally {
      if (mounted && !saved) setState(() => _saving = false);
    }
  }

  void _showSaveError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _field(
    TextEditingController controller,
    String label,
    String? Function(String) validate, {
    bool number = false,
    int? maxDigits,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Color(0xFF8A8A8A)),
        ),
        const SizedBox(height: 7),
        TextFormField(
          controller: controller,
          keyboardType: number ? TextInputType.number : TextInputType.name,
          inputFormatters: [
            if (number) FilteringTextInputFormatter.digitsOnly,
            if (maxDigits != null) LengthLimitingTextInputFormatter(maxDigits),
          ],
          style: const TextStyle(fontSize: 14, color: Color(0xFF333333)),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: Color(0xFFD8D8D8)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: Color(0xFFD8D8D8)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: Color(0xFF1782FF)),
            ),
          ),
          validator: (value) => validate((value ?? '').trim()),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SizedBox(
        width: 368,
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(10, 18, 10, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Add A New User',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Semantics(
                    label: 'Choose profile photo',
                    button: true,
                    child: GestureDetector(
                      onTap: _pick,
                      child: SizedBox(
                        width: 88,
                        height: 88,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CircleAvatar(
                              radius: 40,
                              backgroundImage: _image == null
                                  ? const AssetImage(
                                      'assets/images/users/add_user_avatar.png',
                                    )
                                  : MemoryImage(_image!),
                            ),
                            Positioned(
                              bottom: 1,
                              child: Container(
                                width: 24,
                                height: 24,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF214A8A),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.camera_alt,
                                  color: Colors.white,
                                  size: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _field(
                  _name,
                  'Name',
                  (value) => value.isEmpty || value.length > 50
                      ? 'Enter a name (max 50)'
                      : null,
                ),
                const SizedBox(height: 12),
                _field(
                  _phone,
                  'Phone Number',
                  (value) => RegExp(r'^\d{10}$').hasMatch(value)
                      ? null
                      : 'Enter a valid 10-digit phone number',
                  number: true,
                  maxDigits: 10,
                ),
                const SizedBox(height: 12),
                _field(_age, 'Age', (value) {
                  final age = int.tryParse(value);
                  return age == null || age < 1 || age > 120
                      ? 'Enter a valid age'
                      : null;
                }, number: true),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SizedBox(
                      width: 103,
                      height: 34,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          backgroundColor: const Color(0xFFE5E5E5),
                          foregroundColor: const Color(0xFF777777),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: EdgeInsets.zero,
                        ),
                        onPressed: _saving
                            ? null
                            : () => Navigator.pop(context),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 103,
                      height: 34,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF1782FF),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: EdgeInsets.zero,
                        ),
                        onPressed: _saving ? null : _save,
                        child: Text(
                          _saving ? 'Saving…' : 'Save',
                          style: const TextStyle(fontSize: 13),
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
    );
  }
}
