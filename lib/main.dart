import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() {
  runApp(PokemonApp());
}

class PokemonApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pokémon API',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: PokemonList(),
    );
  }
}

class PokemonList extends StatefulWidget {
  @override
  _PokemonListState createState() => _PokemonListState();
}

class _PokemonListState extends State<PokemonList> {
  List<Map<String, dynamic>> _pokemonList = [];
  List<Map<String, dynamic>> _filteredPokemonList = [];
  bool _isLoading = false;
  TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchPokemon();
    _searchController.addListener(_filterPokemon);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterPokemon() {
    String query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredPokemonList = List.from(_pokemonList);
      } else {
        _filteredPokemonList = _pokemonList
            .where((pokemon) => 
                (pokemon['name'] as String).toLowerCase().contains(query))
            .toList();
      }
    });
  }

  Future<void> fetchPokemon() async {
    setState(() {
      _isLoading = true;
    });

    final url = Uri.parse('https://pokeapi.co/api/v2/pokemon?limit=150');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'];

        List<Map<String, dynamic>> pokemonWithImages = [];

        for (var pokemon in results) {
          final detailsResponse = await http.get(Uri.parse(pokemon['url']));
          if (detailsResponse.statusCode == 200) {
            final detailsData = json.decode(detailsResponse.body);
            pokemonWithImages.add({
              'name': pokemon['name'],
              'image': detailsData['sprites']['front_default'],
              'url': pokemon['url'],
            });
          }
        }

        setState(() {
          _pokemonList = pokemonWithImages;
          _filteredPokemonList = pokemonWithImages;
          _isLoading = false;
        });
      } else {
        throw Exception('Error al cargar los Pokémon.');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Lista de Pokémon'),
        actions: [
          IconButton(
            icon: Icon(Icons.pets),
            tooltip: 'HTTP Dogs',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => HttpCatsPage()),
              );
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar Pokémon...',
                prefixIcon: Icon(Icons.search, color: Colors.white),
                filled: true,
                fillColor: Colors.white.withOpacity(0.9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                contentPadding: EdgeInsets.symmetric(vertical: 0, horizontal: 20),
              ),
            ),
          ),
        ),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _filteredPokemonList.isEmpty
              ? Center(
                  child: Text(
                    'No se encontraron Pokémon',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  itemCount: _filteredPokemonList.length,
                  itemBuilder: (context, index) {
                    final pokemon = _filteredPokemonList[index];
                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      child: ListTile(
                        leading: pokemon['image'] != null
                            ? Image.network(
                                pokemon['image'],
                                width: 50,
                                height: 50,
                              )
                            : Icon(Icons.image_not_supported),
                        title: Text(
                          (pokemon['name'] as String).toUpperCase(),
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        trailing: Icon(Icons.arrow_forward_ios),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  PokemonDetail(pokemonUrl: pokemon['url']),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }
}

class PokemonDetail extends StatefulWidget {
  final String pokemonUrl;

  PokemonDetail({required this.pokemonUrl});

  @override
  _PokemonDetailState createState() => _PokemonDetailState();
}

class _PokemonDetailState extends State<PokemonDetail> {
  Map<String, dynamic>? _pokemonData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchPokemonDetails();
  }

  Future<void> fetchPokemonDetails() async {
    try {
      final response = await http.get(Uri.parse(widget.pokemonUrl));
      if (response.statusCode == 200) {
        setState(() {
          _pokemonData = json.decode(response.body);
          _isLoading = false;
        });
      } else {
        throw Exception('Error al cargar los detalles del Pokémon.');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_pokemonData != null
            ? (_pokemonData!['name'] as String).toUpperCase()
            : 'Cargando...'),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _pokemonData == null
              ? Center(child: Text('Error al cargar los datos'))
              : SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: _buildPokemonImage(),
                        ),
                        SizedBox(height: 20),
                        _buildInfoCard(
                          'Información Básica',
                          [
                            {'label': 'ID', 'value': '#${_pokemonData!['id']?.toString() ?? 'N/A'}'},
                            {'label': 'Nombre', 'value': _pokemonData!['name']?.toString() ?? 'N/A'},
                            {
                              'label': 'Altura',
                              'value': '${(_pokemonData!['height'] ?? 0) / 10} m'
                            },
                            {
                              'label': 'Peso',
                              'value': '${(_pokemonData!['weight'] ?? 0) / 10} kg'
                            },
                          ],
                        ),
                        SizedBox(height: 15),
                        _buildTypesCard(),
                        SizedBox(height: 15),
                        _buildAbilitiesCard(),
                        SizedBox(height: 15),
                        _buildStatsCard(),
                        SizedBox(height: 15),
                        _buildMovesCard(),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildTypesCard() {
    List<Map<String, String>> types = [];
    
    try {
      if (_pokemonData!['types'] != null) {
        var typesList = _pokemonData!['types'] as List;
        for (var type in typesList) {
          types.add({
            'label': 'Tipo ${type['slot']?.toString() ?? ''}',
            'value': type['type']?['name']?.toString() ?? 'Desconocido'
          });
        }
      }
    } catch (e) {
      print('Error al cargar tipos: $e');
    }
    
    return _buildInfoCard('Tipos', types);
  }

  Widget _buildAbilitiesCard() {
    List<Map<String, String>> abilities = [];
    
    try {
      if (_pokemonData!['abilities'] != null) {
        var abilitiesList = _pokemonData!['abilities'] as List;
        for (var ability in abilitiesList) {
          abilities.add({
            'label': ability['is_hidden'] == true ? 'Oculta' : 'Normal',
            'value': ability['ability']?['name']?.toString() ?? 'Desconocido'
          });
        }
      }
    } catch (e) {
      print('Error al cargar habilidades: $e');
    }
    
    return _buildInfoCard('Habilidades', abilities);
  }

  Widget _buildMovesCard() {
    List<Map<String, String>> moves = [];
    
    try {
      if (_pokemonData!['moves'] != null) {
        var movesList = _pokemonData!['moves'] as List;
        for (var i = 0; i < movesList.length && i < 10; i++) {
          moves.add({
            'label': '',
            'value': movesList[i]['move']?['name']?.toString() ?? 'Desconocido'
          });
        }
      }
    } catch (e) {
      print('Error al cargar movimientos: $e');
    }
    
    return _buildInfoCard('Movimientos (Primeros 10)', moves);
  }

  Widget _buildPokemonImage() {
    try {
      String? imageUrl;
      
      if (_pokemonData!['sprites'] != null) {
        var sprites = _pokemonData!['sprites'];
        
        // Intentar obtener la imagen oficial
        if (sprites['other'] != null && 
            sprites['other']['official-artwork'] != null &&
            sprites['other']['official-artwork']['front_default'] != null) {
          imageUrl = sprites['other']['official-artwork']['front_default'].toString();
        } else if (sprites['front_default'] != null) {
          imageUrl = sprites['front_default'].toString();
        }
      }
      
      if (imageUrl != null && imageUrl.isNotEmpty) {
        return Image.network(
          imageUrl,
          height: 200,
          errorBuilder: (context, error, stackTrace) {
            return Icon(Icons.image_not_supported, size: 200);
          },
        );
      }
    } catch (e) {
      print('Error al cargar imagen: $e');
    }
    
    return Icon(Icons.image_not_supported, size: 200);
  }

  Widget _buildInfoCard(String title, List<Map<String, String>> items) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            Divider(),
            ...items.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    children: [
                      if ((item['label'] ?? '').isNotEmpty)
                        Text(
                          '${item['label']}: ',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      Expanded(
                        child: Text(
                          item['value'] ?? '',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCard() {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Estadísticas',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            Divider(),
            ...(_buildStatsList()),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildStatsList() {
    List<Widget> statWidgets = [];
    
    try {
      if (_pokemonData!['stats'] != null) {
        var statsList = _pokemonData!['stats'] as List;
        for (var stat in statsList) {
          int baseStat = stat['base_stat'] ?? 0;
          String statName = stat['stat']?['name']?.toString() ?? 'Desconocido';
          
          statWidgets.add(
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        statName.toUpperCase(),
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '$baseStat',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  SizedBox(height: 5),
                  LinearProgressIndicator(
                    value: baseStat / 255,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      baseStat > 100 ? Colors.green : Colors.orange,
                    ),
                  ),
                ],
              ),
            ),
          );
        }
      }
    } catch (e) {
      print('Error al cargar estadísticas: $e');
    }
    
    return statWidgets;
  }
}

// ============================================
// PÁGINA DE HTTP CATS
// ============================================

class HttpCatsPage extends StatefulWidget {
  @override
  _HttpCatsPageState createState() => _HttpCatsPageState();
}

class _HttpCatsPageState extends State<HttpCatsPage> {
  // Códigos HTTP más populares y divertidos con sus descripciones
  final Map<int, String> httpCodes = {
    200: '200 OK - ¡Todo perfecto! 😸',
    201: '201 Created - ¡Algo nuevo fue creado!',
    204: '204 No Content - Sin contenido',
    301: '301 Moved Permanently - Me mudé permanentemente',
    302: '302 Found - Te redireccioné',
    304: '304 Not Modified - Sin cambios',
    400: '400 Bad Request - ¡Solicitud incorrecta!',
    401: '401 Unauthorized - ¡No autorizado!',
    403: '403 Forbidden - ¡Prohibido!',
    404: '404 Not Found - ¡No encontrado!',
    405: '405 Method Not Allowed - Método no permitido',
    408: '408 Request Timeout - Se acabó el tiempo',
    418: '418 I\'m a teapot - ¡Soy una tetera! ☕',
    420: '420 Enhance Your Calm - Relájate',
    500: '500 Internal Server Error - Error del servidor',
    502: '502 Bad Gateway - Gateway malo',
    503: '503 Service Unavailable - Servicio no disponible',
    504: '504 Gateway Timeout - Timeout del gateway',
  };

  int _currentCode = 200;
  String _catImageUrl = '';
  int _randomKey = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadRandomCat();
  }

  void _loadRandomCat() {
    setState(() {
      _isLoading = true;
      // Seleccionar un código HTTP aleatorio
      var codes = httpCodes.keys.toList();
      codes.shuffle();
      _currentCode = codes.first;
      // Usar HTTP.dog en lugar de http.cat (no tiene problemas de CORS)
      _catImageUrl = 'https://http.dog/$_currentCode.jpg';
      _randomKey++;
    });

    Future.delayed(Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    });
  }

  void _loadSpecificCat(int code) {
    setState(() {
      _isLoading = true;
      _currentCode = code;
      // Usar HTTP.dog en lugar de http.cat (no tiene problemas de CORS)
      _catImageUrl = 'https://http.dog/$_currentCode.jpg';
      _randomKey++;
    });

    Future.delayed(Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('🐶 HTTP Status Dogs'),
        actions: [
          IconButton(
            icon: Icon(Icons.shuffle),
            tooltip: 'Perrito aleatorio',
            onPressed: _isLoading ? null : _loadRandomCat,
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.purple.shade100, Colors.pink.shade100],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: _isLoading
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.purple),
                          ),
                          SizedBox(height: 20),
                          Text(
                            'Buscando un perrito...',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.purple.shade900,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          children: [
                            // Card principal con la imagen del gato
                            Card(
                              elevation: 10,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Column(
                                children: [
                                  // Código HTTP
                                  Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(15),
                                    decoration: BoxDecoration(
                                      color: Colors.purple.shade700,
                                      borderRadius: BorderRadius.only(
                                        topLeft: Radius.circular(20),
                                        topRight: Radius.circular(20),
                                      ),
                                    ),
                                    child: Text(
                                      httpCodes[_currentCode] ?? 'HTTP $_currentCode',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  // Imagen del gato
                                  ClipRRect(
                                    borderRadius: BorderRadius.only(
                                      bottomLeft: Radius.circular(20),
                                      bottomRight: Radius.circular(20),
                                    ),
                                    child: Image.network(
                                      _catImageUrl,
                                      key: ValueKey(_randomKey),
                                      fit: BoxFit.cover,
                                      loadingBuilder:
                                          (context, child, loadingProgress) {
                                        if (loadingProgress == null) return child;
                                        return Container(
                                          height: 300,
                                          child: Center(
                                            child: CircularProgressIndicator(
                                              value: loadingProgress
                                                          .expectedTotalBytes !=
                                                      null
                                                  ? loadingProgress
                                                          .cumulativeBytesLoaded /
                                                      loadingProgress
                                                          .expectedTotalBytes!
                                                  : null,
                                            ),
                                          ),
                                        );
                                      },
                                      errorBuilder: (context, error, stackTrace) {
                                        return Container(
                                          height: 300,
                                          child: Center(
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(Icons.error_outline,
                                                    size: 60, color: Colors.red),
                                                SizedBox(height: 10),
                                                Text('Error al cargar imagen'),
                                                SizedBox(height: 10),
                                                ElevatedButton(
                                                  onPressed: _loadRandomCat,
                                                  child: Text('Reintentar'),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 20),
                            // Botón de perrito aleatorio
                            ElevatedButton.icon(
                              onPressed: _isLoading ? null : _loadRandomCat,
                              icon: Icon(Icons.shuffle, size: 24),
                              label: Text(
                                'Perrito Aleatorio',
                                style: TextStyle(fontSize: 16),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.purple.shade600,
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 30,
                                  vertical: 15,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                elevation: 5,
                              ),
                            ),
                            SizedBox(height: 20),
                            Text(
                              'O elige un código HTTP:',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.purple.shade900,
                              ),
                            ),
                            SizedBox(height: 15),
                            // Grid de códigos HTTP
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              alignment: WrapAlignment.center,
                              children: httpCodes.keys.map((code) {
                                bool isSelected = code == _currentCode;
                                return GestureDetector(
                                  onTap: () => _loadSpecificCat(code),
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? Colors.purple.shade600
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(20),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black12,
                                          blurRadius: 4,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                                      border: Border.all(
                                        color: Colors.purple.shade300,
                                        width: 2,
                                      ),
                                    ),
                                    child: Text(
                                      '$code',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: isSelected
                                            ? Colors.white
                                            : Colors.purple.shade900,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            SizedBox(height: 20),
                            Container(
                              padding: EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.8),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    '🐶 ¿Sabías que...?',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.purple.shade900,
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'El código 418 "I\'m a teapot" es un código de broma del protocolo HTTP creado en 1998. ¡Y ahora lo representan perritos adorables! 🐕☕',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.purple.shade800,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

