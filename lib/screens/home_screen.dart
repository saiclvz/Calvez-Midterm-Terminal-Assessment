import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../services/firestore_service.dart';
import 'login_screen.dart';
import 'task_screen.dart';
import 'resource_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _authService = AuthService();
  final _apiService = ApiService();
  final _firestoreService = FirestoreService();
  WeatherData? _weather;
  bool _loadingWeather = true;
  bool _syncing = false;
  String? _syncMessage;

  @override
  void initState() {
    super.initState();
    _loadWeather();
  }

  Future<void> _loadWeather() async {
    try {
      final weather = await _apiService.getWeather();
      setState(() {
        _weather = weather;
        _loadingWeather = false;
      });
    } catch (e) {
      setState(() => _loadingWeather = false);
    }
  }

  Future<void> _syncTasks() async {
    setState(() {
      _syncing = true;
      _syncMessage = null;
    });
    try {
      final user = _authService.currentUser;
      if (user != null) {
        await _firestoreService.syncTasks(user.uid);
        setState(() => _syncMessage = '✅ Sync successful!');
      }
    } catch (e) {
      setState(() => _syncMessage = '❌ Sync failed: $e');
    } finally {
      setState(() => _syncing = false);
    }
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('STRM Home'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome
            Text(
              'Welcome,',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              user?.email ?? 'User',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
            ),
            const SizedBox(height: 24),

            // Weather Card
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: _loadingWeather
                    ? const Center(child: CircularProgressIndicator())
                    : _weather == null
                        ? const Text('Could not load weather.')
                        : Row(
                            children: [
                              Text(
                                _weather!.weatherEmoji,
                                style: const TextStyle(fontSize: 48),
                              ),
                              const SizedBox(width: 16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${_weather!.temperature}°C',
                                    style: const TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(_weather!.weatherDescription),
                                  Text(
                                      'Wind: ${_weather!.windspeed} km/h'),
                                ],
                              ),
                            ],
                          ),
              ),
            ),
            const SizedBox(height: 24),

            // Sync Button
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _syncing ? null : _syncTasks,
                icon: _syncing
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.sync),
                label: Text(_syncing ? 'Syncing...' : 'Sync Tasks to Cloud'),
              ),
            ),
            if (_syncMessage != null) ...[
              const SizedBox(height: 8),
              Text(_syncMessage!,
                  style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
            const SizedBox(height: 24),

            // Go to Tasks
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TaskScreen()),
                  );
                },
                icon: const Icon(Icons.task_alt),
                label: const Text('View My Tasks'),
              ),
            ),
            const SizedBox(height: 16),
            // Go to Resources
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ResourceScreen()),
                  );
                },
                icon: const Icon(Icons.folder),
                label: const Text('Manage Resources'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}