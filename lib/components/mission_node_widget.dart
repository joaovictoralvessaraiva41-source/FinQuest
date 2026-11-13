import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'mission_node_model.dart';
export 'mission_node_model.dart';

class MissionNodeWidget extends StatefulWidget {
  const MissionNodeWidget({
    super.key,
    Color? bgColor,
    this.icon,
    Color? iconColor,
    String? label,
    bool? isLocked,
    bool? concluida,
    String? statusText,
    String? missaoId,
    this.aoConcluirMissao,
  })  : bgColor = bgColor ?? const Color(0xFFD8F276),
        iconColor = iconColor ?? const Color(0xFF10544F),
        label = label ?? 'Entradas e saídas',
        isLocked = isLocked ?? false,
        concluida = concluida ?? false,
        statusText = statusText ?? '',
        missaoId = missaoId ?? 'missao2';

  final Color bgColor;
  final Widget? icon;
  final Color iconColor;
  final String label;
  final bool isLocked;
  final bool concluida;
  final String statusText;
  final String missaoId;
  final Future<void> Function()? aoConcluirMissao;

  @override
  State<MissionNodeWidget> createState() => _MissionNodeWidgetState();
}

class _MissionNodeWidgetState extends State<MissionNodeWidget> {
  late MissionNodeModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => MissionNodeModel());
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      splashColor: Colors.transparent,
      focusColor: Colors.transparent,
      hoverColor: Colors.transparent,
      highlightColor: Colors.transparent,
      onTap: () async {
        if (valueOrDefault<bool>(
          widget.isLocked,
          false,
        )) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Esta missão estará disponível em breve.',
                style: TextStyle(),
              ),
              duration: Duration(milliseconds: 4000),
            ),
          );
        } else {
          final concluiu = await context.pushNamed<bool>(
            PageLicaoWidget.routeName,
            queryParameters: {
              'missaoId': serializeParam(
                widget.missaoId,
                ParamType.String,
              ),
              'concluida': serializeParam(
                widget.concluida,
                ParamType.bool,
              ),
            }.withoutNulls,
          );
          if (concluiu == true) await widget.aoConcluirMissao?.call();
        }
      },
      child: Row(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 56.0,
                height: 56.0,
                decoration: BoxDecoration(
                  color: valueOrDefault<Color>(
                    widget.bgColor,
                    const Color(0xFFD8F276),
                  ),
                  borderRadius: BorderRadius.circular(9999.0),
                  shape: BoxShape.rectangle,
                  border: Border.all(
                    color: Colors.transparent,
                    width: 4.0,
                  ),
                ),
                alignment: const AlignmentDirectional(0.0, 0.0),
                child: widget.icon!,
              ),
            ],
          ),
          Expanded(
            flex: 1,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  valueOrDefault<String>(
                    widget.label,
                    'Entradas e saídas',
                  ),
                  style: FlutterFlowTheme.of(context).titleMedium.override(
                        font: GoogleFonts.interTight(
                          fontWeight: FontWeight.bold,
                          fontStyle: FlutterFlowTheme.of(context)
                              .titleMedium
                              .fontStyle,
                        ),
                        color: valueOrDefault<Color>(
                          valueOrDefault<bool>(
                            widget.isLocked,
                            false,
                          )
                              ? FlutterFlowTheme.of(context).secondaryText
                              : FlutterFlowTheme.of(context).primaryText,
                          const Color(0x00000000),
                        ),
                        letterSpacing: 0.0,
                        fontWeight: FontWeight.bold,
                        fontStyle:
                            FlutterFlowTheme.of(context).titleMedium.fontStyle,
                        lineHeight: 1.4,
                      ),
                ),
                if (valueOrDefault<bool>(
                  widget.statusText != '' ? true : false,
                  false,
                ))
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFD8F276),
                      borderRadius: BorderRadius.circular(9999.0),
                      shape: BoxShape.rectangle,
                    ),
                    child: Padding(
                      padding:
                          const EdgeInsetsDirectional.fromSTEB(4.0, 8.0, 4.0, 8.0),
                      child: Container(
                        child: Text(
                          widget.statusText,
                          style:
                              FlutterFlowTheme.of(context).labelSmall.override(
                                    font: GoogleFonts.inter(
                                      fontWeight: FontWeight.bold,
                                      fontStyle: FlutterFlowTheme.of(context)
                                          .labelSmall
                                          .fontStyle,
                                    ),
                                    color: const Color(0xFF10544F),
                                    letterSpacing: 0.0,
                                    fontWeight: FontWeight.bold,
                                    fontStyle: FlutterFlowTheme.of(context)
                                        .labelSmall
                                        .fontStyle,
                                    lineHeight: 1.4,
                                  ),
                        ),
                      ),
                    ),
                  ),
              ].divide(const SizedBox(height: 4.0)),
            ),
          ),
        ].divide(const SizedBox(width: 16.0)),
      ),
    );
  }
}
