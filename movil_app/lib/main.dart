import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

// --- Configuración ---
const String baseUrl = "http://192.168.1.84:8000";

// --- Tema y Colores ---
const Color kPrimaryColor = Color(0xFF1E3A8A);
const Color kAccentColor = Color(0xFFFF6B00);
const Color kBackgroundColor = Color(0xFFF3F4F6);

void main() => runApp(const PaquexpressApp());

class PaquexpressApp extends StatelessWidget {
  const PaquexpressApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Paquexpress',
      theme: ThemeData(
        primaryColor: kPrimaryColor,
        scaffoldBackgroundColor: kBackgroundColor,
        colorScheme: ColorScheme.fromSwatch().copyWith(
          primary: kPrimaryColor,
          secondary: kAccentColor,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: kPrimaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kPrimaryColor,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          ),
        ),
      ),
      home: const LoginPage(),
    );
  }
}

// --- Pantalla de Inicio de Sesión ---
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _u = TextEditingController();
  final _p = TextEditingController();
  bool _load = false;

  Future<void> _login() async {
    setState(() => _load = true);
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/login/'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"username": _u.text, "password": _p.text}),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('user_id', data['user_id']);
        await prefs.setString('full_name', data['full_name']);

        if (!mounted) return;

        if (data['rol'] == 'admin') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const AdminDashboard()),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const AgentDashboard()),
          );
        }
      } else {
        _msg("Credenciales incorrectas");
      }
    } catch (e) {
      _msg("Error de conexión: $e");
    } finally {
      setState(() => _load = false);
    }
  }

  void _msg(String m) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(m),
      backgroundColor: Colors.redAccent,
      behavior: SnackBarBehavior.floating,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimaryColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.all_inbox_rounded,
                    size: 60,
                    color: kAccentColor,
                  ),
                ),
                const SizedBox(height: 30),
                const Text(
                  "PAQUEXPRESS",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 1.5,
                  ),
                ),
                const Text(
                  "Logística Inteligente",
                  style: TextStyle(fontSize: 16, color: Colors.white70),
                ),
                const SizedBox(height: 50),

                Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      TextField(
                        controller: _u,
                        decoration: InputDecoration(
                          labelText: "Usuario",
                          prefixIcon: const Icon(Icons.person_outline),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          filled: true,
                          fillColor: kBackgroundColor,
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: _p,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: "Contraseña",
                          prefixIcon: const Icon(Icons.lock_outline),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          filled: true,
                          fillColor: kBackgroundColor,
                        ),
                      ),
                      const SizedBox(height: 30),
                      _load
                          ? const CircularProgressIndicator(
                              color: kPrimaryColor,
                            )
                          : SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _login,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: kAccentColor,
                                ),
                                child: const Text(
                                  "INICIAR SESIÓN",
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                const Text(
                  "v2.5.0 - Enterprise Build",
                  style: TextStyle(color: Colors.white30, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// --- Utilidades Globales ---

Future<void> _abrirMapaDireccion(String direccion) async {
  final Uri url = Uri.parse(
    "https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(direccion)}",
  );
  if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
    throw Exception('No se pudo abrir el mapa');
  }
}

Future<void> _cerrarSesion(BuildContext context) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.clear();
  if (!context.mounted) return;
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (_) => const LoginPage()),
    (r) => false,
  );
}

// --- Pantalla: Selección de Ubicación en Mapa ---
class SeleccionarUbicacionPage extends StatefulWidget {
  const SeleccionarUbicacionPage({super.key});

  @override
  State<SeleccionarUbicacionPage> createState() =>
      _SeleccionarUbicacionPageState();
}

class _SeleccionarUbicacionPageState extends State<SeleccionarUbicacionPage> {
  LatLng _centro = const LatLng(20.5888, -100.3899);
  LatLng? _seleccion;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Fijar Punto de Entrega"),
        actions: [
          if (_seleccion != null)
            IconButton(
              icon: const Icon(
                Icons.check_circle,
                size: 30,
                color: kAccentColor,
              ),
              onPressed: () => Navigator.pop(context, _seleccion),
            ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: _centro,
              initialZoom: 13.0,
              onTap: (tapPosition, point) => setState(() => _seleccion = point),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.paquexpress.app',
              ),
              if (_seleccion != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _seleccion!,
                      width: 80,
                      height: 80,
                      child: const Icon(
                        Icons.location_on,
                        color: kAccentColor,
                        size: 50,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          if (_seleccion == null)
            Positioned(
              bottom: 30,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    const BoxShadow(blurRadius: 10, color: Colors.black26),
                  ],
                ),
                child: const Row(
                  children: [
                    Icon(Icons.touch_app, color: kPrimaryColor),
                    SizedBox(width: 10),
                    Expanded(child: Text("Toca el mapa para fijar el destino")),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// --- Pantalla: Visualización de Mapa y Ruta ---
class MapaPage extends StatefulWidget {
  final LatLng inicio;
  final LatLng destino;
  final String titulo;
  final bool esRuta;

  const MapaPage({
    super.key,
    required this.inicio,
    required this.destino,
    required this.titulo,
    this.esRuta = true,
  });

  @override
  State<MapaPage> createState() => _MapaPageState();
}

class _MapaPageState extends State<MapaPage> {
  List<LatLng> _ruta = [];

  @override
  void initState() {
    super.initState();
    if (widget.esRuta) _calcularRuta();
  }

  Future<void> _calcularRuta() async {
    try {
      final url = Uri.parse(
        "https://router.project-osrm.org/route/v1/driving/${widget.inicio.longitude},${widget.inicio.latitude};${widget.destino.longitude},${widget.destino.latitude}?geometries=geojson",
      );
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final coords = data['routes'][0]['geometry']['coordinates'] as List;
        setState(() => _ruta = coords.map((c) => LatLng(c[1], c[0])).toList());
      }
    } catch (e) {
      print("Error ruta: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.titulo)),
      body: FlutterMap(
        options: MapOptions(initialCenter: widget.inicio, initialZoom: 13.0),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.paquexpress.app',
          ),
          if (widget.esRuta && _ruta.isNotEmpty)
            PolylineLayer(
              polylines: [
                Polyline(points: _ruta, strokeWidth: 5.0, color: kPrimaryColor),
              ],
            ),
          MarkerLayer(
            markers: [
              Marker(
                point: widget.inicio,
                width: 80,
                height: 80,
                child: const Icon(
                  Icons.local_shipping,
                  color: kPrimaryColor,
                  size: 40,
                ),
              ),
              Marker(
                point: widget.destino,
                width: 80,
                height: 80,
                child: const Icon(
                  Icons.location_on,
                  color: kAccentColor,
                  size: 40,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// --- Dashboard: Agente ---
class AgentDashboard extends StatefulWidget {
  const AgentDashboard({super.key});
  @override
  State<AgentDashboard> createState() => _AgentDashboardState();
}

class _AgentDashboardState extends State<AgentDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  List<dynamic> _paquetes = [];
  bool _loading = true;
  String _name = "";
  Timer? _timerUbicacion;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _loadData();
    _iniciarRastreo();
  }

  @override
  void dispose() {
    _timerUbicacion?.cancel();
    super.dispose();
  }

  void _iniciarRastreo() {
    _timerUbicacion = Timer.periodic(const Duration(seconds: 30), (
      timer,
    ) async {
      final pos = await _obtenerPosicion();
      if (pos != null) _enviarUbicacion(pos);
    });
  }

  Future<Position?> _obtenerPosicion() async {
    LocationPermission p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied)
      p = await Geolocator.requestPermission();
    if (p == LocationPermission.denied || p == LocationPermission.deniedForever)
      return null;
    return await Geolocator.getCurrentPosition();
  }

  Future<void> _enviarUbicacion(Position pos) async {
    final prefs = await SharedPreferences.getInstance();
    final uid = prefs.getInt('user_id');
    if (uid == null) return;
    try {
      await http.post(
        Uri.parse('$baseUrl/agente/ubicacion/'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": uid,
          "lat": pos.latitude,
          "lon": pos.longitude,
        }),
      );
    } catch (e) {
      print("Error enviando ubicación: $e");
    }
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final uid = prefs.getInt('user_id');
    _name = prefs.getString('full_name') ?? "";
    try {
      final res = await http.get(Uri.parse('$baseUrl/mis_paquetes/$uid'));
      if (res.statusCode == 200) {
        setState(() {
          _paquetes = jsonDecode(res.body);
          _loading = false;
        });
      }
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Future<void> _marcarVisto(int id) async {
    await http.put(Uri.parse('$baseUrl/paquete/$id/visto'));
  }

  @override
  Widget build(BuildContext context) {
    final pendientes = _paquetes
        .where((p) => p['estado'] == 'pendiente')
        .toList();
    final historial = _paquetes
        .where((p) => p['estado'] == 'entregado')
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            const Text(
              "Ruta del Día",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              _name,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w300),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => _cerrarSesion(context),
            icon: const Icon(Icons.power_settings_new),
          ),
        ],
        bottom: TabBar(
          controller: _tab,
          indicatorColor: kAccentColor,
          indicatorWeight: 4,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: const [
            Tab(text: "POR ENTREGAR"),
            Tab(text: "COMPLETADOS"),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tab,
              children: [
                _listaPaquetes(pendientes, true),
                _listaPaquetes(historial, false),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _loadData,
        backgroundColor: kAccentColor,
        child: const Icon(Icons.sync),
      ),
    );
  }

  Widget _listaPaquetes(List<dynamic> lista, bool esPendiente) {
    if (lista.isEmpty)
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 60, color: Colors.grey[300]),
            const SizedBox(height: 10),
            Text(
              "No hay paquetes aquí",
              style: TextStyle(color: Colors.grey[500]),
            ),
          ],
        ),
      );

    return ListView.builder(
      padding: const EdgeInsets.all(15),
      itemCount: lista.length,
      itemBuilder: (ctx, i) {
        final p = lista[i];
        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: Colors.white,
          margin: const EdgeInsets.only(bottom: 15),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: esPendiente
                ? () async {
                    _marcarVisto(p['paquete_id']);
                    final res = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EntregaPage(paquete: p),
                      ),
                    );
                    if (res == true) _loadData();
                  }
                : null,
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: esPendiente ? Colors.blue[50] : Colors.green[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      esPendiente
                          ? Icons.inventory_2_outlined
                          : Icons.verified_outlined,
                      color: esPendiente ? kPrimaryColor : Colors.green,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p['tracking_number'],
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: p['visto'] ? Colors.grey[700] : Colors.black,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          p['direccion_entrega'],
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (esPendiente)
                    IconButton(
                      icon: const Icon(Icons.map, color: kAccentColor),
                      onPressed: () async {
                        final miPos = await _obtenerPosicion();
                        if (miPos != null && context.mounted) {
                          double dLat = p['dest_lat'] != null
                              ? double.parse(p['dest_lat'].toString())
                              : 20.59;
                          double dLon = p['dest_lon'] != null
                              ? double.parse(p['dest_lon'].toString())
                              : -100.39;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MapaPage(
                                titulo: "Ruta Sugerida",
                                inicio: LatLng(miPos.latitude, miPos.longitude),
                                destino: LatLng(dLat, dLon),
                                esRuta: true,
                              ),
                            ),
                          );
                        }
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// --- Pantalla: Confirmación de Entrega ---
class EntregaPage extends StatefulWidget {
  final dynamic paquete;
  const EntregaPage({super.key, required this.paquete});
  @override
  State<EntregaPage> createState() => _EntregaPageState();
}

class _EntregaPageState extends State<EntregaPage> {
  File? _img;
  bool _sending = false;
  final _picker = ImagePicker();
  Position? _posicionActual;
  String _mensajeGPS = "Localizando...";

  @override
  void initState() {
    super.initState();
    _obtenerGPS();
  }

  Future<void> _obtenerGPS() async {
    try {
      LocationPermission p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied)
        p = await Geolocator.requestPermission();
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _posicionActual = pos;
        _mensajeGPS = "Ubicación Confirmada";
      });
    } catch (e) {
      setState(() => _mensajeGPS = "Error de GPS");
    }
  }

  Future<void> _send() async {
    if (_img == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("📸 ¡Falta la foto de evidencia!")),
      );
      return;
    }
    if (_posicionActual == null) {
      await _obtenerGPS();
      if (_posicionActual == null) return;
    }

    setState(() => _sending = true);

    try {
      var req = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/completar_entrega/'),
      );
      req.fields['paquete_id'] = widget.paquete['paquete_id'].toString();
      req.fields['latitud'] = _posicionActual!.latitude.toString();
      req.fields['longitud'] = _posicionActual!.longitude.toString();
      req.files.add(await http.MultipartFile.fromPath('file', _img!.path));

      var res = await req.send();
      if (res.statusCode == 200) {
        if (!mounted) return;
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("✅ Entrega finalizada con éxito"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Detalles de Entrega")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.person_pin_circle,
                    size: 40,
                    color: kPrimaryColor,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.paquete['destinatario'],
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    widget.paquete['direccion_entrega'],
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 15),
                  OutlinedButton.icon(
                    onPressed: () => _abrirMapaDireccion(
                      widget.paquete['direccion_entrega'],
                    ),
                    icon: const Icon(Icons.turn_right),
                    label: const Text("Navegar con Waze/Maps"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: kPrimaryColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            const Text(
              "EVIDENCIA DIGITAL",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 15),

            GestureDetector(
              onTap: () async {
                final f = await _picker.pickImage(
                  source: ImageSource.camera,
                  imageQuality: 40,
                );
                if (f != null) setState(() => _img = File(f.path));
              },
              child: Container(
                height: 220,
                decoration: BoxDecoration(
                  color: _img == null ? Colors.white : Colors.black,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _img == null ? kPrimaryColor : Colors.transparent,
                    width: 2,
                    style: BorderStyle.solid,
                  ),
                  image: _img != null
                      ? DecorationImage(
                          image: FileImage(_img!),
                          fit: BoxFit.cover,
                        )
                      : null,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: _img == null
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.camera_alt_outlined,
                            size: 50,
                            color: kPrimaryColor,
                          ),
                          SizedBox(height: 10),
                          Text(
                            "Toca para capturar evidencia",
                            style: TextStyle(
                              color: kPrimaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      )
                    : null,
              ),
            ),

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              decoration: BoxDecoration(
                color: _posicionActual != null
                    ? Colors.green[50]
                    : Colors.orange[50],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    _posicionActual != null
                        ? Icons.gps_fixed
                        : Icons.gps_not_fixed,
                    size: 20,
                    color: _posicionActual != null
                        ? Colors.green
                        : Colors.orange,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _mensajeGPS,
                    style: TextStyle(
                      color: _posicionActual != null
                          ? Colors.green[800]
                          : Colors.orange[800],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            _sending
                ? const Center(
                    child: CircularProgressIndicator(color: kAccentColor),
                  )
                : ElevatedButton.icon(
                    onPressed: (_img != null && _posicionActual != null)
                        ? _send
                        : null,
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text("FINALIZAR ENTREGA"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kAccentColor,
                      disabledBackgroundColor: Colors.grey[300],
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

// --- Dashboard: Administrador ---
class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});
  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  List<dynamic> _allPaquetes = [];

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _loadAll();
  }

  Future<void> _loadAll() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/admin/paquetes/'));
      if (res.statusCode == 200) {
        setState(() => _allPaquetes = jsonDecode(res.body));
      }
    } catch (e) {
      print("Error admin: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final entregados = _allPaquetes
        .where((p) => p['estado'] == 'entregado')
        .toList();
    final pendientes = _allPaquetes
        .where((p) => p['estado'] == 'pendiente')
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Panel de Control"),
        actions: [
          IconButton(
            onPressed: () => _cerrarSesion(context),
            icon: const Icon(Icons.power_settings_new),
          ),
        ],
        bottom: TabBar(
          controller: _tab,
          indicatorColor: kAccentColor,
          tabs: const [
            Tab(icon: Icon(Icons.timelapse), text: "EN TRÁNSITO"),
            Tab(icon: Icon(Icons.done_all), text: "ENTREGADOS"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [_listaAdmin(pendientes), _listaAdmin(entregados)],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final res = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AsignarPaquetePage()),
          );
          if (res == true) _loadAll();
        },
        label: const Text("NUEVO ENVÍO"),
        icon: const Icon(Icons.add_box),
        backgroundColor: kPrimaryColor,
      ),
    );
  }

  Widget _listaAdmin(List<dynamic> lista) {
    if (lista.isEmpty)
      return const Center(
        child: Text(
          "Sin actividad reciente",
          style: TextStyle(color: Colors.grey),
        ),
      );
    return ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: lista.length,
      itemBuilder: (ctx, i) {
        final p = lista[i];
        bool entregado = p['estado'] == 'entregado';
        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: Colors.white,
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 10,
            ),
            leading: CircleAvatar(
              backgroundColor: entregado
                  ? Colors.green[100]
                  : Colors.orange[100],
              child: Icon(
                entregado ? Icons.check : Icons.local_shipping,
                color: entregado ? Colors.green : Colors.orange,
              ),
            ),
            title: Text(
              p['tracking_number'],
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Agente: ${p['usuario']['full_name']}"),
                if (!entregado)
                  Text(
                    p['visto']
                        ? "• Visto por agente"
                        : "• Pendiente de lectura",
                    style: TextStyle(
                      fontSize: 12,
                      color: p['visto'] ? Colors.blue : Colors.grey,
                    ),
                  ),
              ],
            ),
            trailing: IconButton(
              icon: Icon(
                entregado ? Icons.visibility : Icons.gps_fixed,
                color: kPrimaryColor,
              ),
              onPressed: () {
                if (!entregado) {
                  final latAgente = p['usuario']['lat_actual'];
                  final lonAgente = p['usuario']['lon_actual'];
                  if (latAgente != null && lonAgente != null) {
                    double destLat = p['dest_lat'] != null
                        ? double.parse(p['dest_lat'].toString())
                        : 20.59;
                    double destLon = p['dest_lon'] != null
                        ? double.parse(p['dest_lon'].toString())
                        : -100.39;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MapaPage(
                          titulo: "Monitoreo en Vivo",
                          inicio: LatLng(
                            double.parse(latAgente.toString()),
                            double.parse(lonAgente.toString()),
                          ),
                          destino: LatLng(destLat, destLon),
                          esRuta: false,
                        ),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Agente fuera de línea (Sin GPS)"),
                      ),
                    );
                  }
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetallePaquetePage(paquete: p),
                    ),
                  );
                }
              },
            ),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => DetallePaquetePage(paquete: p)),
            ),
          ),
        );
      },
    );
  }
}

// --- Pantalla: Asignar Paquete ---
class AsignarPaquetePage extends StatefulWidget {
  const AsignarPaquetePage({super.key});
  @override
  State<AsignarPaquetePage> createState() => _AsignarPaquetePageState();
}

class _AsignarPaquetePageState extends State<AsignarPaquetePage> {
  final _track = TextEditingController();
  final _dest = TextEditingController();
  final _dir = TextEditingController();
  List<dynamic> _agentes = [];
  int? _selectedUser;
  LatLng? _ubicacionDestino;

  @override
  void initState() {
    super.initState();
    _loadAgentes();
  }

  Future<void> _loadAgentes() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/admin/agentes/'));
      setState(() => _agentes = jsonDecode(res.body));
    } catch (e) {
      print(e);
    }
  }

  Future<void> _crear() async {
    if (_selectedUser == null || _ubicacionDestino == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Completa todos los campos y selecciona ubicación"),
        ),
      );
      return;
    }

    await http.post(
      Uri.parse('$baseUrl/admin/asignar/'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "tracking_number": _track.text,
        "destinatario": _dest.text,
        "direccion_entrega": _dir.text,
        "user_id": _selectedUser,
        "dest_lat": _ubicacionDestino!.latitude,
        "dest_lon": _ubicacionDestino!.longitude,
      }),
    );
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Registrar Nuevo Envío")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _track,
              decoration: const InputDecoration(
                labelText: "Número de Rastreo (ID)",
                prefixIcon: Icon(Icons.qr_code),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _dest,
              decoration: const InputDecoration(
                labelText: "Nombre del Cliente",
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _dir,
              decoration: const InputDecoration(
                labelText: "Dirección Escrita",
                prefixIcon: Icon(Icons.home),
              ),
            ),
            const SizedBox(height: 25),

            InkWell(
              onTap: () async {
                final resultado = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SeleccionarUbicacionPage(),
                  ),
                );
                if (resultado != null && resultado is LatLng)
                  setState(() => _ubicacionDestino = resultado);
              },
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _ubicacionDestino == null
                      ? Colors.grey[200]
                      : Colors.green[50],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: _ubicacionDestino == null
                        ? Colors.transparent
                        : Colors.green,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.map,
                      color: _ubicacionDestino == null
                          ? Colors.grey
                          : Colors.green,
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Text(
                        _ubicacionDestino == null
                            ? "Toca para fijar ubicación en mapa"
                            : "Ubicación fijada correctamente",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _ubicacionDestino == null
                              ? Colors.grey[600]
                              : Colors.green[800],
                        ),
                      ),
                    ),
                    if (_ubicacionDestino != null)
                      const Icon(Icons.check_circle, color: Colors.green),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),
            DropdownButtonFormField<int>(
              decoration: const InputDecoration(
                labelText: "Asignar a Agente",
                prefixIcon: Icon(Icons.badge),
              ),
              items: _agentes
                  .map<DropdownMenuItem<int>>(
                    (a) => DropdownMenuItem(
                      value: a['user_id'],
                      child: Text(a['full_name']),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _selectedUser = v),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _crear,
              child: const Text("CREAR ORDEN DE ENVÍO"),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Pantalla: Detalle de Paquete ---
class DetallePaquetePage extends StatelessWidget {
  final dynamic paquete;
  const DetallePaquetePage({super.key, required this.paquete});

  @override
  Widget build(BuildContext context) {
    bool entregado = paquete['estado'] == 'entregado';
    bool tieneCoordenadas =
        paquete['latitud'] != null && paquete['longitud'] != null;

    return Scaffold(
      appBar: AppBar(title: Text(paquete['tracking_number'])),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _infoCard(
            "Estado Actual",
            paquete['estado'].toString().toUpperCase(),
            entregado ? Colors.green : Colors.orange,
            Icons.info,
          ),
          _infoCard(
            "Agente",
            paquete['usuario']['full_name'],
            Colors.black87,
            Icons.badge,
          ),
          _infoCard(
            "Cliente",
            paquete['destinatario'],
            Colors.black87,
            Icons.person,
          ),
          _infoCard(
            "Dirección",
            paquete['direccion_entrega'],
            Colors.black54,
            Icons.place,
          ),

          if (entregado) ...[
            const Divider(height: 40),
            const Text(
              "EVIDENCIA DE ENTREGA",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 15),
            if (paquete['ruta_foto'] != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.network(
                  '$baseUrl/${paquete['ruta_foto']}',
                  height: 300,
                  fit: BoxFit.cover,
                  errorBuilder: (c, e, s) => Container(
                    height: 200,
                    color: Colors.grey[200],
                    child: const Center(child: Text("Foto no disponible")),
                  ),
                ),
              ),
            const SizedBox(height: 20),
            if (tieneCoordenadas)
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MapaPage(
                        titulo: "Punto de Entrega Real",
                        inicio: LatLng(
                          double.parse(paquete['latitud'].toString()),
                          double.parse(paquete['longitud'].toString()),
                        ),
                        destino: LatLng(
                          double.parse(paquete['latitud'].toString()),
                          double.parse(paquete['longitud'].toString()),
                        ),
                        esRuta: false,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: kPrimaryColor,
                  side: const BorderSide(color: kPrimaryColor),
                ),
                icon: const Icon(Icons.location_on),
                label: const Text("VER UBICACIÓN DE ENTREGA"),
              )
            else
              const Padding(
                padding: EdgeInsets.all(10),
                child: Text(
                  "Sin ubicación GPS registrada para esta entrega antigua.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.red),
                ),
              ),
          ] else
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.pending_actions,
                      size: 50,
                      color: Colors.grey[300],
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "En proceso de entrega...",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _infoCard(String label, String val, Color color, IconData icon) {
    return Card(
      elevation: 0,
      color: Colors.grey[50],
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: kPrimaryColor),
        title: Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        subtitle: Text(
          val,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }
}