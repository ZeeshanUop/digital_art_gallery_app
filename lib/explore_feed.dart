import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:digital_art_gallery/widget/art_card.dart';
import 'package:flutter/material.dart';

class ExploreFeed extends StatefulWidget {
  const ExploreFeed({super.key});

  @override
  State<ExploreFeed> createState() => _ExploreFeedState();
}

class _ExploreFeedState extends State<ExploreFeed> {
  Map<String, String> artistNames = {};

  Future<void> fetchAllArtists() async {
    final snapshot = await FirebaseFirestore.instance.collection("users").get();
    final Map<String, String> temp = {};
    for (var doc in snapshot.docs) {
      temp[doc.id] = doc["name"] ?? "Unknown Artist";
    }
    setState(() => artistNames = temp);
  }

  @override
  void initState() {
    super.initState();
    fetchAllArtists();
  }

  @override
  Widget build(BuildContext context) {
    if (artistNames.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("artworks")
          .orderBy("createdAt", descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data!.docs;

        return GridView.builder(
          padding: const EdgeInsets.all(10),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: docs.length,
          itemBuilder: (_, i) {
            final data = docs[i].data() as Map<String, dynamic>;

            return ArtworkCard(
              artworkId: docs[i].id,
              imageUrl: data["imageUrl"],
              title: data["title"],
              artistId: data["artistId"],
              artistName: artistNames[data["artistId"]] ?? "Unknown",
              likesCount: data["likesCount"] ?? 0,
            );
          },
        );
      },
    );
  }
}
