import 'package:flutter/material.dart';
import 'package:petcare/services/pet_services.dart';

import '../models/pet.dart';

class PetFormScreen extends StatefulWidget {
  final Pet? pet;

  const PetFormScreen({super.key, this.pet});

  @override
  State<PetFormScreen> createState() => _PetFormScreenState();
}

class _PetFormScreenState extends State<PetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _racaController = TextEditingController();
  final _pesoController = TextEditingController();

  final PetService _petService = PetService();

  String _especie = 'Cachorro';
  DateTime? _nascimento;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();

    if (widget.pet != null) {
      final pet = widget.pet!;
      _nomeController.text = pet.nome;
      _racaController.text = pet.raca;
      _pesoController.text = pet.peso.toString();
      _especie = pet.especie;
      _nascimento = pet.nascimento;
    }
  }

  Future<void> _selecionarData() async {
    final data = await showDatePicker(
      context: context,
      initialDate: _nascimento ?? DateTime.now(),
      firstDate: DateTime(1990),
      lastDate: DateTime.now(),
    );

    if (data != null) {
      setState(() {
        _nascimento = data;
      });
    }
  }

  Future<void> _salvarPet() async {
    if (!_formKey.currentState!.validate()) return;

    if (_nascimento == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione a data de nascimento')),
      );
      return;
    }

    setState(() => _salvando = true);

    try {
      final pet = Pet(
        id: widget.pet?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        nome: _nomeController.text.trim(),
        especie: _especie,
        raca: _racaController.text.trim(),
        nascimento: _nascimento!,
        peso: double.parse(_pesoController.text.replaceAll(',', '.')),
      );

      if (widget.pet == null) {
        await _petService.addPet(pet);
      } else {
        await _petService.updatePet(pet);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.pet == null
                ? 'Pet cadastrado com sucesso!'
                : 'Pet atualizado com sucesso!',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Erro ao salvar o pet')));
    } finally {
      if (mounted) {
        setState(() => _salvando = false);
      }
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _racaController.dispose();
    _pesoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.pet != null;

    return Scaffold(
      appBar: AppBar(title: Text(editando ? 'Editar Pet' : 'Cadastrar Pet')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nomeController,
                decoration: const InputDecoration(
                  labelText: 'Nome do pet',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.pets),
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Informe o nome do pet.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _especie,
                decoration: const InputDecoration(
                  labelText: 'Espécie',
                  border: OutlineInputBorder(),
                ),
                items: ['Cachorro', 'Gato', 'Outro'].map((especie) {
                  return DropdownMenuItem(value: especie, child: Text(especie));
                }).toList(),
                onChanged: (valor) {
                  if (valor != null) {
                    setState(() => _especie = valor);
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _racaController,
                decoration: const InputDecoration(
                  labelText: 'Raça',
                  border: OutlineInputBorder(),
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Informe a raça.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _pesoController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Peso em kg',
                  border: OutlineInputBorder(),
                  suffixText: 'kg',
                ),
                validator: (valor) {
                  final peso = double.tryParse(
                    (valor ?? '').replaceAll(',', '.'),
                  );

                  if (peso == null || peso <= 0) {
                    return 'Informe um peso válido.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  _nascimento == null
                      ? 'Data de nascimento'
                      : 'Nascimento: ${_nascimento!.day.toString().padLeft(2, '0')}/${_nascimento!.month.toString().padLeft(2, '0')}/${_nascimento!.year}',
                ),
                trailing: const Icon(Icons.calendar_month),
                onTap: _selecionarData,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _salvando ? null : _salvarPet,
                  child: _salvando
                      ? const CircularProgressIndicator()
                      : Text(editando ? 'Salvar alterações' : 'Cadastrar pet'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
