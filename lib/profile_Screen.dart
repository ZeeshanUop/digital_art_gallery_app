import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:digital_art_gallery/screen/auth/login_Screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<Map<String, dynamic>> fetchUserData() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .get();
    if (doc.exists) return doc.data()!;
    return {"name": "Unknown", "followersCount": 0, "followingCount": 0};
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        actions: [
          IconButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: fetchUserData(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final userData = snapshot.data!;
          final artistName = userData["name"] ?? "Unknown";
          final followersCount = userData["followersCount"] ?? 0;
          final followingCount = userData["followingCount"] ?? 0;

          return Column(
            children: [
              const SizedBox(height: 20),
              const CircleAvatar(radius: 40),
              const SizedBox(height: 8),
              Text(
                artistName,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              // Follow button should not appear on own profile
              // FollowButton(artistId: uid), // ❌ not needed
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Followers: $followersCount"),
                  const SizedBox(width: 20),
                  Text("Following: $followingCount"),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
