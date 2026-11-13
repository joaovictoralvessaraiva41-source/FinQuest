import 'package:flutter/material.dart';
import '/flutter_flow/flutter_flow_theme.dart';

/// Confirmação visual; a operação permanece sob responsabilidade da página.
class ConfirmarExclusaoMetaDialog extends StatefulWidget {
  const ConfirmarExclusaoMetaDialog(
      {super.key, required this.tituloMeta, required this.confirmar});
  final String tituloMeta;
  final Future<bool> Function() confirmar;

  @override
  State<ConfirmarExclusaoMetaDialog> createState() =>
      _ConfirmarExclusaoMetaDialogState();
}

class _ConfirmarExclusaoMetaDialogState
    extends State<ConfirmarExclusaoMetaDialog> {
  bool _excluindo = false;

  Future<void> _confirmar() async {
    if (_excluindo) return;
    setState(() => _excluindo = true);
    final resultado = await widget.confirmar();
    if (mounted) Navigator.of(context).pop(resultado);
  }

  @override
  Widget build(BuildContext context) {
    final tema = FlutterFlowTheme.of(context);
    const perigo = Color(0xFFB3261E);
    return PopScope(
      canPop: !_excluindo,
      child: Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        insetPadding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                      child: Container(
                          width: 72,
                          height: 72,
                          decoration: const BoxDecoration(
                              color: Color(0xFFFFEDEA), shape: BoxShape.circle),
                          child: const Icon(Icons.delete_outline_rounded,
                              color: perigo, size: 34))),
                  const SizedBox(height: 20),
                  Text('Excluir meta?',
                      textAlign: TextAlign.center,
                      style: tema.titleMedium.copyWith(
                          color: const Color(0xFF10544F),
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Text(
                      'A meta "${widget.tituloMeta}" e todo o histórico de economias associado serão excluídos permanentemente.',
                      textAlign: TextAlign.center,
                      style: tema.bodyMedium),
                  const SizedBox(height: 20),
                  Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: const Color(0xFFFFEDEA),
                          borderRadius: BorderRadius.circular(12)),
                      child: Row(children: [
                        const Icon(Icons.warning_amber_rounded,
                            size: 20, color: perigo),
                        const SizedBox(width: 8),
                        Expanded(
                            child: Text('Essa ação não poderá ser desfeita.',
                                style: tema.bodySmall.copyWith(
                                    color: perigo,
                                    fontWeight: FontWeight.w600))),
                      ])),
                  const SizedBox(height: 24),
                  Row(children: [
                    Expanded(
                        child: OutlinedButton(
                            onPressed: _excluindo
                                ? null
                                : () => Navigator.of(context).pop(false),
                            style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF10544F),
                                minimumSize: const Size(0, 48),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12))),
                            child: const Text('Cancelar'))),
                    const SizedBox(width: 12),
                    Expanded(
                        child: FilledButton(
                            onPressed: _excluindo ? null : _confirmar,
                            style: FilledButton.styleFrom(
                                backgroundColor: perigo,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor: perigo,
                                disabledForegroundColor: Colors.white,
                                minimumSize: const Size(0, 48),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12))),
                            child: _excluindo
                                ? const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                        SizedBox(
                                            width: 14,
                                            height: 14,
                                            child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.white)),
                                        SizedBox(width: 6),
                                        Flexible(child: Text('Excluindo…')),
                                      ])
                                : const Text('Excluir'))),
                  ]),
                ]),
          ),
        ),
      ),
    );
  }
}
