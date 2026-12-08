import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Pour Microsoft Edge / Web / Windows Desktop
  static const String baseUrl = 'http://127.0.0.1:8000';

  // --- LECTURE (GET) DES DONNÉES DEPUIS POSTGRESQL ---

  static Future<List<dynamic>> getAteliers() async {
    final res = await http.get(Uri.parse('$baseUrl/workshops/'));
    if (res.statusCode == 200) {
      return jsonDecode(res.body) as List<dynamic>;
    }
    throw Exception('Erreur chargement ateliers (${res.statusCode})');
  }

  static Future<List<dynamic>> getLignes() async {
    final res = await http.get(Uri.parse('$baseUrl/workshops/lines'));
    if (res.statusCode == 200) {
      return jsonDecode(res.body) as List<dynamic>;
    }
    throw Exception('Erreur chargement lignes (${res.statusCode})');
  }

  static Future<List<dynamic>> getPostes() async {
    final res = await http.get(Uri.parse('$baseUrl/workshops/posts'));
    if (res.statusCode == 200) {
      return jsonDecode(res.body) as List<dynamic>;
    }
    throw Exception('Erreur chargement postes (${res.statusCode})');
  }

  static Future<List<dynamic>> getChecklistsByPoste(int posteId) async {
    final res = await http.get(
      Uri.parse('$baseUrl/workshops/posts/$posteId/checklists'),
    );
    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body);
      if (decoded is List) return decoded;
      if (decoded is Map<String, dynamic>) {
        return (decoded['checklists'] as List<dynamic>? ?? []);
      }
    }
    throw Exception('Erreur chargement checklists (${res.statusCode})');
  }

  static Future<List<dynamic>> getOperatorsByPoste(int posteId) async {
    final res = await http.get(
      Uri.parse('$baseUrl/workshops/posts/$posteId/operators'),
    );
    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body);
      if (decoded is List) return decoded;
      if (decoded is Map<String, dynamic>) {
        return (decoded['operateurs'] as List<dynamic>? ?? []);
      }
    }
    throw Exception('Erreur chargement opérateurs (${res.statusCode})');
  }

  static Future<List<dynamic>> getUsers({String? role}) async {
    final uri = (role != null && role.trim().isNotEmpty)
        ? Uri.parse('$baseUrl/users?role=${Uri.encodeComponent(role.trim())}')
        : Uri.parse('$baseUrl/users');
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      return jsonDecode(res.body) as List<dynamic>;
    }
    throw Exception('Erreur chargement utilisateurs (${res.statusCode})');
  }

  // --- CRÉATION (POST) ---

  static Future<bool> creerAtelier({
    required String nom,
    String? description,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/workshops/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nom': nom,
        'description': description,
      }),
    );
    return res.statusCode == 201;
  }

  static Future<bool> creerLigne({
    required String nom,
    required int atelierId,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/workshops/lines'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nom': nom,
        'atelier_id': atelierId,
      }),
    );
    return res.statusCode == 201;
  }

  static Future<bool> creerPoste({
    required String nom,
    required int ligneId,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/workshops/posts'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nom': nom,
        'ligne_id': ligneId,
      }),
    );
    return res.statusCode == 201;
  }

  static Future<bool> creerUser({
    required String username,
    required String password,
    required String role,
    int? posteId,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/users'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'password': password,
        'role': role,
        'poste_id': posteId,
      }),
    );
    return res.statusCode == 201 || res.statusCode == 200;
  }

  // Conservé si utilisé dans un autre écran existant
  static Future<bool> creerZone({
    required String code,
    required String nom,
    required String description,
    required String responsable,
    required String statut,
    required String token,
  }) async {
    final url = Uri.parse('$baseUrl/ateliers/zones');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'code': code.isEmpty ? null : code,
          'nom': nom,
          'description': description.isEmpty ? null : description,
          'responsable': responsable.isEmpty ? null : responsable,
          'statut': statut,
        }),
      );
      return response.statusCode == 201;
    } catch (e) {
      print('Erreur de connexion réseau : $e');
      return false;
    }
  }

  // --- LIAISON OPÉRATEUR & CHECKLIST <-> POSTE ---

  static Future<bool> affecterOperateurAuPoste({
    required int userId,
    required int posteId,
  }) async {
    final res = await http.put(
      Uri.parse('$baseUrl/users/$userId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'poste_id': posteId}),
    );
    return res.statusCode == 200 || res.statusCode == 201;
  }

  static Future<bool> lierChecklistAuPoste({
    required int checklistId,
    required int posteId,
  }) async {
    final res = await http.put(
      Uri.parse('$baseUrl/checklists/$checklistId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'poste_id': posteId}),
    );
    return res.statusCode == 200 || res.statusCode == 201;
  }
}
