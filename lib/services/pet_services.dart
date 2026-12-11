import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/pet.dart';

class PetService {
  static const String _storageKey = 'pets';

  // consulta todos os pets salvos
  Future<List<Pet>> getPets() async {
    final prefs = await SharedPreferences.getInstance();

    final String? dados = prefs.getString(_storageKey);

    if (dados == null || dados.isEmpty) {
      return [];
    }

    final List<dynamic> lista = jsonDecode(dados);

    return lista.map((item) {
      return Pet.fromMap(Map<String, dynamic>.from(item));
    }).toList();
  }

  // salva localmente
  Future<void> _savePets(List<Pet> pets) async {
    final prefs = await SharedPreferences.getInstance();

    final String dados = jsonEncode(pets.map((pet) => pet.toMap()).toList());

    await prefs.setString(_storageKey, dados);
  }

  // cadastra um novo pet
  Future<void> addPet(Pet pet) async {
    final pets = await getPets();

    pets.add(pet);

    await _savePets(pets);
  }

  // atualiza um pet existente
  Future<void> updatePet(Pet petAtualizado) async {
    final pets = await getPets();

    final index = pets.indexWhere((pet) => pet.id == petAtualizado.id);

    if (index == -1) {
      throw Exception('Pet não encontrado.');
    }

    pets[index] = petAtualizado;

    await _savePets(pets);
  }

  // exclui um pet
  Future<void> deletePet(String id) async {
    final pets = await getPets();

    pets.removeWhere((pet) => pet.id == id);

    await _savePets(pets);
  }
}
