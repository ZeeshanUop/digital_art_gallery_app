import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  File? image;
  final titleC = TextEditingController();
  final descC = TextEditingController();

  Future<void> pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => image = File(picked.path));
    }
  }

  Future<void> uploadArtwork() async {
    if (image == null) return;

    final uid = FirebaseAuth.instance.currentUser!.uid;

    // Upload image
    final ref = FirebaseStorage.instance.ref(
      "artworks/${DateTime.now().millisecondsSinceEpoch}.jpg",
    );

    await ref.putFile(image!);
    final imageUrl = await ref.getDownloadURL();

    // Save to Firestore
    await FirebaseFirestore.instance.collection("artworks").add({
      "title": titleC.text,
      "description": descC.text,
      "imageUrl": imageUrl,
      "artistId": uid,
      "createdAt": FieldValue.serverTimestamp(),
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Uploaded Successfully")));

    setState(() {
      image = null;
      titleC.clear();
      descC.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Upload Artwork")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: pickImage,
              child: Container(
                height: 200,
                color: Colors.grey[800],
                child: image == null
                    ? const Center(child: Text("Tap to select image"))
                    : Image.file(image!, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 12),
            TextField(controller: titleC, decoration: _input("Title")),
            const SizedBox(height: 8),
            TextField(controller: descC, decoration: _input("Description")),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: uploadArtwork,
              child: const Text("Upload"),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _input(String t) =>
      InputDecoration(labelText: t, border: OutlineInputBorder());
}
