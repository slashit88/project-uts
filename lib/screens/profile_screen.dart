import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../auth/auth_service.dart';
import '../widgets/custom_text_field.dart';

class ProfileScreen extends StatefulWidget {
  final String uid;
  const ProfileScreen({required this.uid});

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _nimController = TextEditingController();
  final _majorController = TextEditingController();
  final _phoneController = TextEditingController();
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  void _loadProfile() async {
    DocumentSnapshot snap = await FirebaseFirestore.instance
        .collection('profiles')
        .doc(widget.uid)
        .get();
    if (snap.exists) {
      setState(() {
        _nameController.text = snap['name'] ?? '';
        _nimController.text = snap['nim'] ?? '';
        _majorController.text = snap['major'] ?? '';
        _phoneController.text = snap['phone'] ?? '';
        _isEditing = true;
      });
    }
  }

  void _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      if (_isEditing) {
        await _authService.updateProfile(widget.uid, {
          'name': _nameController.text.trim(),
          'nim': _nimController.text.trim(),
          'major': _majorController.text.trim(),
          'phone': _phoneController.text.trim(),
        });
      } else {
        await _authService.saveProfile(
          widget.uid,
          _nameController.text.trim(),
          _nimController.text.trim(),
          _majorController.text.trim(),
          _phoneController.text.trim(),
        );
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Profil berhasil diperbarui!'
                : 'Profil berhasil disimpan!',
          ),
          backgroundColor: Colors.deepPurple,
          duration: Duration(seconds: 2),
        ),
      );

      if (!_isEditing) {
        setState(() => _isEditing = true);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Terjadi kesalahan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.deepPurpleAccent, Colors.purple],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            elevation: 8,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Data Profil',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                    const SizedBox(height: 20),
                    CustomTextField(
                      controller: _nameController,
                      hintText: 'Nama Lengkap',
                      validator: (value) =>
                          value!.trim().isEmpty ? 'Nama wajib diisi' : null,
                      enabled: !_isLoading,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _nimController,
                      hintText: 'NIM',
                      validator: (value) =>
                          value!.trim().isEmpty ? 'NIM wajib diisi' : null,
                      enabled: !_isLoading,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _majorController,
                      hintText: 'Program Studi',
                      validator: (value) => value!.trim().isEmpty
                          ? 'Program studi wajib diisi'
                          : null,
                      enabled: !_isLoading,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _phoneController,
                      hintText: 'No. HP',
                      enabled: !_isLoading,
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      child: _isLoading
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: Colors.deepPurple,
                              ),
                            )
                          : ElevatedButton(
                              onPressed: _saveProfile,
                              child: Text(
                                _isEditing ? 'Update Profil' : 'Simpan Profil',
                                style: const TextStyle(fontSize: 16),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.deepPurple,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                    ),
                    if (_isEditing) ...[
                      const SizedBox(height: 20),
                      Center(
                        child: TextButton(
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text('Konfirmasi'),
                                content: const Text(
                                  'Hapus akun dan semua data?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: Navigator.of(context).pop,
                                    child: const Text('Batal'),
                                  ),
                                  TextButton(
                                    onPressed: () async {
                                      Navigator.of(context).pop();
                                      await _authService.deleteAccount(
                                        widget.uid,
                                      );
                                      // Pastikan ada route '/auth', atau ganti dengan pushReplacement ke AuthScreen
                                      Navigator.of(
                                        context,
                                      ).pushNamedAndRemoveUntil(
                                        '/auth',
                                        (route) => false,
                                      );
                                    },
                                    child: const Text(
                                      'Hapus',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                          child: const Text(
                            'Hapus Akun',
                            style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
