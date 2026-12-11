import 'package:flutter/material.dart';
import 'package:petcare/screens/pet_screen.dart';
import 'package:petcare/services/cuidado_services.dart';

import '../models/pet.dart';
import '../models/cuidado.dart';
import '../widgets/cuidado_card.dart';
import '../services/pet_services.dart';

class PetDetailsScreen extends StatefulWidget {
  final Pet pet;

  const PetDetailsScreen({super.key, required this.pet});

  @override
  State<PetDetailsScreen> createState() => _PetDetailsScreenState();
}

class _PetDetailsScreenState extends State<PetDetailsScreen> {
  final CuidadoService _service = CuidadoService();

  final TextEditingController _tituloController = TextEditingController();

  final TextEditingController _descricaoController = TextEditingController();

  List<Cuidado> _cuidados = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregarCuidados();
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _descricaoController.dispose();
    super.dispose();
  }

  Future<void> _carregarCuidados() async {
    try {
      final lista = await _service.getCuidadosPorPet(widget.pet.id);

      if (!mounted) return;

      setState(() {
        _cuidados = lista;
        _carregando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _carregando = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao carregar cuidados.')),
      );
    }
  }

  Future<void> _excluirCuidado(Cuidado cuidado) async {
    try {
      await _service.deleteCuidado(cuidado.id);
      await _carregarCuidados();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Erro ao excluir cuidado.')));
    }
  }

  Future<void> _mostrarFormulario([Cuidado? cuidado]) async {
    _tituloController.text = cuidado?.titulo ?? '';
    _descricaoController.text = cuidado?.descricao ?? '';

    String tipo = cuidado?.tipo ?? 'Vacina';
    DateTime data = cuidado?.data ?? DateTime.now();
    DateTime? proximaData = cuidado?.proximaData;

    final formKey = GlobalKey<FormState>();

    final resultado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, atualizarDialog) {
            return AlertDialog(
              title: Text(cuidado == null ? 'Novo cuidado' : 'Editar cuidado'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: _tituloController,
                        decoration: const InputDecoration(labelText: 'Título'),
                        validator: (valor) {
                          if (valor == null || valor.trim().isEmpty) {
                            return 'Informe o título.';
                          }
                          return null;
                        },
                      ),

                      DropdownButtonFormField<String>(
                        value: tipo,
                        decoration: const InputDecoration(labelText: 'Tipo'),
                        items: ['Vacina', 'Consulta', 'Medicamento', 'Outro']
                            .map(
                              (item) => DropdownMenuItem(
                                value: item,
                                child: Text(item),
                              ),
                            )
                            .toList(),
                        onChanged: (valor) {
                          if (valor != null) {
                            atualizarDialog(() => tipo = valor);
                          }
                        },
                      ),

                      TextFormField(
                        controller: _descricaoController,
                        decoration: const InputDecoration(
                          labelText: 'Descrição',
                        ),
                      ),

                      const SizedBox(height: 12),

                      TextButton.icon(
                        onPressed: () async {
                          final selecionada = await showDatePicker(
                            context: context,
                            initialDate: data,
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );

                          if (selecionada != null) {
                            atualizarDialog(() {
                              data = selecionada;
                            });
                          }
                        },
                        icon: const Icon(Icons.calendar_today),
                        label: Text(
                          'Data: ${data.day}/${data.month}/${data.year}',
                        ),
                      ),

                      TextButton.icon(
                        onPressed: () async {
                          final selecionada = await showDatePicker(
                            context: context,
                            initialDate: proximaData ?? DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime(2100),
                          );

                          if (selecionada != null) {
                            atualizarDialog(() {
                              proximaData = selecionada;
                            });
                          }
                        },
                        icon: const Icon(Icons.notifications),
                        label: Text(
                          proximaData == null
                              ? 'Definir próxima data'
                              : 'Próxima: ${proximaData!.day}/${proximaData!.month}/${proximaData!.year}',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  child: const Text('Cancelar'),
                ),

                ElevatedButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) {
                      return;
                    }

                    final novoCuidado = Cuidado(
                      id:
                          cuidado?.id ??
                          DateTime.now().microsecondsSinceEpoch.toString(),
                      petId: widget.pet.id,
                      titulo: _tituloController.text.trim(),
                      tipo: tipo,
                      descricao: _descricaoController.text.trim(),
                      data: data,
                      proximaData: proximaData,
                    );

                    try {
                      if (cuidado == null) {
                        await _service.addCuidado(novoCuidado);
                      } else {
                        await _service.updateCuidado(novoCuidado);
                      }

                      if (dialogContext.mounted) {
                        FocusManager.instance.primaryFocus?.unfocus();

                        Navigator.of(dialogContext).pop(true);
                      }
                    } catch (e) {
                      if (dialogContext.mounted) {
                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                          const SnackBar(
                            content: Text('Erro ao salvar cuidado.'),
                          ),
                        );
                      }
                    }
                  },
                  child: const Text('Salvar'),
                ),
              ],
            );
          },
        );
      },
    );

    if (resultado == true) {
      await _carregarCuidados();
    }
  }

  Future<void> _editarPet() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => PetFormScreen(pet: widget.pet)),
    );

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _excluirPet() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir pet?'),
        content: Text(
          'Deseja excluir ${widget.pet.nome} e todo seu histórico?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      final petService = PetService();

      await petService.deletePet(widget.pet.id);
      await _service.deleteCuidadosPorPet(widget.pet.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cadastro do Pet excluído com sucesso!')),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao excluir cadastro do pet')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pet = widget.pet;

    return Scaffold(
      appBar: AppBar(
        title: Text(pet.nome),
        actions: [
          IconButton(
            onPressed: _editarPet,
            icon: const Icon(Icons.edit),
            tooltip: 'Editar pet',
          ),
          IconButton(
            onPressed: _excluirPet,
            icon: const Icon(Icons.delete),
            tooltip: 'Excluir pet',
          ),
        ],
      ),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(16),
            child: ListTile(
              leading: const CircleAvatar(
                radius: 28,
                child: Icon(Icons.pets, size: 30),
              ),
              title: Text(
                pet.nome,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              subtitle: Text(
                '${pet.especie} • ${pet.raca}\nPeso: ${pet.peso} kg',
              ),
            ),
          ),

          const Padding(
            padding: EdgeInsets.all(16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Histórico de cuidados',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          Expanded(
            child: _carregando
                ? const Center(child: CircularProgressIndicator())
                : _cuidados.isEmpty
                ? const Center(child: Text('Nenhum cuidado registrado'))
                : ListView.builder(
                    itemCount: _cuidados.length,
                    itemBuilder: (context, index) {
                      final cuidado = _cuidados[index];

                      return CuidadoCard(
                        cuidado: cuidado,
                        onEditar: () {
                          _mostrarFormulario(cuidado);
                        },
                        onExcluir: () {
                          _excluirCuidado(cuidado);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Novo cuidado'),
      ),
    );
  }
}
