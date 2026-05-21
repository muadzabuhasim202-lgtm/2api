import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/place_data.dart';

class DetailScreen extends StatelessWidget {
  final PlaceData place;

  const DetailScreen({super.key, required this.place});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(context),
          SliverToBoxAdapter(child: _buildContent(context)),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    final displayImage = place.imageUrls.isNotEmpty
        ? place.imageUrls.first
        : place.thumbnailUrl;

    return SliverAppBar(
      expandedHeight: 320,
      pinned: true,
      stretch: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      flexibleSpace: FlexibleSpaceBar(
        background: displayImage != null
            ? CachedNetworkImage(
                imageUrl: displayImage,
                fit: BoxFit.cover,
                placeholder: (_, _) => Container(
                  color: Colors.grey.withValues(alpha: 0.3),
                  child: const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
                errorWidget: (_, _, _) => Container(
                  color: Colors.grey.withValues(alpha: 0.3),
                  child: const Icon(Icons.broken_image,
                      size: 64, color: Colors.grey),
                ),
              )
            : Container(
                color: Colors.grey.withValues(alpha: 0.3),
                child: const Icon(Icons.image_outlined,
                    size: 64, color: Colors.grey),
              ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
            child: Text(
              place.title,
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                height: 1.2,
              ),
            ),
          ),
          if (place.hasWikipediaData && place.thumbnailUrl != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Icon(Icons.check_circle,
                      size: 16,
                      color: Colors.green.withValues(alpha: 0.8)),
                  const SizedBox(width: 6),
                  Text(
                    'Wikipedia verified',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.green.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              place.description,
              style: TextStyle(
                fontSize: 16,
                height: 1.7,
                color: isDark ? Colors.white70 : Colors.black87,
              ),
            ),
          ),
          if (place.imageUrls.length > 1) ...[
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'More Images',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 140,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: place.imageUrls.length - 1,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: CachedNetworkImage(
                      imageUrl: place.imageUrls[index + 1],
                      width: 200,
                      height: 140,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => Container(
                        width: 200,
                        height: 140,
                        color: Colors.grey.withValues(alpha: 0.3),
                        child: const Center(
                          child:
                              CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                      errorWidget: (_, _, _) => Container(
                        width: 200,
                        height: 140,
                        color: Colors.grey.withValues(alpha: 0.3),
                        child: const Icon(Icons.broken_image,
                            size: 32, color: Colors.grey),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
          if (place.wikipediaUrl != null) ...[
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: const Text('Open in Wikipedia'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF1565C0),
                    side: const BorderSide(color: Color(0xFF1565C0)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
