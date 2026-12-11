import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/cuidado.dart';

class CuidadoService {
  static const String _storageKey = 'cuidados';

  Future<List<Cuidado>> getCuidados() async {
    final prefs = await SharedPreferences.getInstance();

    final String? dados = prefs.getString(_storageKey);

    if (dados == null || dados.isEmpty) {
      return [];
    }

    final List<dynamic> lista = jsonDecode(dados);

    return lista.map((item) {
      return Cuidado.fromMap(Map<String, dynamic>.from(item));
    }).toList();
  }

  Future<void> _saveCuidados(List<Cuidado> cuidados) async {
    final prefs = await SharedPreferences.getInstance();

    final String dados = jsonEncode(
      cuidados.map((cuidado) => cuidado.toMap()).toList(),
    );

    await prefs.setString(_storageKey, dados);
  }

  Future<void> addCuidado(Cuidado cuidado) async {
    final cuidados = await getCuidados();

    cuidados.add(cuidado);

    await _saveCuidados(cuidados);
  }

  Future<void> updateCuidado(Cuidado cuidadoAtualizado) async {
    final cuidados = await getCuidados();

    final index = cuidados.indexWhere(
      (cuidado) => cuidado.id == cuidadoAtualizado.id,
    );

    if (index == -1) {
      throw Exception('Cuidado não encontrado.');
    }

    cuidados[index] = cuidadoAtualizado;

    await _saveCuidados(cuidados);
  }

  Future<void> deleteCuidado(String id) async {
    final cuidados = await getCuidados();

    cuidados.removeWhere((cuidado) => cuidado.id == id);

    await _saveCuidados(cuidados);
  }

  Future<List<Cuidado>> getCuidadosPorPet(String petId) async {
    final cuidados = await getCuidados();

    return cuidados.where((cuidado) => cuidado.petId == petId).toList()
      ..sort((a, b) => a.data.compareTo(b.data));
  }

  // exclui os cuidados vinculados a um pet removido
  Future<void> deleteCuidadosPorPet(String petId) async {
    final cuidados = await getCuidados();

    cuidados.removeWhere((cuidado) => cuidado.petId == petId);

    await _saveCuidados(cuidados);
  }
}
