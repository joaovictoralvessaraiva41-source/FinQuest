import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'badge_card_model.dart';
export 'badge_card_model.dart';

class BadgeCardWidget extends StatefulWidget {
  const BadgeCardWidget({
    super.key,
    Color? bgColor,
    bool? locked,
    this.icon,
    Color? iconColor,
    String? title,
    String? desc,
    String? status,
    this.lockedSlot,
  })  : bgColor = bgColor ?? const Color(0xFFE4F2D7),
        locked = locked ?? false,
        iconColor = iconColor ?? const Color(0xFF10544F),
        title = title ?? 'Primeiros passos',
        desc = desc ?? 'Conclua sua primeira missão.',
        status = status ?? 'Conquistada';

  final Color bgColor;
  final bool locked;
  final Widget? icon;
  final Color iconColor;
  final String title;
  final String desc;
  final String status;
  final Widget Function()? lockedSlot;

  @override
  State<BadgeCardWidget> createState() => _BadgeCardWidgetState();
}

class _BadgeCardWidgetState extends State<BadgeCardWidget> {
  late BadgeCardModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => BadgeCardModel());
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 170.0,
      decoration: BoxDecoration(
        color: valueOrDefault<Color>(
          widget.bgColor,
          const Color(0xFFE4F2D7),
        ),
        borderRadius: BorderRadius.circular(18.0),
        shape: BoxShape.rectangle,
        border: Border.all(
          color: valueOrDefault<Color>(
            valueOrDefault<bool>(
              widget.locked,
              false,
            )
                ? const Color(0xFFDDD8F4)
                : FlutterFlowTheme.of(context).alternate,
            const Color(0x00000000),
          ),
          width: 1.0,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Container(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 56.0,
                height: 56.0,
                decoration: BoxDecoration(
                  color: valueOrDefault<Color>(
                    valueOrDefault<bool>(
                      widget.locked,
                      false,
                    )
                        ? const Color(0x80FAFAF8)
                        : const Color(0x66FFFFFF),
                    const Color(0x00000000),
                  ),
                  borderRadius: BorderRadius.circular(9999.0),
                  shape: BoxShape.rectangle,
                ),
                alignment: const AlignmentDirectional(0.0, 0.0),
                child: Stack(
                  alignment: const AlignmentDirectional(-1.0, -1.0),
                  children: [
                    widget.icon!,
                    if (valueOrDefault<bool>(
                      widget.locked,
                      false,
                    ))
                      const Align(
                        alignment: AlignmentDirectional(1.0, 1.0),
                        child: Icon(
                          Icons.lock_rounded,
                          color: Color(0x66222827),
                          size: 16.0,
                        ),
                      ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    valueOrDefault<String>(
                      widget.title,
                      'Primeiros passos',
                    ),
                    textAlign: TextAlign.center,
                    style: FlutterFlowTheme.of(context).titleSmall.override(
                          font: GoogleFonts.interTight(
                            fontWeight: FontWeight.bold,
                            fontStyle: FlutterFlowTheme.of(context)
                                .titleSmall
                                .fontStyle,
                          ),
                          color: const Color(0xFF222827),
                          letterSpacing: 0.0,
                          fontWeight: FontWeight.bold,
                          fontStyle:
                              FlutterFlowTheme.of(context).titleSmall.fontStyle,
                        ),
                  ),
                  Text(
                    valueOrDefault<String>(
                      widget.desc,
                      'Conclua sua primeira missão.',
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: FlutterFlowTheme.of(context).labelSmall.override(
                          font: GoogleFonts.inter(
                            fontWeight: FlutterFlowTheme.of(context)
                                .labelSmall
                                .fontWeight,
                            fontStyle: FlutterFlowTheme.of(context)
                                .labelSmall
                                .fontStyle,
                          ),
                          color: const Color(0x99222827),
                          letterSpacing: 0.0,
                          fontWeight: FlutterFlowTheme.of(context)
                              .labelSmall
                              .fontWeight,
                          fontStyle:
                              FlutterFlowTheme.of(context).labelSmall.fontStyle,
                          lineHeight: 1.4,
                        ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ].divide(const SizedBox(height: 4.0)),
              ),
              Container(
                decoration: BoxDecoration(
                  color: valueOrDefault<Color>(
                    valueOrDefault<bool>(
                      widget.locked,
                      false,
                    )
                        ? const Color(0x0D222827)
                        : const Color(0x1A10544F),
                    const Color(0x00000000),
                  ),
                  borderRadius: BorderRadius.circular(9999.0),
                  shape: BoxShape.rectangle,
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16.0, 4.0, 16.0, 4.0),
                  child: Container(
                    child: Text(
                      valueOrDefault<String>(
                        widget.status,
                        'Conquistada',
                      ),
                      style: FlutterFlowTheme.of(context).labelSmall.override(
                            font: GoogleFonts.inter(
                              fontWeight: FontWeight.bold,
                              fontStyle: FlutterFlowTheme.of(context)
                                  .labelSmall
                                  .fontStyle,
                            ),
                            color: valueOrDefault<Color>(
                              valueOrDefault<bool>(
                                widget.locked,
                                false,
                              )
                                  ? const Color(0x66222827)
                                  : const Color(0xFF10544F),
                              const Color(0x00000000),
                            ),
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
            ].divide(const SizedBox(height: 8.0)),
          ),
        ),
      ),
    );
  }
}
