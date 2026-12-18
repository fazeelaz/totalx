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
        child: Column(mainAxisSize: MainAxisSize.min, children: [
            for (final s in ImageSource.values)
              ListTile(
                title: Text(s == ImageSource.camera ? 'Camera' : 'Gallery'),
                onTap: () => Navigator.pop(sheet, s),
              ),
        ]),
      ),
    );
    if (source == null) return;
    // Small thumbnail, so it fits comfortably inside a Firestore document.
    final file = await ImagePicker()
        .pickImage(source: source, maxWidth: 300, maxHeight: 300, imageQuality: 60);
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

  Widget _field(TextEditingController c, String label, String? Function(String) check,
          {bool number = false}) =>
      Padding(
        padding: const EdgeInsets.only(top: 12),
        child: TextFormField(
          controller: c,
          keyboardType: number ? TextInputType.number : TextInputType.name,
          inputFormatters: number ? [FilteringTextInputFormatter.digitsOnly] : null,
          decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
          validator: (v) => check(v!.trim()),
        ),
      );

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Add A New User', style: TextStyle(fontSize: 16)),
        content: Form(
          key: _form,
          child: SizedBox(
            width: 320,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
              GestureDetector(
                onTap: _pick,
                child: CircleAvatar(
                  radius: 40,
                  backgroundImage: _image == null
                      ? const AssetImage('assets/images/users/add_user_avatar.png')
                      : MemoryImage(_image!),
                ),
              ),
                _field(_name, 'Name', (v) => v.isEmpty || v.length > 50 ? 'Enter a name (max 50)' : null),
                _field(_phone, 'Phone Number',
                    (v) => v.length != 10 ? 'Enter 10 digits' : null, number: true),
                _field(_age, 'Age', (v) {
                final age = int.tryParse(v);
                  return age == null || age < 1 || age > 120 ? 'Enter a valid age' : null;
                }, number: true),
              ]),
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: _saving ? null : () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: _saving ? null : _save, child: Text(_saving ? 'Saving…' : 'Save')),
        ],
      );
}
