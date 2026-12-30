import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../shared/app_colors.dart';

/// Las 6 casillas del código que llega por correo.
class CamposCodigo extends StatelessWidget {
  const CamposCodigo({
    super.key,
    required this.controllers,
    required this.focusNodes,
    required this.onCompleto,
  });

  final List<TextEditingController> controllers;
  final List<FocusNode> focusNodes;
  final VoidCallback onCompleto;

  @override
  Widget build(BuildContext context) {
    final ultimo = controllers.length - 1;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var i = 0; i <= ultimo; i++)
          _Casilla(
            controller: controllers[i],
            focusNode: focusNodes[i],
            nextFocus: i < ultimo ? focusNodes[i + 1] : null,
            prevFocus: i > 0 ? focusNodes[i - 1] : null,
            onCompleto: onCompleto,
          ),
      ],
    );
  }
}

class _Casilla extends StatelessWidget {
  const _Casilla({
    required this.controller,
    required this.focusNode,
    this.nextFocus,
    this.prevFocus,
    this.onCompleto,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final FocusNode? nextFocus;
  final FocusNode? prevFocus;
  final VoidCallback? onCompleto;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 56,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        textAlign: TextAlign.center,
        maxLength: 1,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppColors.kTextPrimary,
        ),
        decoration: InputDecoration(
          counterText: '',
          contentPadding: EdgeInsets.zero,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFCBD5E1), width: 1.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFCBD5E1), width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.kBlue, width: 2),
          ),
        ),
        onChanged: (v) {
          if (v.isNotEmpty) {
            if (nextFocus != null) {
              FocusScope.of(context).requestFocus(nextFocus);
            } else {
              FocusScope.of(context).unfocus();
              onCompleto?.call();
            }
          } else if (prevFocus != null) {
            FocusScope.of(context).requestFocus(prevFocus);
          }
        },
      ),
    );
  }
}
