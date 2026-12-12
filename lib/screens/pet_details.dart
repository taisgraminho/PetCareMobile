import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import 'package:petcare/screens/pet_screen.dart';
import 'package:petcare/services/cuidado_services.dart';
import 'package:petcare/services/peso_services.dart';
import 'package:petcare/services/pet_services.dart';

import '../models/pet.dart';
import '../models/cuidado.dart';
import '../models/regist_peso.dart';
import '../widgets/cuidado_card.dart';

const Color roxo = Color(0xFF7656A5);
const Color fundo = Color(0xFFF8F6FB);
const Color textoEscuro = Color(0xFF302642);

class PetDetailsScreen extends StatefulWidget {
  final Pet pet;

  const PetDetailsScreen({super.key, required this.pet});

  @override
  State<PetDetailsScreen> createState() => _PetDetailsScreenState();
}

class _PetDetailsScreenState extends State<PetDetailsScreen> {
  final CuidadoService _service = CuidadoService();
  final RegistroPesoService _pesoService = RegistroPesoService();
  final PetService _petService = PetService();

  List<Cuidado> _cuidados = [];
  List<RegistroPeso> _registrosPeso = [];

  bool _carregando = true;
  bool _carregandoPesos = true;

  @override
  void initState() {
    super.initState();
    _carregarCuidados();
    _carregarPesos();
  }

  String _formatarData(DateTime data) {
    return '${data.day.toString().padLeft(2, '0')}/'
        '${data.month.toString().padLeft(2, '0')}/'
        '${data.year}';
  }

  String _calcularIdade(DateTime nascimento) {
    final hoje = DateTime.now();

    int anos = hoje.year - nascimento.year;
    int meses = hoje.month - nascimento.month;

    if (hoje.day < nascimento.day) {
      meses--;
    }

    if (meses < 0) {
      anos--;
      meses += 12;
    }

    if (anos <= 0) {
      if (meses <= 0) return 'Menos de 1 mês';

      return '$meses ${meses == 1 ? 'mês' : 'meses'}';
    }

    if (meses == 0) {
      return '$anos ${anos == 1 ? 'ano' : 'anos'}';
    }

    return '$anos ${anos == 1 ? 'ano' : 'anos'} e '
        '$meses ${meses == 1 ? 'mês' : 'meses'}';
  }

  // carrega a lista de cuidados do pet

  Future<void> _carregarCuidados() async {
    try {
      final lista = await _service.getCuidadosPorPet(widget.pet.id);

      lista.sort((a, b) => b.data.compareTo(a.data));

      if (!mounted) return;

      setState(() {
        _cuidados = lista;
        _carregando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _carregando = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao carregar cuidados.')),
      );
    }
  }

  // carrega a lista de registros de peso do pet

  Future<void> _carregarPesos() async {
    try {
      final lista = await _pesoService.getRegistrosPorPet(widget.pet.id);

      if (!mounted) return;

      lista.sort((a, b) => a.data.compareTo(b.data));

      setState(() {
        _registrosPeso = lista;
        _carregandoPesos = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _carregandoPesos = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao carregar histórico de peso.')),
      );
    }
  }

  // exclui um cuidado do pet

  Future<void> _excluirCuidado(Cuidado cuidado) async {
    try {
      await _service.deleteCuidado(cuidado.id);

      if (!mounted) return;

      await _carregarCuidados();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Erro ao excluir cuidado.')));
    }
  }

  // formulário de cadastro/edição de cuidado

  Future<void> _mostrarFormulario([Cuidado? cuidado]) async {
    final tituloController = TextEditingController(text: cuidado?.titulo ?? '');

    final descricaoController = TextEditingController(
      text: cuidado?.descricao ?? '',
    );

    String tipo = cuidado?.tipo ?? 'Vacina';

    DateTime data = cuidado?.data ?? DateTime.now();

    DateTime? proximaData = cuidado?.proximaData;

    TimeOfDay horarioLembrete = proximaData != null
        ? TimeOfDay(hour: proximaData.hour, minute: proximaData.minute)
        : const TimeOfDay(hour: 9, minute: 0);

    final formKey = GlobalKey<FormState>();

    bool? resultado;

    // Guarda a rota para aguardar o término da animação
    ModalRoute<dynamic>? rotaDialogo;

    try {
      resultado = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          rotaDialogo = ModalRoute.of(dialogContext);

          return StatefulBuilder(
            builder: (context, atualizarDialog) {
              return AlertDialog(
                title: Text(
                  cuidado == null ? 'Novo cuidado' : 'Editar cuidado',
                ),
                content: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: tituloController,
                          decoration: const InputDecoration(
                            labelText: 'Título',
                          ),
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
                              .map((item) {
                                return DropdownMenuItem<String>(
                                  value: item,
                                  child: Text(item),
                                );
                              })
                              .toList(),
                          onChanged: (valor) {
                            if (valor != null) {
                              atualizarDialog(() {
                                tipo = valor;
                              });
                            }
                          },
                        ),

                        TextFormField(
                          controller: descricaoController,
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
                          label: Text('Data: ${_formatarData(data)}'),
                        ),

                        TextButton.icon(
                          onPressed: () async {
                            final selecionada = await showDatePicker(
                              context: context,
                              initialDate: proximaData ?? DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );

                            if (selecionada != null) {
                              atualizarDialog(() {
                                proximaData = DateTime(
                                  selecionada.year,
                                  selecionada.month,
                                  selecionada.day,
                                  horarioLembrete.hour,
                                  horarioLembrete.minute,
                                );
                              });
                            }
                          },
                          icon: const Icon(Icons.notifications),
                          label: Text(
                            proximaData == null
                                ? 'Definir próxima data'
                                : 'Próxima: ${_formatarData(proximaData!)}',
                          ),
                        ),

                        TextButton.icon(
                          onPressed: () async {
                            final selecionado = await showTimePicker(
                              context: context,
                              initialTime: horarioLembrete,
                            );

                            if (selecionado != null) {
                              atualizarDialog(() {
                                horarioLembrete = selecionado;

                                if (proximaData != null) {
                                  proximaData = DateTime(
                                    proximaData!.year,
                                    proximaData!.month,
                                    proximaData!.day,
                                    horarioLembrete.hour,
                                    horarioLembrete.minute,
                                  );
                                }
                              });
                            }
                          },
                          icon: const Icon(Icons.access_time),
                          label: Text(
                            'Horário do lembrete: '
                            '${horarioLembrete.format(context)}',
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

                      final DateTime? dataComHorario = proximaData == null
                          ? null
                          : DateTime(
                              proximaData!.year,
                              proximaData!.month,
                              proximaData!.day,
                              horarioLembrete.hour,
                              horarioLembrete.minute,
                            );

                      final novoCuidado = Cuidado(
                        id:
                            cuidado?.id ??
                            DateTime.now().microsecondsSinceEpoch.toString(),
                        petId: widget.pet.id,
                        titulo: tituloController.text.trim(),
                        tipo: tipo,
                        descricao: descricaoController.text.trim(),
                        data: data,
                        proximaData: dataComHorario,
                      );

                      try {
                        if (cuidado == null) {
                          await _service.addCuidado(novoCuidado);
                        } else {
                          await _service.updateCuidado(novoCuidado);
                        }

                        if (!dialogContext.mounted) return;

                        FocusManager.instance.primaryFocus?.unfocus();

                        Navigator.of(dialogContext).pop(true);
                      } catch (e) {
                        if (!dialogContext.mounted) return;

                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                          const SnackBar(
                            content: Text('Erro ao salvar cuidado.'),
                          ),
                        );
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
    } finally {
      // Aguarda o fechamento completo do diálogo.
      if (rotaDialogo != null) {
        await rotaDialogo!.completed;
      }

      tituloController.dispose();
      descricaoController.dispose();
    }

    if (resultado == true && mounted) {
      await _carregarCuidados();
    }
  }

  // formulário de registro de peso do pet

  Future<void> _mostrarFormularioPeso() async {
    final pesoController = TextEditingController();

    DateTime data = DateTime.now();

    final formKey = GlobalKey<FormState>();

    bool? resultado;

    ModalRoute<dynamic>? rotaDialogo;

    try {
      resultado = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          rotaDialogo = ModalRoute.of(dialogContext);

          return StatefulBuilder(
            builder: (context, atualizarDialog) {
              return AlertDialog(
                title: const Text('Registrar peso'),
                content: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: pesoController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Peso',
                            suffixText: 'kg',
                            border: OutlineInputBorder(),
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

                        const SizedBox(height: 12),

                        TextButton.icon(
                          onPressed: () async {
                            final selecionada = await showDatePicker(
                              context: context,
                              initialDate: data,
                              firstDate: widget.pet.nascimento,
                              lastDate: DateTime.now(),
                            );

                            if (selecionada != null) {
                              atualizarDialog(() {
                                data = selecionada;
                              });
                            }
                          },
                          icon: const Icon(Icons.calendar_month),
                          label: Text('Data: ${_formatarData(data)}'),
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

                      final peso = double.parse(
                        pesoController.text.replaceAll(',', '.'),
                      );

                      final registro = RegistroPeso(
                        id: DateTime.now().microsecondsSinceEpoch.toString(),
                        petId: widget.pet.id,
                        peso: peso,
                        data: data,
                      );

                      try {
                        await _pesoService.addRegistro(registro);

                        widget.pet.peso = peso;

                        await _petService.updatePet(widget.pet);

                        if (!dialogContext.mounted) return;

                        FocusManager.instance.primaryFocus?.unfocus();

                        Navigator.pop(dialogContext, true);
                      } catch (e) {
                        if (!dialogContext.mounted) return;

                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                          const SnackBar(
                            content: Text('Erro ao salvar pesagem.'),
                          ),
                        );
                      }
                    },
                    child: const Text('Salvar peso'),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      // Não descarta o controller enquanto o campo está montado
      if (rotaDialogo != null) {
        await rotaDialogo!.completed;
      }

      pesoController.dispose();
    }

    if (resultado == true && mounted) {
      await _carregarPesos();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pesagem registrada com sucesso!')),
      );
    }
  }

  // exclui um registro de peso do pet

  Future<void> _excluirPeso(RegistroPeso registro) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir pesagem?'),
        content: const Text(
          'Deseja remover este registro do histórico de peso?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;

    try {
      await _pesoService.deleteRegistro(registro.id);

      if (!mounted) return;

      await _carregarPesos();

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Pesagem excluída.')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Erro ao excluir pesagem.')));
    }
  }

  // editar cadastro pet
  Future<void> _editarPet() async {
    final resultado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => PetFormScreen(pet: widget.pet)),
    );

    if (resultado == true && mounted) {
      setState(() {});
    }
  }

  // excluir cadastro pet

  Future<void> _excluirPet() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir pet?'),
        content: Text(
          'Deseja excluir ${widget.pet.nome} e todo seu histórico?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;

    try {
      await _petService.deletePet(widget.pet.id);

      await _service.deleteCuidadosPorPet(widget.pet.id);

      final registros = await _pesoService.getRegistrosPorPet(widget.pet.id);

      for (final registro in registros) {
        await _pesoService.deleteRegistro(registro.id);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cadastro do Pet excluído com sucesso!')),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao excluir cadastro do pet.')),
      );
    }
  }

  // resumo do pet com idade, peso e quantidade de cuidados

  Widget _construirResumo() {
    final pet = widget.pet;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF896BB5), Color(0xFF68498F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: roxo.withValues(alpha: 0.18),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 65,
                height: 65,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.pets, color: Colors.white, size: 36),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pet.nome,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${pet.especie} • ${pet.raca}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      'Nascimento: ${_formatarData(pet.nascimento)}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(17),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final largura = constraints.maxWidth / 3;

                return Row(
                  children: [
                    SizedBox(
                      width: largura,
                      child: _itemResumo(
                        'Idade',
                        _calcularIdade(pet.nascimento),
                        Icons.cake_outlined,
                      ),
                    ),
                    SizedBox(
                      width: largura,
                      child: _itemResumo(
                        'Peso atual',
                        '${pet.peso.toStringAsFixed(1)} kg',
                        Icons.monitor_weight_outlined,
                      ),
                    ),
                    SizedBox(
                      width: largura,
                      child: _itemResumo(
                        'Cuidados',
                        '${_cuidados.length}',
                        Icons.health_and_safety_outlined,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _itemResumo(String titulo, String valor, IconData icone) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Column(
        children: [
          Icon(icone, color: Colors.white, size: 23),
          const SizedBox(height: 7),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              valor,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            titulo,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ],
      ),
    );
  }

  // gráfico de evolução do peso do pet

  Widget _construirGraficoPeso() {
    if (_carregandoPesos) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_registrosPeso.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(Icons.show_chart, size: 42, color: Colors.grey),

            SizedBox(height: 8),

            Text(
              'Ainda não há pesagens registradas.',
              textAlign: TextAlign.center,
            ),

            Text(
              'Adicione uma pesagem para acompanhar a evolução.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    final registros = [..._registrosPeso]
      ..sort((a, b) => a.data.compareTo(b.data));

    final pontos = registros.asMap().entries.map((entrada) {
      return FlSpot(entrada.key.toDouble(), entrada.value.peso);
    }).toList();

    final valores = registros.map((r) => r.peso).toList();

    final menorPeso = valores.reduce((a, b) => a < b ? a : b);

    final maiorPeso = valores.reduce((a, b) => a > b ? a : b);

    final diferenca = maiorPeso - menorPeso;

    final margem = diferenca == 0 ? 1.0 : diferenca * 0.25;

    return SizedBox(
      height: 230,
      child: Padding(
        padding: const EdgeInsets.only(top: 16, right: 16, bottom: 8),
        child: LineChart(
          LineChartData(
            minX: 0,

            maxX: registros.length > 1 ? (registros.length - 1).toDouble() : 1,

            minY: (menorPeso - margem).clamp(0.0, double.infinity),

            maxY: maiorPeso + margem,

            gridData: FlGridData(show: true, drawVerticalLine: false),

            borderData: FlBorderData(show: false),

            lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                getTooltipItems: (spots) {
                  return spots.map((spot) {
                    final indice = spot.x.toInt();

                    if (indice < 0 || indice >= registros.length) {
                      return null;
                    }

                    final registro = registros[indice];

                    return LineTooltipItem(
                      '${registro.peso.toStringAsFixed(1)} kg\n'
                      '${_formatarData(registro.data)}',
                      const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  }).toList();
                },
              ),
            ),

            titlesData: FlTitlesData(
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),

              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),

              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 42,
                  getTitlesWidget: (valor, meta) {
                    return Text(
                      valor.toStringAsFixed(1),
                      style: const TextStyle(fontSize: 10),
                    );
                  },
                ),
              ),

              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 35,
                  interval: registros.length > 1
                      ? (registros.length / 4).ceilToDouble()
                      : 1,
                  getTitlesWidget: (valor, meta) {
                    final indice = valor.toInt();

                    if (indice < 0 || indice >= registros.length) {
                      return const SizedBox.shrink();
                    }

                    final data = registros[indice].data;

                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        '${data.day}/${data.month}',
                        style: const TextStyle(fontSize: 10),
                      ),
                    );
                  },
                ),
              ),
            ),

            lineBarsData: [
              LineChartBarData(
                spots: pontos,
                isCurved: true,
                color: Theme.of(context).colorScheme.primary,
                barWidth: 3,
                isStrokeCapRound: true,

                dotData: FlDotData(show: true),

                belowBarData: BarAreaData(
                  show: true,
                  color: Theme.of(context).colorScheme.primary
                      .withOpacity(0.12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // histórico de registros de peso do pet

  Widget _construirHistoricoPesos() {
    if (_carregandoPesos || _registrosPeso.isEmpty) {
      return const SizedBox.shrink();
    }

    final registros = [..._registrosPeso]
      ..sort((a, b) => b.data.compareTo(a.data));

    return Column(
      children: registros.map((registro) {
        return ListTile(
          leading: const CircleAvatar(
            child: Icon(Icons.monitor_weight_outlined),
          ),

          title: Text('${registro.peso.toStringAsFixed(1)} kg'),

          subtitle: Text(_formatarData(registro.data)),

          trailing: IconButton(
            tooltip: 'Excluir pesagem',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _excluirPeso(registro),
          ),
        );
      }).toList(),
    );
  }

  // histórico de cuidados do pet

  Widget _construirHistoricoCuidados() {
    if (_carregando) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_cuidados.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(child: Text('Nenhum cuidado registrado.')),
      );
    }

    return Column(
      children: _cuidados.map((cuidado) {
        return CuidadoCard(
          cuidado: cuidado,
          onEditar: () => _mostrarFormulario(cuidado),
          onExcluir: () => _excluirCuidado(cuidado),
        );
      }).toList(),
    );
  }

  // título de seção

  Widget _tituloSecao(String titulo, {Widget? acao}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              titulo,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: textoEscuro,
              ),
            ),
          ),
          if (acao != null) acao,
        ],
      ),
    );
  }

  // TELA PRINCIPAL

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fundo,
      appBar: AppBar(
        backgroundColor: fundo,
        foregroundColor: textoEscuro,
        elevation: 0,
        title: Text(
          widget.pet.nome,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: _editarPet,
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Editar pet',
          ),
          IconButton(
            onPressed: _excluirPet,
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Excluir pet',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _construirResumo(),

              _tituloSecao(
                'Evolução do peso',
                acao: TextButton.icon(
                  onPressed: _mostrarFormularioPeso,
                  icon: const Icon(Icons.add, size: 19),
                  label: const Text('Registrar'),
                ),
              ),

              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.035),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: _construirGraficoPeso(),
              ),

              _tituloSecao('Histórico de pesagens'),

              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.symmetric(vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: _carregandoPesos
                    ? const Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : _registrosPeso.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(
                          child: Text(
                            'Nenhuma pesagem registrada ainda.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.black54),
                          ),
                        ),
                      )
                    : _construirHistoricoPesos(),
              ),

              _tituloSecao(
                'Histórico de cuidados',
                acao: TextButton.icon(
                  onPressed: () => _mostrarFormulario(),
                  icon: const Icon(Icons.add, size: 19),
                  label: const Text('Novo cuidado'),
                ),
              ),

              if (_carregando)
                const Padding(
                  padding: EdgeInsets.all(25),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_cuidados.isEmpty)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Column(
                    children: [
                      Icon(Icons.favorite_border, size: 38, color: roxo),
                      SizedBox(height: 10),
                      Text(
                        'Nenhum cuidado registrado',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: textoEscuro,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Adicione vacinas, consultas e medicamentos.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54),
                      ),
                    ],
                  ),
                )
              else
                _construirHistoricoCuidados(),
            ],
          ),
        ),
      ),
    );
  }
}
