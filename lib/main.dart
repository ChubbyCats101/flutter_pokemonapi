import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Pokedex',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE3350D),
        ),
        scaffoldBackgroundColor: const Color(0xFFF2F2F2),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFE3350D),
          foregroundColor: Colors.white,
          elevation: 4,
        ),
      ),
      home: const PokemonListScreen(),
    );
  }
}

//
// 1st Screen: Pokemon List Screen
//
class PokemonListScreen extends StatefulWidget {
  const PokemonListScreen({super.key});

  @override
  State<PokemonListScreen> createState() => _PokemonListScreenState();
}

class _PokemonListScreenState extends State<PokemonListScreen> {
  List<dynamic> pokemons = [];
  bool isGrid = false;

  @override
  void initState() {
    super.initState();
    GetData();
  }

  int? _getPokemonId(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.isEmpty) return null;
    return int.tryParse(segments.last);
  }

  String? _getPokemonImageUrl(String url) {
    final id = _getPokemonId(url);
    if (id == null) return null;
    return 'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/$id.png';
  }

  Future<void> GetData() async {
    final response =
        await Uri.parse('https://pokeapi.co/api/v2/pokemon?limit=20');
    try {
      final data = await http.get(response);
      final jsonData = jsonDecode(data.body);
      setState(() {
        pokemons = jsonData['results'];
      });
    } catch (e) {
      print('Error fetching data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Pokedex'),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                isGrid = !isGrid;
              });
            },
            icon: Icon(isGrid ? Icons.view_list : Icons.grid_view),
          ),
        ],
      ),
      body: Center(
        child: isGrid
            ? GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.9,
                ),
                itemBuilder: (context, index) =>
                    _buildPokemonItem(index, isGrid: true),
                itemCount: pokemons.length,
              )
            : ListView.builder(
                itemBuilder: (context, index) =>
                    _buildPokemonItem(index, isGrid: false),
                itemCount: pokemons.length,
              ),
      ),
    );
  }

  Widget _buildPokemonItem(int index, {required bool isGrid}) {
    final url = pokemons[index]['url'] as String?;
    final imageUrl = url != null ? _getPokemonImageUrl(url) : null;
    final id = url != null ? _getPokemonId(url) : null;
    final idDisplay = (id ?? (index + 1)).toString().padLeft(3, '0');
    final heroTag = 'pokemon-${id ?? (index + 1)}';
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PokemonDetailScreen(
            name: pokemons[index]['name'],
            url: url ?? '',
          ),
        ),
      ),
      child: Card(
        child: isGrid
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (imageUrl != null)
                    Hero(
                      tag: heroTag,
                      child: Image.network(
                        imageUrl,
                        width: 140,
                        height: 140,
                        errorBuilder: (context, error, stackTrace) =>
                            const SizedBox(width: 100, height: 100),
                      ),
                    )
                  else
                    const SizedBox(width: 100, height: 100),
                  const SizedBox(height: 4),
                  Text('#$idDisplay'),
                  Text(pokemons[index]['name']),
                ],
              )
            : Row(
                children: [
                  if (imageUrl != null)
                    Hero(
                      tag: heroTag,
                      child: Image.network(
                        imageUrl,
                        width: 140,
                        height: 140,
                        errorBuilder: (context, error, stackTrace) =>
                            const SizedBox(width: 140, height: 140),
                      ),
                    )
                  else
                    const SizedBox(width: 140, height: 140),
                  const SizedBox(width: 8),
                  Text('#$idDisplay '),
                  Text(pokemons[index]['name']),
                ],
              ),
      ),
    );
  }
}

//
// 2nd Screen: Pokemon Detail Screen
//
class PokemonDetailScreen extends StatefulWidget {
  final String name;
  final String url;

  const PokemonDetailScreen({super.key, required this.name, required this.url});

  @override
  State<PokemonDetailScreen> createState() => _PokemonDetailScreenState();
}

class _PokemonDetailScreenState extends State<PokemonDetailScreen> {
  Map<String, dynamic>? pokemonDetail;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchDetail();
  }

  Future<void> _fetchDetail() async {
    try {
      final response = await http.get(Uri.parse(widget.url));
      final jsonData = jsonDecode(response.body);
      if (!mounted) return;
      setState(() {
        pokemonDetail = jsonData;
        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        errorMessage = 'Failed to load pokemon details.';
      });
    }
  }

  int? _getPokemonId(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.isEmpty) return null;
    return int.tryParse(segments.last);
  }

  String? _getPokemonImageUrl(String url) {
    final id = _getPokemonId(url);
    if (id == null) return null;
    return 'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/$id.png';
  }

  Color _statColor(double percent) {
    if (percent >= 0.75) return Colors.green;
    if (percent >= 0.5) return Colors.orange;
    return Colors.red;
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(value),
        ],
      ),
    );
  }

  Widget _buildChipSection(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: items.map((item) => Chip(label: Text(item))).toList(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = _getPokemonImageUrl(widget.url);
    final id = pokemonDetail?['id'] ?? _getPokemonId(widget.url);
    final heroTag = 'pokemon-${id ?? 0}';
    final detail = pokemonDetail;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.name),
      ),
      body: Center(
        child: isLoading
            ? const CircularProgressIndicator()
            : errorMessage != null
                ? Text(errorMessage!)
            : Column(
                children: [
                if (detail != null)
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  if (imageUrl != null)
                                    Center(
                                      child: Hero(
                                        tag: heroTag,
                                        child: Image.network(
                                          imageUrl,
                                          width: 240,
                                          height: 240,
                                          errorBuilder:
                                              (context, error, stackTrace) =>
                                                  const SizedBox(
                                                      width: 140, height: 140),
                                        ),
                                      ),
                                    )
                                  else
                                    const SizedBox(width: 140, height: 140),
                                  const SizedBox(height: 12),
                                  if (id != null)
                                    Text(
                                      '#${id.toString().padLeft(3, '0')}',
                                      style:
                                          const TextStyle(color: Colors.grey),
                                    ),
                                  Text(
                                    widget.name,
                                    style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 8),
                                  _buildChipSection(
                                    'Types',
                                    (detail['types'] as List<dynamic>)
                                        .map((t) =>
                                            t['type']['name'].toString())
                                        .toList(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Profile',
                                      style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 8),
                                  _buildInfoRow(
                                      'Height',
                                      '${(detail['height'] as int) / 10} m'),
                                  _buildInfoRow(
                                      'Weight',
                                      '${(detail['weight'] as int) / 10} kg'),
                                  _buildInfoRow(
                                      'Base Exp',
                                      detail['base_experience'].toString()),
                                  _buildInfoRow('Order',
                                      detail['order'].toString()),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: _buildChipSection(
                                'Abilities',
                                (detail['abilities'] as List<dynamic>)
                                    .map((a) =>
                                        a['ability']['name'].toString())
                                    .toList(),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Stats',
                                      style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 8),
                                  ...((detail['stats'] as List<dynamic>)
                                      .map((stat) {
                                    final name =
                                        stat['stat']['name'].toString();
                                    final value = stat['base_stat'] as int;
                                    const maxStat = 200;
                                    final percent = (value / maxStat)
                                        .clamp(0.0, 1.0)
                                        .toDouble();
                                    return Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 12.0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text('$name: $value'),
                                          const SizedBox(height: 6),
                                          LinearProgressIndicator(
                                            value: percent,
                                            minHeight: 8,
                                            color: _statColor(percent),
                                            backgroundColor:
                                                Colors.grey.shade300,
                                          ),
                                        ],
                                      ),
                                    );
                                  })),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Moves (Top 6)',
                                      style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: (detail['moves']
                                            as List<dynamic>)
                                        .take(6)
                                        .map((m) => Chip(
                                            label: Text(
                                                m['move']['name'].toString())))
                                        .toList(),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                      'Total moves: ${(detail['moves'] as List<dynamic>).length}'),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
