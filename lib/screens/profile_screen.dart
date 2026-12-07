import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import '../widgets/profile_info_item.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isSignedIn = false;
  String fullName = '';
  String userName = '';
  int favoriteCandiCount = 0;
  String _imageFile = '';
  final picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future _loadUserData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool signedIn = prefs.getBool('isSignedIn') ?? false;
    final String imagePath = prefs.getString('profile_image_path') ?? '';

    if (signedIn) {
      final encryptedName = prefs.getString('fulname') ?? '';
      final encryptedUsername = prefs.getString('username') ?? '';
      final keyString = prefs.getString('key') ?? '';
      final ivString = prefs.getString('iv') ?? '';

      String decryptedName = '';
      String decryptedUsername = '';

      if (keyString.isNotEmpty && ivString.isNotEmpty) {
        final key = encrypt.Key.fromBase64(keyString);
        final iv = encrypt.IV.fromBase64(ivString);
        final encrypter = encrypt.Encrypter(encrypt.AES(key));

        if (encryptedName.isNotEmpty) {
          decryptedName = encrypter.decrypt64(encryptedName, iv: iv);
        }
        if (encryptedUsername.isNotEmpty) {
          decryptedUsername = encrypter.decrypt64(encryptedUsername, iv: iv);
        }
      }

      setState(() {
        isSignedIn = true;
        fullName = decryptedName;
        userName = decryptedUsername;
        _imageFile = imagePath;
      });
    } else {
      setState(() {
        isSignedIn = false;
        fullName = '';
        userName = '';
        _imageFile = imagePath;
      });
    }
  }

  Future _getImage(ImageSource source) async {
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_image_path', pickedFile.path);
      setState(() {
        _imageFile = pickedFile.path;
      });
    }
  }

  void _showPicker() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text(
                'Image Source',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.of(context).pop();
                _getImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Camera'),
              onTap: () {
                Navigator.of(context).pop();
                _getImage(ImageSource.camera);
              },
            ),
          ],
        );
      },
    );
  }

  void signIn() {
    Navigator.pushNamed(context, '/signin');
  }

  void signOut() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSignedIn', false);
    await prefs.setString('fulname', '');
    await prefs.setString('username', '');
    await prefs.setString('password', '');

    setState(() {
      isSignedIn = false;
      fullName = '';
      userName = '';
    });
  }

  void editFullName() {
    final TextEditingController editController =
        TextEditingController(text: fullName);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Ubah Nama Lengkap'),
          content: TextField(
            controller: editController,
            decoration: const InputDecoration(hintText: 'Nama Lengkap Baru'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final newName = editController.text.trim();
                if (newName.isNotEmpty) {
                  final prefs = await SharedPreferences.getInstance();
                  final keyString = prefs.getString('key') ?? '';
                  final ivString = prefs.getString('iv') ?? '';
                  if (keyString.isNotEmpty && ivString.isNotEmpty) {
                    final key = encrypt.Key.fromBase64(keyString);
                    final iv = encrypt.IV.fromBase64(ivString);
                    final encrypter = encrypt.Encrypter(encrypt.AES(key));
                    final encryptedName = encrypter.encrypt(newName, iv: iv);
                    await prefs.setString('fulname', encryptedName.base64);
                  }
                  setState(() {
                    fullName = newName;
                  });
                }
                if (!context.mounted) return;
                Navigator.pop(context);
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Stack(
          children: [
            Container(
              height: 200,
              width: double.infinity,
              color: Colors.deepPurple,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 150),
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.deepPurple,
                                width: 2,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: CircleAvatar(
                              radius: 50,
                              backgroundImage: _imageFile.isNotEmpty
                                  ? FileImage(File(_imageFile)) as ImageProvider
                                  : const AssetImage(
                                      'images/placeholder_image.png',
                                    ),
                            ),
                          ),
                          if (isSignedIn)
                            IconButton(
                              onPressed: _showPicker,
                              icon: Icon(
                                Icons.camera_alt,
                                color: Colors.deepPurple[50],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Divider(color: Colors.deepPurple[100]),
                  const SizedBox(height: 4),
                  ProfileInfoItem(
                    icon: Icons.lock,
                    label: 'Pengguna',
                    value: userName,
                    iconColor: Colors.amber,
                  ),
                  const SizedBox(height: 4),
                  Divider(color: Colors.deepPurple[100]),
                  const SizedBox(height: 4),
                  ProfileInfoItem(
                    icon: Icons.person,
                    label: 'Nama',
                    value: fullName,
                    showEditIcon: isSignedIn,
                    onEditPressed: editFullName,
                    iconColor: Colors.blue,
                  ),
                  const SizedBox(height: 4),
                  Divider(color: Colors.deepPurple[100]),
                  const SizedBox(height: 4),
                  ProfileInfoItem(
                    icon: Icons.favorite,
                    label: 'Favorit',
                    value: favoriteCandiCount > 0 ? '$favoriteCandiCount' : '',
                    iconColor: Colors.red,
                  ),
                  const SizedBox(height: 4),
                  Divider(color: Colors.deepPurple[100]),
                  const SizedBox(height: 20),
                  isSignedIn
                      ? TextButton(
                          onPressed: signOut,
                          child: const Text('Sign Out'),
                        )
                      : TextButton(
                          onPressed: signIn,
                          child: const Text('Sign In'),
                        ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}