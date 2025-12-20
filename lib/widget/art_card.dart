import 'package:digital_art_gallery/screen/art_work_detail_Screen.dart';
import 'package:flutter/material.dart';

class ArtworkCard extends StatelessWidget {
  final String artworkId;
  final String imageUrl;
  final String title;
  final String artistId;
  final String artistName;
  final int likesCount;

  const ArtworkCard({
    super.key,
    required this.artworkId,
    required this.imageUrl,
    required this.title,
    required this.artistId,
    required this.artistName,
    required this.likesCount,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ArtworkDetailScreen(
              artworkId: artworkId,
              imageUrl: imageUrl,
              artistId: artistId,
              artistName: artistName,
              likesCount: likesCount,
            ),
          ),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            Positioned.fill(child: Image.network(imageUrl, fit: BoxFit.cover)),

            // 🔥 FIXED HERE
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.all(8),
                color: Colors.black54,
                child: Text(
                  title,
                  style: const TextStyle(color: Colors.white),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
