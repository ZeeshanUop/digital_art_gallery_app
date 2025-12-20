import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FollowButton extends StatefulWidget {
  final String artistId;

  const FollowButton({super.key, required this.artistId});

  @override
  State<FollowButton> createState() => _FollowButtonState();
}

class _FollowButtonState extends State<FollowButton> {
  final String uid = FirebaseAuth.instance.currentUser!.uid;
  bool isFollowing = false;

  @override
  void initState() {
    super.initState();
    checkFollow();
  }

  Future<void> checkFollow() async {
    final doc = await FirebaseFirestore.instance
        .collection("followers")
        .doc(widget.artistId)
        .collection("items")
        .doc(uid)
        .get();

    setState(() => isFollowing = doc.exists);
  }

  Future<void> toggleFollow() async {
    final followerRef = FirebaseFirestore.instance
        .collection("followers")
        .doc(widget.artistId)
        .collection("items")
        .doc(uid);

    final followingRef = FirebaseFirestore.instance
        .collection("following")
        .doc(uid)
        .collection("items")
        .doc(widget.artistId);

    final artistUserRef = FirebaseFirestore.instance
        .collection("users")
        .doc(widget.artistId);

    final myUserRef = FirebaseFirestore.instance.collection("users").doc(uid);

    if (isFollowing) {
      // Unfollow
      await followerRef.delete();
      await followingRef.delete();
      await artistUserRef.update({"followersCount": FieldValue.increment(-1)});
      await myUserRef.update({"followingCount": FieldValue.increment(-1)});
    } else {
      // Follow
      await followerRef.set({"followedAt": FieldValue.serverTimestamp()});
      await followingRef.set({"followedAt": FieldValue.serverTimestamp()});
      await artistUserRef.update({"followersCount": FieldValue.increment(1)});
      await myUserRef.update({"followingCount": FieldValue.increment(1)});
    }

    setState(() => isFollowing = !isFollowing);
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: toggleFollow,
      style: ElevatedButton.styleFrom(
        backgroundColor: isFollowing ? Colors.grey : Colors.blue,
      ),
      child: Text(isFollowing ? "Following" : "Follow"),
    );
  }
}
