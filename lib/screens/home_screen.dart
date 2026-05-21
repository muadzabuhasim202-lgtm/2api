import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/place_data.dart';
import '../services/wikipedia_service.dart';
import '../services/unsplash_service.dart';
import '../config/api_config.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/image_card.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _wikipediaService = WikipediaService();
  final _unsplashService = UnsplashService();

  PlaceData? _currentResult;
  bool _isLoading = false;
  String? _errorMessage;
  bool _hasSearched = false;
  bool _isDark = false;

  final _suggestions = [
    'France',
    'Japan',
    'Egypt',
    'Great Wall of China',
    'Machu Picchu',
    'Taj Mahal',
    'Brazil',
    'Australia',
  ];

  @override
  Widget build(BuildContext context) {
    _isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _isDark
                ? [
                    const Color(0xFF0A0E27),
                    const Color(0xFF12122A),
                    const Color(0xFF1A1A2E),
                  ]
                : [
                    const Color(0xFFE3F2FD),
                    const Color(0xFFF3E5F5),
                    Colors.white,
                  ],
            stops: const [0.0, 0.3, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              _buildSearchSection(),
              Expanded(child: _buildBody()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.public_rounded,
              size: 28, color: Color(0xFF1565C0)),
          const SizedBox(width: 10),
          const Text(
            'EduAtlas',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1565C0),
              letterSpacing: 1,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: Icon(
              _isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: _isDark ? Colors.amber : Colors.black54,
            ),
            onPressed: () {
              setState(() {
                _isDark = !_isDark;
              });
            },
            tooltip: 'Toggle theme',
          ),
        ],
      ),
    );
  }

  Widget _buildSearchSection() {
    return SearchBarWidget(
      onSearch: _performSearch,
    );
  }

  Future<void> _performSearch(String query) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _hasSearched = true;
      _currentResult = null;
    });

    try {
      final results = await Future.wait([
        _wikipediaService.fetchSummary(query),
        _unsplashService.searchPhotos(query),
      ]);

      final wikiData = results[0] as PlaceData?;
      final unsplashImages = results[1] as List<String>;

      if (wikiData != null) {
        if (!ApiConfig.hasUnsplashKey && context.mounted) {
          _showApiKeyWarning();
        }

        setState(() {
          _currentResult = PlaceData(
            query: query,
            title: wikiData.title,
            description: wikiData.description,
            thumbnailUrl: wikiData.thumbnailUrl,
            wikipediaUrl: wikiData.wikipediaUrl,
            imageUrls: unsplashImages,
          );
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'No results found. Try a different search term.';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Something went wrong. Please try again.';
        _isLoading = false;
      });
    }
  }

  void _showApiKeyWarning() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.info_outline, color: Colors.white, size: 20),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Set UNSPLASH_ACCESS_KEY in .env to load images',
                style: TextStyle(fontSize: 14),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFFE65100),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  Widget _buildBody() {
    if (!_hasSearched) {
      return _buildInitialState();
    }

    if (_isLoading) {
      return _buildLoadingState();
    }

    if (_errorMessage != null) {
      return _buildErrorState();
    }

    if (_currentResult == null) {
      return _buildEmptyState();
    }

    return _buildResults();
  }

  Widget _buildInitialState() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Text(
            'Explore the World',
            style: TextStyle(
              fontSize: 14,
              color: _isDark ? Colors.white38 : Colors.black38,
              letterSpacing: 1,
            ),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: _suggestions.length,
            itemBuilder: (context, index) {
              return _buildSuggestionCard(_suggestions[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSuggestionCard(String place) {
    final colors = [
      const Color(0xFF1565C0),
      const Color(0xFF7B1FA2),
      const Color(0xFF00897B),
      const Color(0xFFE65100),
      const Color(0xFFC62828),
      const Color(0xFF283593),
      const Color(0xFF2E7D32),
      const Color(0xFF6A1B9A),
    ];

    final index = _suggestions.indexOf(place);
    final color = colors[index % colors.length];

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _performSearch(place),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color,
                color.withValues(alpha: 0.7),
              ],
            ),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _getIconForPlace(place),
                    color: Colors.white.withValues(alpha: 0.9),
                    size: 36,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    place,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  IconData _getIconForPlace(String place) {
    switch (place) {
      case 'France':
      case 'Japan':
      case 'Brazil':
      case 'Australia':
        return Icons.flag_rounded;
      case 'Egypt':
        return Icons.museum_rounded;
      case 'Great Wall of China':
        return Icons.architecture_rounded;
      case 'Machu Picchu':
        return Icons.terrain_rounded;
      case 'Taj Mahal':
        return Icons.account_balance_rounded;
      default:
        return Icons.public_rounded;
    }
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 60,
            height: 60,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: const Color(0xFF1565C0).withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Discovering...',
            style: TextStyle(
              fontSize: 16,
              color: _isDark ? Colors.white60 : Colors.black54,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded,
                size: 64,
                color: _isDark ? Colors.white24 : Colors.black26),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: _isDark ? Colors.white60 : Colors.black54,
              ),
            ),
            const SizedBox(height: 24),
            TextButton.icon(
              onPressed: () => _performSearch(
                  _currentResult?.query ?? ''),
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off_rounded,
              size: 64,
              color: _isDark ? Colors.white24 : Colors.black26),
          const SizedBox(height: 16),
          Text(
            'No results found',
            style: TextStyle(
              fontSize: 18,
              color: _isDark ? Colors.white60 : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResults() {
    final result = _currentResult!;
    final displayImage = result.imageUrls.isNotEmpty
        ? result.imageUrls.first
        : result.thumbnailUrl;

    return RefreshIndicator(
      onRefresh: () => _performSearch(result.query),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          ImageCard(
            imageUrl: displayImage,
            title: result.title,
            subtitle: result.description.length > 120
                ? '${result.description.substring(0, 117)}...'
                : result.description,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailScreen(place: result),
                ),
              );
            },
          ),
          if (result.imageUrls.length > 1) ...[
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Text(
                'More Photos',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: result.imageUrls.length - 1,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CachedNetworkImage(
                      imageUrl: result.imageUrls[index + 1],
                      width: 150,
                      height: 100,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => Container(
                        width: 150,
                        height: 100,
                        color: Colors.grey.withValues(alpha: 0.3),
                        child: const Center(
                          child:
                              CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                      errorWidget: (_, _, _) => Container(
                        width: 150,
                        height: 100,
                        color: Colors.grey.withValues(alpha: 0.3),
                        child: const Icon(Icons.broken_image,
                            size: 24, color: Colors.grey),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
          if (result.wikipediaUrl != null) ...[
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.open_in_new, size: 16),
                label: const Text('Read more on Wikipedia'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF1565C0),
                  side: const BorderSide(color: Color(0xFF1565C0)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
