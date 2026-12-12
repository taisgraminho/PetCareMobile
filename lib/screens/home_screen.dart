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

  static const Color roxo = Color(0xFF7656A5);
  static const Color fundo = Color(0xFFF8F6FB);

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

  Future<void> _abrirCadastro() async {
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const PetFormScreen()),
    );

    if (!mounted) return;

    if (resultado == true) {
      _carregarPets();
    }
  }

  Future<void> _abrirDetalhes(Pet pet) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => PetDetailsScreen(pet: pet)),
    );

    if (!mounted) return;
    _carregarPets();
  }

  @override
  Widget build(BuildContext context) {
    final petsFiltrados = _pets.where((pet) {
      return pet.nome.toLowerCase().contains(_pesquisa.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: fundo,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                color: roxo,
                onRefresh: _carregarPets,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(11),
                                  decoration: BoxDecoration(
                                    color: roxo.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: const Icon(
                                    Icons.pets,
                                    color: roxo,
                                    size: 27,
                                  ),
                                ),
                                const SizedBox(width: 11),
                                const Expanded(
                                  child: Text(
                                    'PetCare',
                                    style: TextStyle(
                                      fontSize: 25,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF302642),
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: const Icon(
                                    Icons.favorite,
                                    color: Color(0xFFE58A9B),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 28),

                            const Text(
                              'Olá! 🐾',
                              style: TextStyle(
                                fontSize: 27,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF302642),
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Cuide de quem faz seus dias mais felizes.',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.black54,
                              ),
                            ),

                            const SizedBox(height: 22),

                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(19),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF896BB5),
                                    Color(0xFF68498F),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Seus companheiros',
                                          style: TextStyle(
                                            color: Colors.white70,
                                            fontSize: 13,
                                          ),
                                        ),
                                        const SizedBox(height: 7),
                                        Text(
                                          '${_pets.length} ${_pets.length == 1 ? 'pet cadastrado' : 'pets cadastrados'}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 21,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        const Text(
                                          'Todo cuidado é uma demonstração de amor.',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.favorite,
                                    color: Colors.white,
                                    size: 48,
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 25),

                            const Text(
                              'Encontre seu pet',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF302642),
                              ),
                            ),
                            const SizedBox(height: 12),

                            TextField(
                              controller: _searchController,
                              onChanged: (valor) {
                                setState(() {
                                  _pesquisa = valor;
                                });
                              },
                              decoration: InputDecoration(
                                hintText: 'Pesquisar pelo nome...',
                                hintStyle: const TextStyle(
                                  color: Colors.black38,
                                  fontSize: 14,
                                ),
                                prefixIcon: const Icon(
                                  Icons.search,
                                  color: roxo,
                                ),
                                suffixIcon: _pesquisa.isNotEmpty
                                    ? IconButton(
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() {
                                            _pesquisa = '';
                                          });
                                        },
                                        icon: const Icon(Icons.close),
                                      )
                                    : null,
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFECE7F2),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: const BorderSide(
                                    color: roxo,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 24),

                            Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Meus pets',
                                    style: TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF302642),
                                    ),
                                  ),
                                ),
                                Text(
                                  '${petsFiltrados.length} encontrados',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                          ],
                        ),
                      ),
                    ),

                    if (_carregando)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: CircularProgressIndicator(color: roxo),
                        ),
                      )
                    else if (petsFiltrados.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(28),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _pesquisa.isNotEmpty
                                      ? Icons.search_off
                                      : Icons.pets,
                                  size: 58,
                                  color: roxo.withValues(alpha: 0.5),
                                ),
                                const SizedBox(height: 15),
                                Text(
                                  _pesquisa.isNotEmpty
                                      ? 'Nenhum pet encontrado'
                                      : 'Você ainda não cadastrou pets',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF302642),
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  _pesquisa.isNotEmpty
                                      ? 'Tente pesquisar por outro nome.'
                                      : 'Adicione seu primeiro companheiro!',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: Colors.black54),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            final pet = petsFiltrados[index];

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: PetCard(
                                pet: pet,
                                onTap: () => _abrirDetalhes(pet),
                              ),
                            );
                          }, childCount: petsFiltrados.length),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirCadastro,
        backgroundColor: roxo,
        foregroundColor: Colors.white,
        elevation: 4,
        icon: const Icon(Icons.add),
        label: const Text(
          'Adicionar pet',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
