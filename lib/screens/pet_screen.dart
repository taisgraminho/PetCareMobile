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

  static const Color roxo = Color(0xFF7656A5);
  static const Color fundo = Color(0xFFF8F6FB);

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
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: roxo,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Color(0xFF302642),
            ),
          ),
          child: child!,
        );
      },
    );

    if (data != null && mounted) {
      setState(() {
        _nascimento = data;
      });
    }
  }

  String _dataFormatada(DateTime data) {
    return '${data.day.toString().padLeft(2, '0')}/'
        '${data.month.toString().padLeft(2, '0')}/'
        '${data.year}';
  }

  Future<void> _salvarPet() async {
    if (!_formKey.currentState!.validate()) return;

    if (_nascimento == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione a data de nascimento.')),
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
          backgroundColor: const Color(0xFF5B946F),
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
          .showSnackBar(const SnackBar(content: Text('Erro ao salvar o pet.')));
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

  Widget _campo({
    required String titulo,
    required IconData icone,
    required Widget campo,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF42364F),
          ),
        ),
        const SizedBox(height: 9),
        campo,
      ],
    );
  }

  InputDecoration _decoracao({
    required String dica,
    required IconData icone,
    String? sufixo,
  }) {
    return InputDecoration(
      hintText: dica,
      prefixIcon: Icon(icone, color: roxo, size: 21),
      suffixText: sufixo,
      filled: true,
      fillColor: const Color(0xFFFAF9FC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFECE7F2)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFECE7F2)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: roxo, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.pet != null;

    return Scaffold(
      backgroundColor: fundo,
      appBar: AppBar(
        backgroundColor: fundo,
        foregroundColor: const Color(0xFF302642),
        elevation: 0,
        title: Text(
          editando ? 'Editar pet' : 'Novo pet',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF896BB5), Color(0xFF68498F)],
                          ),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Row(
                          children: [
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Seu melhor amigo merece cuidado!',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 19,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Preencha as informações para '
                                    'manter tudo organizado.',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Icon(
                              Icons.pets,
                              color: Colors.white,
                              size: 42,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 25),

                      const Text(
                        'Informações do pet',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF302642),
                        ),
                      ),
                      const SizedBox(height: 15),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.035),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _campo(
                              titulo: 'Nome do pet',
                              icone: Icons.pets,
                              campo: TextFormField(
                                controller: _nomeController,
                                textCapitalization: TextCapitalization.words,
                                decoration: _decoracao(
                                  dica: 'Ex.: Mel',
                                  icone: Icons.pets,
                                ),
                                validator: (valor) {
                                  if (valor == null || valor.trim().isEmpty) {
                                    return 'Informe o nome do pet.';
                                  }
                                  return null;
                                },
                              ),
                            ),

                            const SizedBox(height: 20),

                            _campo(
                              titulo: 'Espécie',
                              icone: Icons.category_outlined,
                              campo: DropdownButtonFormField<String>(
                                initialValue: _especie,
                                isExpanded: true,
                                decoration: _decoracao(
                                  dica: 'Selecione a espécie',
                                  icone: Icons.category_outlined,
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: 'Cachorro',
                                    child: Text('🐶  Cachorro'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Gato',
                                    child: Text('🐱  Gato'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Outro',
                                    child: Text('🐾  Outro'),
                                  ),
                                ],
                                onChanged: (valor) {
                                  if (valor != null) {
                                    setState(() => _especie = valor);
                                  }
                                },
                              ),
                            ),

                            const SizedBox(height: 20),

                            _campo(
                              titulo: 'Raça',
                              icone: Icons.badge_outlined,
                              campo: TextFormField(
                                controller: _racaController,
                                textCapitalization: TextCapitalization.words,
                                decoration: _decoracao(
                                  dica: 'Ex.: Shih-tzu',
                                  icone: Icons.badge_outlined,
                                ),
                                validator: (valor) {
                                  if (valor == null || valor.trim().isEmpty) {
                                    return 'Informe a raça.';
                                  }
                                  return null;
                                },
                              ),
                            ),

                            const SizedBox(height: 20),

                            _campo(
                              titulo: 'Peso atual',
                              icone: Icons.monitor_weight_outlined,
                              campo: TextFormField(
                                controller: _pesoController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: _decoracao(
                                  dica: 'Ex.: 5,5',
                                  icone: Icons.monitor_weight_outlined,
                                  sufixo: 'kg',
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
                            ),

                            const SizedBox(height: 20),

                            const Text(
                              'Data de nascimento',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF42364F),
                              ),
                            ),
                            const SizedBox(height: 9),

                            InkWell(
                              onTap: _selecionarData,
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                  vertical: 17,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFAF9FC),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: const Color(0xFFECE7F2),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.calendar_month,
                                      color: roxo,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        _nascimento == null
                                            ? 'Selecionar data'
                                            : _dataFormatada(_nascimento!),
                                        style: TextStyle(
                                          color: _nascimento == null
                                              ? Colors.black45
                                              : const Color(0xFF302642),
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                    const Icon(
                                      Icons.keyboard_arrow_down,
                                      color: Colors.black45,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 15),

                      const Row(
                        children: [
                          Icon(Icons.info_outline, color: roxo, size: 18),
                          SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              'Confira os dados antes de salvar.',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              Container(
                padding: const EdgeInsets.fromLTRB(20, 13, 20, 18),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x10000000),
                      blurRadius: 12,
                      offset: Offset(0, -3),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: _salvando ? null : _salvarPet,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: roxo,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: roxo.withValues(alpha: 0.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      elevation: 0,
                    ),
                    icon: _salvando
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_circle_outline),
                    label: Text(
                      _salvando
                          ? 'Salvando...'
                          : editando
                          ? 'Salvar alterações'
                          : 'Cadastrar pet',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
