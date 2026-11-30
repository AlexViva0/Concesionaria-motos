import 'package:flutter/material.dart';

/// Campo de formulario con validación incluida.
/// Si esContrasena es true, oculta el texto y agrega un botón para verlo.
class CampoTexto extends StatefulWidget {
  final TextEditingController controlador;
  final String etiqueta;
  final bool esNumero;
  final bool esContrasena;
  final bool esCorreo;
  final bool obligatorio;
  final IconData? icono;
  final int lineas;

  const CampoTexto({
    super.key,
    required this.controlador,
    required this.etiqueta,
    this.esNumero = false,
    this.esContrasena = false,
    this.esCorreo = false,
    this.obligatorio = true,
    this.icono,
    this.lineas = 1,
  });

  @override
  State<CampoTexto> createState() => _CampoTextoState();
}

class _CampoTextoState extends State<CampoTexto> {
  bool _oculto = true;

  String? _validar(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) {
      return widget.obligatorio ? 'Campo obligatorio' : null;
    }
    if (widget.esNumero && num.tryParse(texto) == null) {
      return 'Escribe un número';
    }
    if (widget.esCorreo &&
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(texto)) {
      return 'Escribe un correo válido';
    }
    if (widget.esContrasena && texto.length < 6) {
      return 'Mínimo 6 caracteres';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: widget.controlador,
        obscureText: widget.esContrasena && _oculto,
        maxLines: widget.esContrasena ? 1 : widget.lineas,
        decoration: InputDecoration(
          labelText: widget.etiqueta,
          prefixIcon: widget.icono == null ? null : Icon(widget.icono),
          suffixIcon: widget.esContrasena
              ? IconButton(
                  icon: Icon(_oculto ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => _oculto = !_oculto),
                )
              : null,
        ),
        keyboardType: widget.esNumero
            ? TextInputType.number
            : widget.esCorreo
            ? TextInputType.emailAddress
            : TextInputType.text,
        validator: _validar,
      ),
    );
  }
}
