import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart'; // Recuerda ejecutar 'flutter pub add intl' si no lo has hecho

void main() => runApp(const ColombiaApp());

// ─────────────────────────────────────────────
// PALETA DE COLORES — estilo sobrio / "ingenieril"
// (antes: azul bandera #003893 + amarillo #FFCD00 + rojo)
// ─────────────────────────────────────────────
const Color colorPrimario =
    Color(0xFF263238); // Gris azulado muy oscuro (Blue Grey 900)
const Color colorPrimarioOscuro = Color(0xFF1B2327); // Para degradados
const Color colorSecundario =
    Color(0xFF455A64); // Gris azulado medio (Blue Grey 700)
const Color colorAcento =
    Color(0xFF26A69A); // Verde azulado técnico, texto/íconos sobre fondo oscuro
const Color colorAcentoOscuro =
    Color(0xFF00695C); // Verde azulado oscuro, íconos/chips sobre fondo claro
const Color colorFondo = Color(0xFFECEFF1); // Fondo general, gris muy claro
const Color colorTarjeta = Colors.white;

class ColombiaApp extends StatelessWidget {
  const ColombiaApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Republica de Colombia & Weather',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: colorFondo,
        primaryColor: colorPrimario,
        colorScheme: ColorScheme.fromSeed(
          seedColor: colorPrimario,
          primary: colorPrimario,
          secondary: colorAcentoOscuro,
          surface: Colors.white,
        ),
        fontFamily: 'Roboto',
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedDrawerIndex = 0;
  final List<Widget> _pages = [
    const CountryInfoPage(),
    const RegionsPage(),
    const DepartmentsPage(),
    const AttractionsPage(),
    const BarrancabermejaPage(),
    const WorldCitiesPage(),
    const IssStationPage(),
  ];
  final List<String> _titles = [
    "Colombia Explorer",
    "Regiones",
    "Departamentos",
    "Atracciones",
    "Barrancabermeja",
    "Ciudades del Mundo",
    "Estación Internacional (ISS)",
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorPrimario,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 2,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _titles[_selectedDrawerIndex],
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            // Bandera oficial en miniatura (colores reales del país, tamaño reducido)
            Container(
              width: 30,
              height: 20,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white.withOpacity(0.24)),
              ),
              child: Column(
                children: [
                  Expanded(
                    flex: 2,
                    child: Container(color: const Color(0xFFFFCD00)),
                  ),
                  Expanded(child: Container(color: const Color(0xFF003893))),
                  Expanded(child: Container(color: const Color(0xFFD81E05))),
                ],
              ),
            ),
          ],
        ),
      ),
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [colorPrimario, colorPrimarioOscuro],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.public, size: 40, color: colorPrimario),
              ),
              accountName: const Text(
                "Menú de Navegación",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              accountEmail: const Text("Version 2.5 - Full Data Sync"),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildDrawerItem(
                    0,
                    Icons.info_outline,
                    "Información General",
                  ),
                  _buildDrawerItem(1, Icons.terrain, "Regiones"),
                  _buildDrawerItem(2, Icons.map, "Departamentos"),
                  _buildDrawerItem(3, Icons.photo_camera, "Atracciones"),
                  const Divider(),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(
                      "MONITOREO CLIMÁTICO",
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  _buildDrawerItem(4, Icons.location_city, "Barrancabermeja"),
                  _buildDrawerItem(5, Icons.language, "Ciudades del Mundo"),
                  _buildDrawerItem(6, Icons.rocket_launch, "Estación ISS"),
                ],
              ),
            ),
          ],
        ),
      ),
      body: _pages[_selectedDrawerIndex],
    );
  }

  Widget _buildDrawerItem(int index, IconData icon, String title) {
    final isSelected = _selectedDrawerIndex == index;
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? colorPrimario : Colors.grey[700],
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? colorPrimario : Colors.black87,
        ),
      ),
      selected: isSelected,
      selectedTileColor: colorAcentoOscuro.withOpacity(0.08),
      onTap: () {
        setState(() => _selectedDrawerIndex = index);
        Navigator.pop(context);
      },
    );
  }
}

// ======================== PÁGINA: INFORMACIÓN GENERAL COLOMBIA ========================
class CountryInfoPage extends StatelessWidget {
  const CountryInfoPage({super.key});
  Future<Map<String, dynamic>> _fetchData() async {
    final response = await http.get(
      Uri.parse('https://api-colombia.com/api/v1/Country/Colombia'),
    );
    return json.decode(response.body);
  }

  @override
  Widget build(BuildContext context) {
    final isWideScreen = MediaQuery.of(context).size.width > 600;
    return FutureBuilder<Map<String, dynamic>>(
      future: _fetchData(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return const Center(
            child: Text("Error al cargar la información oficial de Colombia."),
          );
        }
        final data = snapshot.data!;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. TARJETA PRINCIPAL CON LA BANDERA EN EL MEDIO Y DATOS CLAVE
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [colorPrimario, colorPrimarioOscuro],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colorAcento,
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 6,
                          ),
                        ],
                        image: const DecorationImage(
                          image: NetworkImage(
                            "https://flagcdn.com/w320/co.png",
                          ),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      data['name']?.toString().toUpperCase() ?? "COLOMBIA",
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const Text(
                      "REPÚBLICA DE COLOMBIA",
                      style: TextStyle(
                        color: colorAcento,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        letterSpacing: 2,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(color: Colors.white24),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildHeaderMiniMetric("Bogotá", "CAPITAL"),
                        _buildHeaderMiniMetric("52.2M", "POBLACIÓN"),
                        _buildHeaderMiniMetric("1.14M km²", "SUPERFICIE"),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // 2. DESCRIPCIÓN GENERAL DEL PAÍS
              _buildSectionHeaderTitle("INFORMACIÓN GENERAL"),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Text(
                  data['description'] ?? "Sin descripción disponible.",
                  style: TextStyle(
                    color: Colors.grey[800],
                    fontSize: 14.5,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.justify,
                ),
              ),
              const SizedBox(height: 24),
              // 3. CUADRÍCULA COMPLETA DE MÉTRICAS DETALLADAS
              _buildSectionHeaderTitle("MÉTRICAS DEL TERRITORIO"),
              GridView.count(
                crossAxisCount: isWideScreen ? 4 : 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 2.2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  _buildGridGuideItem(
                    Icons.location_city,
                    data['stateCapital'] ?? "Bogotá",
                    "Capital",
                  ),
                  _buildGridGuideItem(
                    Icons.square_foot,
                    "1.141.748 km²",
                    "Superficie",
                  ),
                  _buildGridGuideItem(
                    Icons.people,
                    "52.235.050",
                    "Población total",
                  ),
                  _buildGridGuideItem(
                    Icons.schedule,
                    data['timeZone'] ?? "UTC -5",
                    "Zona Horaria",
                  ),
                  _buildGridGuideItem(
                    Icons.payments,
                    "${data['currency'] ?? 'Peso'} (${data['currencyCode'] ?? 'COP'})",
                    "Moneda",
                  ),
                  _buildGridGuideItem(
                    Icons.flag,
                    data['isoCode'] ?? "CO",
                    "Código ISO",
                  ),
                  _buildGridGuideItem(
                    Icons.language,
                    data['internetDomain'] ?? ".co",
                    "Dominio de Internet",
                  ),
                  _buildGridGuideItem(
                    Icons.phone,
                    data['phonePrefix'] ?? "+57",
                    "Prefijo Telefónico",
                  ),
                  _buildGridGuideItem(
                    Icons.radio,
                    data['radioPrefix'] ?? "HK",
                    "Prefijo de Radio",
                  ),
                  _buildGridGuideItem(
                    Icons.flight,
                    data['aircraftPrefix'] ?? "HK",
                    "Prefijo Aéreo",
                  ),
                  _buildGridGuideItem(
                    Icons.map,
                    data['subRegion'] ?? "South America",
                    "Subregión",
                  ),
                  _buildGridGuideItem(
                    Icons.public,
                    data['region'] ?? "Americas",
                    "Continente",
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // 4. IDIOMAS OFICIALES
              _buildSectionHeaderTitle("IDIOMAS OFICIALES"),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _buildImageGuideChip("Español", Icons.translate),
                  _buildImageGuideChip("Inglés", Icons.translate),
                ],
              ),
              const SizedBox(height: 24),
              // 5. PAÍSES FRONTERIZOS
              _buildSectionHeaderTitle("PAÍSES FRONTERIZOS"),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: (data['borders'] as List<dynamic>?)
                        ?.map(
                          (border) =>
                              _buildBorderCountryChip(border.toString()),
                        )
                        .toList() ??
                    [
                      _buildBorderCountryChip("Brazil"),
                      _buildBorderCountryChip("Panamá"),
                      _buildBorderCountryChip("Ecuador"),
                      _buildBorderCountryChip("Venezuela"),
                      _buildBorderCountryChip("Perú"),
                    ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeaderMiniMetric(String val, String label) {
    return Column(
      children: [
        Text(
          val,
          style: const TextStyle(
            color: colorAcento,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white60,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

// ======================== REGIONES ========================
class RegionsPage extends StatelessWidget {
  const RegionsPage({super.key});
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: http.get(Uri.parse('https://api-colombia.com/api/v1/Region')),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final data = json.decode(snapshot.data!.body);
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: data.length,
          itemBuilder: (c, i) => Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.terrain, color: colorPrimario),
                    const SizedBox(width: 8),
                    Text(
                      data[i]['name'],
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: colorPrimario,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  data[i]['description'] ?? '',
                  style: TextStyle(
                    color: Colors.grey[800],
                    height: 1.4,
                    fontSize: 13.5,
                  ),
                  textAlign: TextAlign.justify,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ======================== DEPARTAMENTOS ========================
class DepartmentsPage extends StatefulWidget {
  const DepartmentsPage({super.key});
  @override
  State<DepartmentsPage> createState() => _DepartmentsPageState();
}

class _DepartmentsPageState extends State<DepartmentsPage> {
  List _deps = [];
  List _filtered = [];
  bool _isLoading = true;
  @override
  void initState() {
    super.initState();
    http.get(Uri.parse('https://api-colombia.com/api/v1/Department')).then((
      res,
    ) {
      setState(() {
        _deps = json.decode(res.body);
        _filtered = _deps;
        _isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    onChanged: (v) => setState(
                      () => _filtered = _deps
                          .where(
                            (d) => d['name'].toLowerCase().contains(
                                  v.toLowerCase(),
                                ),
                          )
                          .toList(),
                    ),
                    decoration: const InputDecoration(
                      hintText: "Buscar departamento...",
                      prefixIcon: Icon(Icons.search, color: colorPrimario),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 15,
                        horizontal: 20,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _filtered.length,
                  itemBuilder: (c, i) {
                    final item = _filtered[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Theme(
                        data: Theme.of(
                          context,
                        ).copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          leading: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: colorPrimario,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.map,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            item['name'],
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                              color: colorPrimario,
                            ),
                          ),
                          subtitle: Text(
                            "Región ID: ${item['regionId'] ?? 'N/A'}",
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item['description'] ??
                                        "Descripción general del departamento de ${item['name']}, territorio clave en el desarrollo cultural y económico de la República de Colombia.",
                                    style: TextStyle(
                                      color: Colors.grey[800],
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                    textAlign: TextAlign.justify,
                                  ),
                                  const SizedBox(height: 16),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      _buildImageGuideChip(
                                        "Municipios: ${item['municipalitiesCount'] ?? 'N/A'}",
                                        Icons.location_city,
                                      ),
                                      _buildImageGuideChip(
                                        "Superficie: Variable",
                                        Icons.crop_square,
                                      ),
                                      _buildImageGuideChip(
                                        "Prefijo: +7",
                                        Icons.phone,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
  }
}

// ======================== ATRACCIONES ========================
class AttractionsPage extends StatelessWidget {
  const AttractionsPage({super.key});
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: http.get(
        Uri.parse('https://api-colombia.com/api/v1/TouristicAttraction'),
      ),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final list = json.decode(snapshot.data!.body);
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.9,
          ),
          itemCount: list.length > 20 ? 20 : list.length,
          itemBuilder: (c, i) => Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 6),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: colorPrimario.withOpacity(0.06),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.landscape,
                        color: colorPrimario,
                        size: 36,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        list[i]['name'],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: colorPrimario,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(Icons.location_on,
                              size: 10, color: colorAcentoOscuro),
                          const SizedBox(width: 4),
                          const Text(
                            "Sitio Turístico",
                            style: TextStyle(fontSize: 10, color: Colors.grey),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ======================== CIUDADES DEL MUNDO ========================
class WorldCitiesPage extends StatefulWidget {
  const WorldCitiesPage({super.key});
  @override
  State<WorldCitiesPage> createState() => _WorldCitiesPageState();
}

class _WorldCitiesPageState extends State<WorldCitiesPage> {
  final TextEditingController _cityController = TextEditingController();
  Map<String, dynamic>? _weatherData;
  bool _isLoading = false;
  String _errorMessage =
      "Busca cualquier ciudad para ver sus métricas climáticas.";
  Future<void> _searchCityWeather(String cityName) async {
    if (cityName.trim().isEmpty) return;
    setState(() {
      _isLoading = true;
      _errorMessage = "";
      _weatherData = null;
    });
    try {
      final apiKey = "f3a0ea9d5692dc6302f38665f98fd0f9";
      final res = await http.get(
        Uri.parse(
          'https://api.openweathermap.org/data/2.5/weather?q=$cityName&units=metric&appid=$apiKey',
        ),
      );
      if (res.statusCode == 200) {
        setState(() {
          _weatherData = json.decode(res.body);
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = "Ciudad no encontrada. Verifica el nombre.";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = "Error de red al consultar el clima.";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: TextField(
              controller: _cityController,
              decoration: InputDecoration(
                hintText: "Buscar ciudad del mundo...",
                prefixIcon: const Icon(Icons.search, color: colorPrimario),
                suffixIcon: IconButton(
                  icon: const Icon(
                    Icons.arrow_forward,
                    color: colorPrimario,
                  ),
                  onPressed: () => _searchCityWeather(_cityController.text),
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 15,
                ),
              ),
              onSubmitted: _searchCityWeather,
            ),
          ),
          const SizedBox(height: 24),
          if (_isLoading) const Center(child: CircularProgressIndicator()),
          if (_errorMessage.isNotEmpty)
            Expanded(
              child: Center(
                child: Text(
                  _errorMessage,
                  style: const TextStyle(color: Colors.grey, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          if (_weatherData != null)
            Expanded(
              child: SingleChildScrollView(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.public,
                        size: 50,
                        color: colorPrimario,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _weatherData!['name'].toString().toUpperCase(),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: colorPrimario,
                        ),
                      ),
                      Text(
                        "País: ${_weatherData!['sys']['country']}",
                        style: const TextStyle(
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Divider(height: 32),
                      Text(
                        "${_weatherData!['main']['temp']}°C",
                        style: const TextStyle(
                          fontSize: 54,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        _weatherData!['weather'][0]['description']
                            .toString()
                            .toUpperCase(),
                        style: const TextStyle(
                          color: Colors.grey,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 24),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        childAspectRatio: 2.2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        children: [
                          _buildGridGuideItem(
                            Icons.water_drop,
                            "${_weatherData!['main']['humidity']}%",
                            "Humedad",
                          ),
                          _buildGridGuideItem(
                            Icons.air,
                            "${_weatherData!['wind']['speed']} m/s",
                            "Viento",
                          ),
                          _buildGridGuideItem(
                            Icons.device_thermostat,
                            "${_weatherData!['main']['temp_max']}°C",
                            "Máxima",
                          ),
                          _buildGridGuideItem(
                            Icons.compress,
                            "${_weatherData!['main']['pressure']} hPa",
                            "Presión",
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ======================== BARRANCABERMEJA ========================
class BarrancabermejaPage extends StatefulWidget {
  const BarrancabermejaPage({super.key});
  @override
  State<BarrancabermejaPage> createState() => _BarrancabermejaPageState();
}

class _BarrancabermejaPageState extends State<BarrancabermejaPage> {
  Map<String, dynamic>? _currentWeather;
  final List<Map<String, String>> _historyLog = [];
  bool _loading = true;
  Timer? _timer;
  int _countdown = 20;
  @override
  void initState() {
    super.initState();
    _fetchWeatherData();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        if (_countdown == 1) {
          _countdown = 20;
          _fetchWeatherData();
        } else {
          _countdown--;
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _fetchWeatherData() async {
    try {
      final apiKey = "f3a0ea9d5692dc6302f38665f98fd0f9";
      final currentRes = await http.get(
        Uri.parse(
          'https://api.openweathermap.org/data/2.5/weather?lat=7.04&lon=-73.84&units=metric&appid=$apiKey',
        ),
      );
      if (currentRes.statusCode == 200) {
        final data = json.decode(currentRes.body);
        setState(() {
          _currentWeather = data;
          _loading = false;
          String timeStamp = DateFormat('hh:mm:ss a').format(DateTime.now());
          _historyLog.insert(0, {
            'time': timeStamp,
            'temp': "${data['main']['temp']}°C",
            'humidity': "${data['main']['humidity']}%",
          });
          if (_historyLog.length > 15) _historyLog.removeLast();
        });
      }
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    final mainData = _currentWeather!['main'];
    final windData = _currentWeather!['wind'];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildLiveGuideBadge(),
              Text(
                "Refresco en: ${_countdown}s",
                style: const TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [colorPrimario, colorPrimarioOscuro],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "BARRANCABERMEJA",
                  style: TextStyle(
                    color: colorAcento,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${mainData['temp']}°C",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 46,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Icon(
                      Icons.thunderstorm,
                      color: colorAcento,
                      size: 48,
                    ),
                  ],
                ),
                Divider(height: 24, color: Colors.white.withOpacity(0.2)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildWeatherMetricWidget(
                      Icons.water_drop,
                      "${mainData['humidity']}%",
                      "HUMEDAD",
                    ),
                    _buildWeatherMetricWidget(
                      Icons.air,
                      "${windData['speed']} m/s",
                      "VIENTO",
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionHeaderTitle("REGISTRO HISTÓRICO (CADA 20 SEG)"),
          const SizedBox(height: 8),
          Container(
            height: 250,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 10,
                ),
              ],
            ),
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _historyLog.length,
              itemBuilder: (context, index) {
                final log = _historyLog[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 6.0,
                    horizontal: 8.0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.history,
                            size: 16,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(width: 8),
                          Text(
                            log['time']!,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          _buildMiniChip(log['temp']!, colorPrimario),
                          const SizedBox(width: 6),
                          _buildMiniChip(log['humidity']!, colorAcentoOscuro),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// ======================== ISS STATION ========================
class IssStationPage extends StatelessWidget {
  const IssStationPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.rocket_launch, size: 48, color: colorPrimario),
            SizedBox(height: 12),
            Text(
              "Módulo ISS Activo",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              "Sincronizando telemetría en segundo plano...",
              style: TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ======================== WIDGETS AUXILIARES ========================
Widget _buildGridGuideItem(IconData icon, String value, String label) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.02),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Row(
      children: [
        Icon(icon, color: colorPrimario, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget _buildImageGuideChip(String label, IconData icon) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      color: colorPrimario.withOpacity(0.05),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: colorPrimario),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: colorPrimario,
          ),
        ),
      ],
    ),
  );
}

// Antes en rojo llamativo; ahora en gris azulado neutro, consistente con la paleta
Widget _buildBorderCountryChip(String country) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    decoration: BoxDecoration(
      color: colorSecundario.withOpacity(0.06),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: colorSecundario.withOpacity(0.15)),
    ),
    child: Text(
      country,
      style: const TextStyle(
        color: colorSecundario,
        fontWeight: FontWeight.bold,
        fontSize: 12,
      ),
    ),
  );
}

Widget _buildSectionHeaderTitle(String title) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 10.0),
    child: Text(
      title,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: colorPrimario,
        letterSpacing: 0.5,
      ),
    ),
  );
}

// Antes verde brillante; ahora verde apagado — el color sigue indicando "en línea"
Widget _buildLiveGuideBadge() {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: const Color(0xFF2E7D32),
      borderRadius: BorderRadius.circular(12),
    ),
    child: const Row(
      children: [
        Icon(Icons.g_mobiledata, color: Colors.white, size: 18),
        Text(
          "IOT ONLINE",
          style: TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}

Widget _buildWeatherMetricWidget(IconData icon, String value, String label) {
  return Column(
    children: [
      Icon(icon, color: colorAcento, size: 22),
      const SizedBox(height: 4),
      Text(
        value,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
      Text(label, style: const TextStyle(color: Colors.white60, fontSize: 10)),
    ],
  );
}
