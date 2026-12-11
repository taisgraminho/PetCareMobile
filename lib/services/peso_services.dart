import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/regist_peso.dart';

class RegistroPesoService {
  static const String _storageKey = 'registros_peso';

  Future<List<RegistroPeso>> getRegistrosPorPet(String petId) async {
    final prefs = await SharedPreferences.getInstance();
    final dados = prefs.getString(_storageKey);

    if (dados == null || dados.isEmpty) return [];

    final List<dynamic> lista = jsonDecode(dados);

    final registros = lista
        .map((item) => RegistroPeso.fromMap(Map<String, dynamic>.from(item)))
        .where((registro) => registro.petId == petId)
        .toList();

    registros.sort((a, b) => a.data.compareTo(b.data));

    return registros;
  }

  Future<void> addRegistro(RegistroPeso registro) async {
    final prefs = await SharedPreferences.getInstance();
    final dados = prefs.getString(_storageKey);

    final List<dynamic> lista = dados == null || dados.isEmpty
        ? []
        : jsonDecode(dados);

    lista.add(registro.toMap());

    await prefs.setString(_storageKey, jsonEncode(lista));
  }

  Future<void> deleteRegistro(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final dados = prefs.getString(_storageKey);

    if (dados == null || dados.isEmpty) return;

    final List<dynamic> lista = jsonDecode(dados);

    lista.removeWhere((item) => item['id'] == id);

    await prefs.setString(_storageKey, jsonEncode(lista));
  }

  Future<void> inicializarPeso(String petId, double peso, DateTime data) async {
    final registros = await getRegistrosPorPet(petId);

    if (registros.isNotEmpty) return;

    await addRegistro(
      RegistroPeso(
        id: '${petId}_inicial',
        petId: petId,
        peso: peso,
        data: data,
      ),
    );
  }
}
