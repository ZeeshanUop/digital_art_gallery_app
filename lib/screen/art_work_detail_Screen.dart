import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:digital_art_gallery/screen/comment_screen.dart';
import 'package:digital_art_gallery/widget/like_button.dart';
import 'package:flutter/material.dart';

class ArtworkDetailScreen extends StatelessWidget {
  final String artworkId;
  final String imageUrl;
  final String artistId;
  final String artistName;
  final int likesCount;

  const ArtworkDetailScreen({
    super.key,
    required this.artworkId,
    required this.imageUrl,
    required this.artistId,
    required this.artistName,
    required this.likesCount,
  });

  // Optional: fetch more artwork details from Firestore if needed
  Future<Map<String, dynamic>?> fetchArtwork() async {
    final doc = await FirebaseFirestore.instance
        .collection("artworks")
        .doc(artworkId)
        .get();
    if (doc.exists) return doc.data();
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Artwork")),
      body: Column(
        children: [
          Expanded(
            child: Image.network(
              imageUrl,
              fit: BoxFit.cover,
              width: double.infinity,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Digital Artwork",
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text("By $artistName"),
                const SizedBox(height: 10),
                Row(
                  children: [
                    LikeButton(artworkId: artworkId, likesCount: likesCount),
                    IconButton(
                      icon: const Icon(Icons.comment),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                CommentsScreen(artworkId: artworkId),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
