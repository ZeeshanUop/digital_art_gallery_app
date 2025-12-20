import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CommentsScreen extends StatefulWidget {
  final String artworkId;

  const CommentsScreen({super.key, required this.artworkId});

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  final commentC = TextEditingController();
  final uid = FirebaseAuth.instance.currentUser!.uid;

  Future<void> postComment() async {
    if (commentC.text.isEmpty) return;

    await FirebaseFirestore.instance
        .collection("comments")
        .doc(widget.artworkId)
        .collection("items")
        .add({
          "text": commentC.text.trim(),
          "userId": uid,
          "createdAt": FieldValue.serverTimestamp(),
        });

    commentC.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Comments")),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("comments")
                  .doc(widget.artworkId)
                  .collection("items")
                  .orderBy("createdAt", descending: true)
                  .snapshots(),
              builder: (_, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                return ListView(
                  children: snapshot.data!.docs.map((doc) {
                    return ListTile(title: Text(doc["text"]));
                  }).toList(),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: commentC,
                    decoration: const InputDecoration(
                      hintText: "Write a comment...",
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: postComment,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
