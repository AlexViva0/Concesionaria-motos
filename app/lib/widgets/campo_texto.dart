import 'package:flutter/material.dart';

class CampoTexto extends StatelessWidget {
  final TextEditingController controlador;
  final String etiqueta;
  final bool esNumero;

  const CampoTexto({
    super.key,
    required this.controlador,
    required this.etiqueta,
    this.esNumero = false,
  });

  String? _validar(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Campo obligatorio';
    }
    if (esNumero && num.tryParse(valor) == null) {
      return 'Escribe un número';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controlador,
        decoration: InputDecoration(
          labelText: etiqueta,
          border: const OutlineInputBorder(),
        ),
        keyboardType: esNumero ? TextInputType.number : TextInputType.text,
        validator: _validar,
      ),
    );
  }
}
