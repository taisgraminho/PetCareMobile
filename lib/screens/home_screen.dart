import 'package:flutter/material.dart';
import 'package:petcare/services/pet_services.dart';
import '../models/pet.dart';
import '../widgets/pet_card.dart';
import 'pet_screen.dart';
import 'pet_details.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PetService _petService = PetService();
  final TextEditingController _searchController = TextEditingController();

  List<Pet> _pets = [];
  bool _carregando = true;
  String _pesquisa = '';

  @override
  void initState() {
    super.initState();
    _carregarPets();
  }

  Future<void> _carregarPets() async {
    try {
      final pets = await _petService.getPets();

      if (!mounted) return;

      setState(() {
        _pets = pets;
        _carregando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _carregando = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao carregar os pets.')),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final petsFiltrados = _pets.where((pet) {
      return pet.nome.toLowerCase().contains(_pesquisa.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('PetCare 🐾')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Pesquisar pet...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (valor) {
                setState(() {
                  _pesquisa = valor;
                });
              },
            ),
          ),
          Expanded(
            child: _carregando
                ? const Center(child: CircularProgressIndicator())
                : petsFiltrados.isEmpty
                ? const Center(child: Text('Nenhum pet cadastrado.'))
                : ListView.builder(
                    itemCount: petsFiltrados.length,
                    itemBuilder: (context, index) {
                      final pet = petsFiltrados[index];

                      return PetCard(pet: pet, onTap: () async{
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PetDetailsScreen(pet: pet),
                          ),
                        );
                        _carregarPets();
                      });
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final resultado = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const PetFormScreen(),
            ),
          );

          if (resultado == true) {
            _carregarPets();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
