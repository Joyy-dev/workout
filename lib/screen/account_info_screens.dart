import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:workout/provider/user_provider.dart';

class AccountInfoScreens extends StatefulWidget {
  const AccountInfoScreens({super.key});

  @override
  State<AccountInfoScreens> createState() => _AccountInfoScreensState();
}

class _AccountInfoScreensState extends State<AccountInfoScreens> {
  final _formKey = GlobalKey<FormState>();
  final _lastNameController = TextEditingController();
  final _firstNameController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  File? selectedImage;
  bool _didPopulateFields = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final authUser = FirebaseAuth.instance.currentUser;
      final provider = context.read<UserProvider>();
      if (authUser != null && provider.user == null) {
        provider.loadUser(authUser.uid);
      }
    });
  }

  @override
  void dispose() {
    _lastNameController.dispose();
    _firstNameController.dispose();
    super.dispose();
  }

  String maskEmail(String? email) {
    if (email == null || email.isEmpty || !email.contains('@')) {
      return email ?? '';
    }
    final parts = email.split('@');
    final name = parts[0];
    final domain = parts[1];

    if (name.length <= 2) {
      return email;
    }

    return '${name.substring(0, 1)}****@$domain';
  }

  Future<void> pickImageFromDevice() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (!mounted) return;

      if (image != null) {
        setState(() {
          selectedImage = File(image.path);
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to pick image: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<UserProvider>(context);

    if (provider.user != null && !_didPopulateFields) {
      _firstNameController.text = provider.user!.firstName;
      _lastNameController.text = provider.user!.lastName;
      _didPopulateFields = true;
    }

    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }
        final authUser = snapshot.data!;
        final photoUrl = provider.user?.photoUrl;
        final hasValidNetworkImage =
            photoUrl != null && photoUrl.startsWith('http');
        final ImageProvider? avatarImage = selectedImage != null
            ? FileImage(selectedImage!)
            : hasValidNetworkImage
                ? NetworkImage(photoUrl)
                : null;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Edit Account Information'),
          ),
          backgroundColor: const Color(0xFFD4D4D4),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.only(
                  left: 15,
                  top: 15,
                  right: 15,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: GestureDetector(
                        onTap: pickImageFromDevice,
                        child: Stack(
                          children: [
                            CircleAvatar(
                              radius: 90,
                              backgroundColor: const Color(0xFF12005F),
                              backgroundImage: avatarImage,
                              child: avatarImage == null
                                  ? const Icon(
                                      Icons.person,
                                      size: 70,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                            Positioned(
                              bottom: 4,
                              right: 4,
                              child: CircleAvatar(
                                radius: 20,
                                backgroundColor: const Color(0xFF12005F),
                                child: const Icon(
                                  Icons.camera_alt,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    Center(
                      child: GestureDetector(
                        onTap: pickImageFromDevice,
                        child: const Text(
                          'Edit Profile Image',
                          style: TextStyle(fontSize: 17),
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),
                    Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'First Name',
                            style: TextStyle(fontSize: 16),
                          ),
                          Card(
                            child: TextFormField(
                              controller: _firstNameController,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                contentPadding: EdgeInsets.only(left: 10),
                                border: InputBorder.none,
                                hintText: 'Enter first name',
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your first name';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(height: 15),
                          const Text(
                            'Last Name',
                            style: TextStyle(fontSize: 16),
                          ),
                          Card(
                            child: TextFormField(
                              controller: _lastNameController,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                contentPadding: EdgeInsets.only(left: 10),
                                border: InputBorder.none,
                                hintText: 'Enter last name',
                              ),
                            ),
                          ),
                          const SizedBox(height: 15),
                          const Text(
                            'Email',
                            style: TextStyle(fontSize: 16),
                          ),
                          Card(
                            child: TextFormField(
                              enabled: false,
                              decoration: InputDecoration(
                                contentPadding: const EdgeInsets.only(left: 10),
                                border: InputBorder.none,
                                labelText: maskEmail(authUser.email),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 5),
                    TextButton(
                      onPressed: () async {
                        final email = authUser.email;
                        if (email == null || email.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('No email associated with this account'),
                            ),
                          );
                          return;
                        }
                        try {
                          await FirebaseAuth.instance.sendPasswordResetEmail(
                            email: email,
                          );
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Password reset email sent'),
                            ),
                          );
                        } catch (e) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Failed to send reset email: $e'),
                            ),
                          );
                        }
                      },
                      child: const Text(
                        'Change Password',
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF12005F),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: ElevatedButton(
                        onPressed: provider.isLoading
                            ? null
                            : () async {
                                if (!_formKey.currentState!.validate()) return;

                                try {
                                  await provider.updateProfile(
                                    firstName: _firstNameController.text.trim(),
                                    lastName: _lastNameController.text.trim(),
                                    image: selectedImage,
                                  );

                                  if (!context.mounted) return;

                                  showDialog(
                                    context: context,
                                    builder: (dialogContext) {
                                      return AlertDialog(
                                        title: const Text('Update successful!'),
                                        content: const Text(
                                          'Changes saved successfully!',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () {
                                              Navigator.pop(dialogContext);
                                              Navigator.pop(context);
                                            },
                                            child: const Text('Ok'),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                } catch (e) {
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Failed to save changes: $e'),
                                    ),
                                  );
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF12005F),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 30,
                            vertical: 12,
                          ),
                        ),
                        child: provider.isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : const Text(
                                'Save',
                                style: TextStyle(fontSize: 18),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}