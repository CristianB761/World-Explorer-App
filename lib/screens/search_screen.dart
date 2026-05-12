import 'package:flutter/material.dart';
import '../services/countries_service.dart';
import '../services/history_service.dart';
import 'detail_screen.dart';
import 'favorites_screen.dart';
import 'settings_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final CountriesService _countriesService = CountriesService();
  final HistoryService _historyService = HistoryService();
  List<String> _history = [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _showRetryButton = false;
  String? _lastFailedQuery;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final history = await _historyService.getHistory();
    setState(() {
      _history = history;
    });
  }

  Future<void> _search({String? searchQuery}) async {
    final query = (searchQuery ?? _controller.text).trim();
    if (query.isEmpty) {
      setState(() {
        _errorMessage = 'Por favor escribe un nombre de país.';
        _showRetryButton = false;
        _lastFailedQuery = null;
        _isLoading = false;
      });
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _showRetryButton = false;
      _lastFailedQuery = query;
    });

    try {
      final country = await _countriesService.searchCountryByName(query);
      if (!mounted) return;

      await _historyService.addToHistory(query);
      await _loadHistory();

      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DetailScreen(country: country)),
      );
    } catch (e) {
      if (!mounted) return;
      final errorMsg = e.toString();
      bool retry = false;
      String userMessage = '';

      if (errorMsg.contains('Sin conexión a Internet') ||
          errorMsg.contains('timeout') ||
          errorMsg.contains('TimeOut') ||
          errorMsg.contains('tardado demasiado')) {
        retry = true;
        userMessage = 'Sin conexión a Internet o tiempo de espera agotado. Verifica tu red.';
      } else if (errorMsg.contains('No se encontró el país')) {
        retry = false;
        userMessage = 'No se encontró el país "$query". Verifica el nombre en inglés.';
      } else if (errorMsg.contains('formato inválido') ||
                 errorMsg.contains('inesperado') ||
                 errorMsg.contains('malformada')) {
        retry = false;
        userMessage = 'Error del servidor. Inténtalo más tarde.';
      } else {
        retry = false;
        userMessage = errorMsg;
      }

      setState(() {
        _errorMessage = userMessage;
        _showRetryButton = retry;
        _isLoading = false;
      });
    } finally {
      if (mounted && _isLoading) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _retryLastSearch() async {
    if (_lastFailedQuery != null && _lastFailedQuery!.isNotEmpty) {
      await _search(searchQuery: _lastFailedQuery);
    }
  }

  Future<void> _clearHistory() async {
    await _historyService.clearHistory();
    await _loadHistory();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF0d0d0d) : const Color(0xFFfffafa),
      appBar: AppBar(
        backgroundColor: const Color(0xFF4169e1),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: Color(0xFFfffafa)),
            onPressed: () => Scaffold.of(context).openDrawer(),
            tooltip: '',
          ),
        ),
        title: const Text(
          'Guía del Mundo',
          style: TextStyle(
            color: Color(0xFFfffafa),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      drawer: Drawer(
        backgroundColor: isDarkMode ? const Color(0xFF121212) : const Color(0xFFf5f5f5),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF4169e1)),
              child: Text(
                'Menú',
                style: TextStyle(
                  color: Color(0xFFfffafa),
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ListTile(
              leading: Icon(
                Icons.favorite,
                color: isDarkMode ? const Color(0xFFfffafa) : const Color(0xFF0d0d0d),
              ),
              title: Text(
                'Favoritos',
                style: TextStyle(
                  color: isDarkMode ? const Color(0xFFfffafa) : const Color(0xFF0d0d0d),
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FavoritesScreen()),
                );
              },
            ),
            ListTile(
              leading: Icon(
                Icons.settings,
                color: isDarkMode ? const Color(0xFFfffafa) : const Color(0xFF0d0d0d),
              ),
              title: Text(
                'Ajustes',
                style: TextStyle(
                  color: isDarkMode ? const Color(0xFFfffafa) : const Color(0xFF0d0d0d),
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.public,
                  size: 72,
                  color: isDarkMode ? const Color(0xFFfffafa) : const Color(0xFF0d0d0d),
                ),
                const SizedBox(height: 16),
                Text(
                  'Busca un país',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: isDarkMode ? const Color(0xFFfffafa) : const Color(0xFF0d0d0d),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Escribe el nombre en inglés. Ejemplos: Spain, France, Japan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: isDarkMode ? const Color(0xFFfffafa) : const Color(0xFF0d0d0d)),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _controller,
                  enabled: !_isLoading,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _search(),
                  style: TextStyle(color: isDarkMode ? const Color(0xFFfffafa) : const Color(0xFF0d0d0d)),
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderSide: const BorderSide(color: Color(0xFF696969)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: Color(0xFF696969)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: Color(0xFF696969)),
                    ),
                    labelText: 'Nombre del país',
                    labelStyle: TextStyle(color: isDarkMode ? const Color(0xFFfffafa) : const Color(0xFF0d0d0d)),
                    prefixIcon: Icon(Icons.search, color: isDarkMode ? const Color(0xFFfffafa) : const Color(0xFF0d0d0d)),
                    filled: true,
                    fillColor: isDarkMode ? const Color(0xFF121212) : const Color(0xFFf5f5f5),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : () => _search(),
                  icon: const Icon(Icons.travel_explore, color: Color(0xFFfffafa)),
                  label: const Text(
                    'Buscar',
                    style: TextStyle(color: Color(0xFFfffafa)),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4169e1),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 110,
                  child: _errorMessage != null && !_isLoading
                      ? Card(
                          color: const Color(0xFFb22222),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.error, color: Color(0xFFfffafa)),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        _errorMessage!,
                                        style: const TextStyle(color: Color(0xFFfffafa)),
                                      ),
                                    ),
                                  ],
                                ),
                                if (_showRetryButton) ...[
                                  const SizedBox(height: 12),
                                  ElevatedButton(
                                    onPressed: _retryLastSearch,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF4169e1),
                                    ),
                                    child: const Text(
                                      'Reintentar',
                                      style: TextStyle(color: Color(0xFFfffafa)),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                if (_history.isNotEmpty) ...[
                  const Divider(color: Color(0xFF696969)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Búsquedas recientes',
                        style: TextStyle(
                          color: isDarkMode ? const Color(0xFFfffafa) : const Color(0xFF0d0d0d),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: _clearHistory,
                        child: const Text(
                          'Borrar Todo',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _history.map((item) {
                      return ActionChip(
                        label: Text(
                          item,
                          style: TextStyle(color: isDarkMode ? const Color(0xFFfffafa) : const Color(0xFF0d0d0d)),
                        ),
                        backgroundColor: isDarkMode ? const Color(0xFF2c2c2c) : const Color(0xFFd3d3d3),
                        onPressed: () => _search(searchQuery: item),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                ],
              ],
            ),
          ),
          if (_isLoading)
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: LinearProgressIndicator(
                backgroundColor: Colors.transparent,
                color: Color(0xFF696969),
              ),
            ),
        ],
      ),
    );
  }
}