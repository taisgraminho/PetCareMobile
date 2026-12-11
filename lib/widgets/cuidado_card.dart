
import 'package:flutter/material.dart';
import '../models/cuidado.dart';

class CuidadoCard extends StatelessWidget {
  final Cuidado cuidado;
  final VoidCallback onEditar;
  final VoidCallback onExcluir;

  const CuidadoCard({
    super.key,
    required this.cuidado,
    required this.onEditar,
    required this.onExcluir,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(
          child: Icon(Icons.medical_services),
        ),
        title: Text(
          cuidado.titulo,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${cuidado.tipo} • ${cuidado.data.day}/${cuidado.data.month}/${cuidado.data.year}',
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (valor) {
            if (valor == 'editar') onEditar();
            if (valor == 'excluir') onExcluir();
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'editar',
              child: Text('Editar'),
            ),
            const PopupMenuItem(
              value: 'excluir',
              child: Text('Excluir'),
            ),
          ],
        ),
      ),
    );
  }
}
