import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/country.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';
import '../services/favorites_service.dart';
import '../services/settings_manager.dart';

class DetailScreen extends StatefulWidget {
  final Country country;
  const DetailScreen({super.key, required this.country});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Future<Weather> _weatherFuture;
  late Future<List<DailyForecast>> _forecastFuture;
  final FavoritesService _favoritesService = FavoritesService();
  late Future<bool> _isFavoriteFuture;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _refreshWeatherAndForecast();
    _isFavoriteFuture = _favoritesService.isFavorite(widget.country.commonName);
  }

  void _refreshWeatherAndForecast() {
    setState(() {
      _isLoading = true;
    });
    final weatherService = WeatherService();
    _weatherFuture = weatherService.getCurrentWeather(
      latitude: widget.country.latitude,
      longitude: widget.country.longitude,
    );
    _forecastFuture = weatherService.getDailyForecast(
      latitude: widget.country.latitude,
      longitude: widget.country.longitude,
    );
    Future.wait([_weatherFuture, _forecastFuture]).then((_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }).catchError((_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    });
  }

  void _toggleFavorite() async {
    final isFav = await _favoritesService.isFavorite(widget.country.commonName);
    if (isFav) {
      await _favoritesService.removeFavorite(widget.country.commonName);
    } else {
      await _favoritesService.addFavorite(widget.country.commonName);
    }
    setState(() {
      _isFavoriteFuture = _favoritesService.isFavorite(widget.country.commonName);
    });
  }

  String _formatDate(String dateString) {
    final date = DateTime.parse(dateString);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);
    
    if (dateOnly == today) {
      return 'Hoy';
    }
    if (dateOnly == tomorrow) {
      return 'Mañana';
    }
    
    const weekdays = ['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'];
    return weekdays[date.weekday - 1];
  }

  double _convertTemperature(double celsius, bool isCelsius) {
    if (isCelsius) return celsius;
    return (celsius * 9 / 5) + 32;
  }

  String _formatTemperature(double celsius, bool isCelsius) {
    final converted = _convertTemperature(celsius, isCelsius);
    final unit = isCelsius ? '°C' : '°F';
    return '${converted.toStringAsFixed(1)} $unit';
  }

  @override
  Widget build(BuildContext context) {
    final country = widget.country;
    final settings = Provider.of<SettingsManager>(context);
    final isCelsius = settings.isCelsius;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF0d0d0d) : const Color(0xFFfffafa),
      appBar: AppBar(
        backgroundColor: const Color(0xFF4169e1),
        title: Text(
          country.commonName,
          style: const TextStyle(
            color: Color(0xFFfffafa),
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFfffafa)),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: '',
        ),
        actions: [
          FutureBuilder<bool>(
            future: _isFavoriteFuture,
            builder: (context, snapshot) {
              final isFavorite = snapshot.data ?? false;
              return IconButton(
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: const Color(0xFFfffafa),
                ),
                onPressed: _toggleFavorite,
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  color: isDarkMode ? const Color(0xFF1e1e1e) : const Color(0xFFdcdcdc),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (country.flagPngUrl.isNotEmpty)
                        Image.network(
                          country.flagPngUrl,
                          width: double.infinity,
                          height: 200,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Center(
                            child: Icon(Icons.flag, size: 100),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _infoTile(Icons.public, 'Nombre común', country.commonName, isDarkMode),
                            const SizedBox(height: 8),
                            _infoTile(Icons.account_balance, 'Nombre oficial', country.officialName, isDarkMode),
                            const SizedBox(height: 8),
                            _infoTile(Icons.location_city, 'Capital', country.capital, isDarkMode),
                            const SizedBox(height: 8),
                            _infoTile(Icons.map, 'Región', '${country.region} · ${country.subregion}', isDarkMode),
                            const SizedBox(height: 8),
                            _infoTile(Icons.people, 'Población', country.formattedPopulation, isDarkMode),
                            const SizedBox(height: 8),
                            ExpansionTile(
                              title: Text(
                                'Más información',
                                style: TextStyle(
                                  color: isDarkMode ? const Color(0xFFfffafa) : const Color(0xFF0d0d0d),
                                ),
                              ),
                              iconColor: isDarkMode ? const Color(0xFFfffafa) : const Color(0xFF0d0d0d),
                              collapsedIconColor: isDarkMode ? const Color(0xFFfffafa) : const Color(0xFF0d0d0d),
                              backgroundColor: isDarkMode ? const Color(0xFF1e1e1e) : const Color(0xFFdcdcdc),
                              collapsedBackgroundColor: isDarkMode ? const Color(0xFF2c2c2c) : const Color(0xFFd3d3d3),
                              shape: const RoundedRectangleBorder(side: BorderSide.none),
                              tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                              childrenPadding: const EdgeInsets.only(top: 8),
                              children: [
                                _infoTile(Icons.translate, 'Idiomas', country.formattedLanguages, isDarkMode),
                                const SizedBox(height: 8),
                                _infoTile(Icons.attach_money, 'Monedas', country.formattedCurrencies, isDarkMode),
                                const SizedBox(height: 8),
                                _infoTile(Icons.access_time, 'Zonas horarias', country.formattedTimezones, isDarkMode),
                                const SizedBox(height: 8),
                                _infoTile(Icons.flag, 'Países fronterizos', country.formattedBorders, isDarkMode),
                                const SizedBox(height: 8),
                                _infoTile(Icons.crop_square, 'Área', country.formattedArea, isDarkMode),
                                const SizedBox(height: 8),
                                _infoTile(Icons.bar_chart, 'Densidad poblacional', country.formattedDensity, isDarkMode),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Meteorología actual',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? const Color(0xFFfffafa) : const Color(0xFF0d0d0d),
                  ),
                ),
                const SizedBox(height: 12),
                FutureBuilder<Weather>(
                  future: _weatherFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return SizedBox(
                        height: 100,
                        child: Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              isDarkMode ? const Color(0xFF696969) : const Color(0xFFfffafa),
                            ),
                          ),
                        ),
                      );
                    }
                    if (snapshot.hasError) {
                      return Card(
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
                                      '${snapshot.error}',
                                      style: const TextStyle(color: Color(0xFFfffafa)),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: () {
                                  setState(() {
                                    _refreshWeatherAndForecast();
                                  });
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF4169e1),
                                ),
                                child: const Text(
                                  'Reintentar',
                                  style: TextStyle(color: Color(0xFFfffafa)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    final weather = snapshot.data!;
                    final tempDisplay = _formatTemperature(weather.temperature, isCelsius);
                    return Card(
                      color: isDarkMode ? const Color(0xFF2c2c2c) : const Color(0xFFd3d3d3),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _infoTile(Icons.thermostat, 'Temperatura', tempDisplay, isDarkMode),
                            const SizedBox(height: 8),
                            _infoTile(Icons.air, 'Viento', '${weather.windSpeed.toStringAsFixed(1)} km/h', isDarkMode),
                            const SizedBox(height: 8),
                            _infoTile(Icons.wb_sunny, 'Condición', weather.conditionDescription, isDarkMode),
                            const SizedBox(height: 8),
                            _infoTile(Icons.access_time, 'Actualizado', weather.time, isDarkMode),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                Text(
                  'Previsión 7 días',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? const Color(0xFFfffafa) : const Color(0xFF0d0d0d),
                  ),
                ),
                const SizedBox(height: 12),
                FutureBuilder<List<DailyForecast>>(
                  future: _forecastFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return SizedBox(
                        height: 150,
                        child: Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              isDarkMode ? const Color(0xFF696969) : const Color(0xFFfffafa),
                            ),
                          ),
                        ),
                      );
                    }
                    if (snapshot.hasError) {
                      return Card(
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
                                      '${snapshot.error}',
                                      style: const TextStyle(color: Color(0xFFfffafa)),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: () {
                                  setState(() {
                                    _refreshWeatherAndForecast();
                                  });
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF4169e1),
                                ),
                                child: const Text(
                                  'Reintentar',
                                  style: TextStyle(color: Color(0xFFfffafa)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    final forecast = snapshot.data!;
                    return Card(
                      color: isDarkMode ? const Color(0xFF2c2c2c) : const Color(0xFFd3d3d3),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            SizedBox(
                              height: 120,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: forecast.length,
                                separatorBuilder: (_, __) => const SizedBox(width: 12),
                                itemBuilder: (context, index) {
                                  final day = forecast[index];
                                  final maxDisplay = _formatTemperature(day.maxTemp, isCelsius);
                                  final minDisplay = _formatTemperature(day.minTemp, isCelsius);
                                  return Container(
                                    width: 80,
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          _formatDate(day.date),
                                          style: TextStyle(
                                            color: isDarkMode ? const Color(0xFFfffafa) : const Color(0xFF0d0d0d),
                                            fontWeight: FontWeight.bold,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          day.conditionDescription,
                                          style: const TextStyle(fontSize: 24),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '$maxDisplay / $minDisplay',
                                          style: TextStyle(
                                            color: isDarkMode ? const Color(0xFFfffafa) : const Color(0xFF0d0d0d),
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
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

  Widget _infoTile(IconData icon, String label, String value, bool isDarkMode) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: isDarkMode ? const Color(0xFFfffafa) : const Color(0xFF0d0d0d)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: isDarkMode ? const Color(0xFFfffafa) : const Color(0xFF0d0d0d),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  color: isDarkMode ? const Color(0xFFfffafa) : const Color(0xFF0d0d0d),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}