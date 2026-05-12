import 'package:flutter/material.dart';
import '../services/favorites_service.dart';
import '../services/countries_service.dart';
import 'detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final FavoritesService _favoritesService = FavoritesService();
  final CountriesService _countriesService = CountriesService();
  List<String> _favorites = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final list = await _favoritesService.getFavorites();
      setState(() {
        _favorites = list;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _openCountry(String countryName) async {
    try {
      final country = await _countriesService.searchCountryByName(countryName);
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DetailScreen(country: country)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar el país: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF0d0d0d) : const Color(0xFFfffafa),
      appBar: AppBar(
        backgroundColor: const Color(0xFF4169e1),
        title: const Text(
          'Países favoritos',
          style: TextStyle(
            color: Color(0xFFfffafa),
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFfffafa)),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: '',
        ),
        iconTheme: const IconThemeData(color: Color(0xFFfffafa)),
      ),
      body: Stack(
        children: [
          if (_isLoading)
            Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  isDarkMode ? const Color(0xFF696969) : const Color(0xFFfffafa),
                ),
              ),
            )
          else if (_errorMessage != null)
            Center(
              child: Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            )
          else if (_favorites.isEmpty)
            Center(
              child: Text(
                'No tienes países favoritos aún.',
                style: TextStyle(
                  color: isDarkMode ? const Color(0xFFfffafa) : const Color(0xFF0d0d0d),
                ),
              ),
            )
          else
            ListView.builder(
              itemCount: _favorites.length,
              itemBuilder: (context, index) {
                final name = _favorites[index];
                return Card(
                  color: isDarkMode ? const Color(0xFF1e1e1e) : const Color(0xFFdcdcdc),
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    leading: Icon(
                      Icons.favorite,
                      color: isDarkMode ? const Color(0xFFfffafa) : const Color(0xFF0d0d0d),
                    ),
                    title: Text(
                      name,
                      style: TextStyle(
                        color: isDarkMode ? const Color(0xFFfffafa) : const Color(0xFF0d0d0d),
                      ),
                    ),
                    trailing: IconButton(
                      icon: Icon(
                        Icons.delete,
                        color: isDarkMode ? const Color(0xFFb22222) : const Color(0xFFb22222),
                      ),
                      onPressed: () async {
                        await _favoritesService.removeFavorite(name);
                        _loadFavorites();
                      },
                    ),
                    onTap: () => _openCountry(name),
                  ),
                );
              },
            ),
          if (_isLoading)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: LinearProgressIndicator(
                backgroundColor: Colors.transparent,
                color: isDarkMode ? const Color(0xFF696969) : const Color(0xFFfffafa),
              ),
            ),
        ],
      ),
    );
  }
}