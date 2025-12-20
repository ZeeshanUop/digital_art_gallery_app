import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LikeButton extends StatefulWidget {
  final String artworkId;
  final int likesCount;

  const LikeButton({
    super.key,
    required this.artworkId,
    required this.likesCount,
  });

  @override
  State<LikeButton> createState() => _LikeButtonState();
}

class _LikeButtonState extends State<LikeButton> {
  bool liked = false;
  final uid = FirebaseAuth.instance.currentUser!.uid;

  @override
  void initState() {
    super.initState();
    checkLike();
  }

  Future<void> checkLike() async {
    final doc = await FirebaseFirestore.instance
        .collection("likes")
        .doc("${widget.artworkId}_$uid")
        .get();

    setState(() => liked = doc.exists);
  }

  Future<void> toggleLike() async {
    final likeRef = FirebaseFirestore.instance
        .collection("likes")
        .doc("${widget.artworkId}_$uid");

    final artworkRef = FirebaseFirestore.instance
        .collection("artworks")
        .doc(widget.artworkId);

    if (liked) {
      await likeRef.delete();
      await artworkRef.update({"likesCount": FieldValue.increment(-1)});
    } else {
      await likeRef.set({"userId": uid});
      await artworkRef.update({"likesCount": FieldValue.increment(1)});
    }

    setState(() => liked = !liked);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          icon: Icon(
            liked ? Icons.favorite : Icons.favorite_border,
            color: liked ? Colors.red : Colors.white,
          ),
          onPressed: toggleLike,
        ),
        Text("${widget.likesCount}"),
      ],
    );
  }
}
