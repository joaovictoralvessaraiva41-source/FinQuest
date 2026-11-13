import '/backend/api_requests/missoes_api.dart';
import '/backend/sessao_autenticacao.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'page_missao_concluida_model.dart';
export 'page_missao_concluida_model.dart';

/// **1.
///
/// Screen Description:**
///
/// Create a mobile Achievement / Mission Completion Page (`ConquistaPage`)
/// for **FinQuest**, a gamified financial education app where users complete
/// missions, earn XP, and progress through their financial learning journey.
///
/// This screen appears after the user successfully finishes a mission or
/// challenge. Its purpose is to celebrate the completion, show the reward
/// earned, summarize the result, and offer the next actions.
///
/// The page should feel rewarding, encouraging, and visually clear, closely
/// matching the provided reference image.
///
/// **2. Visual Style:**
///
/// Use a clean, modern, minimalist, and friendly design consistent with the
/// existing FinQuest screens.
///
/// Maintain the FinQuest visual identity:
///
/// - Off-white background (#FAFAF8).
/// - Dark teal (#10544F) as the primary color.
/// - Lime green (#D8F276) for success highlights.
/// - Soft lavender (#DDD8F4) for secondary cards.
/// - Soft light green (#E4F2D7 or similar) for positive result cards.
/// - Dark text (#222827).
/// - Rounded cards, subtle shadows, soft borders, smooth spacing, and
/// minimalist icons.
/// - Bold typography similar to Inter.
///
/// The overall look should feel celebratory but still clean and organized,
/// with a strong focus on the achievement message and reward.
///
/// **3. Essential UI Elements:**
///
/// **Top Header:**
/// - Small centered text at the top: "06 / Conquista".
///
/// **Main Content Card / Layout:**
///
/// Create a vertically centered celebratory layout containing:
///
/// **Success Illustration:**
/// - A large visual icon at the top representing success or completion.
/// - Use a dark teal hexagon or badge with a white checkmark in the center.
/// - Behind it, include soft overlapping geometric shapes in lime green and
/// lavender, similar to the reference image.
/// - The illustration should feel playful and rewarding.
///
/// **Completion Message:**
/// - Large bold title: "Missão concluída."
/// - Subtitle below: "Mais um passo na sua jornada."
///
/// Both texts should be centered and visually prominent.
///
/// **XP Reward Section:**
/// - Large bold text: "+20 XP"
/// - Smaller subtitle below: "Experiência conquistada"
///
/// This section should be centered and highlighted as the main reward.
///
/// **Mission Badge Card:**
/// - A rounded lavender card showing the completed mission/unit.
/// - Medal or badge icon on the left.
/// - Text: "Primeiros passos"
///
/// The card should be horizontally centered and visually compact.
///
/// **Result Summary Card:**
/// - A rounded light-green success card below the mission badge.
/// - Check icon on the left.
/// - Main text: "Seu saldo foi de R$ 300."
/// - Smaller supporting text below: "R$ 1.200 − R$ 900 = R$ 300"
///
/// This card should clearly summarize the correct answer or completed
/// challenge result.
///
/// **Primary Action Button:**
/// - A wide dark teal button with rounded corners.
/// - White bold text: "Continuar"
///
/// This button should be visually prominent and prepared for future
/// navigation to the next screen or back to the mission flow.
///
/// **Secondary Action Button:**
/// - A second wide outlined button below the primary one.
/// - White or off-white background.
/// - Dark teal border.
/// - Dark text: "Revisar lição"
///
/// This button should allow the user to review the lesson content later.
///
/// **Additional Requirements:**
///
/// - Keep all visible UI text in Brazilian Portuguese.
/// - Create this screen as a full Page named `ConquistaPage`, not a reusable
/// Component.
/// - Use native, editable FlutterFlow widgets.
/// - Use only one page-level Scaffold.
/// - Use SafeArea for proper mobile display.
/// - Make the layout responsive for iOS and Android.
/// - Keep the page vertically balanced and centered, closely following the
/// proportions of the provided reference image.
/// - Do not include the main bottom navigation bar on this page.
/// - Use placeholder data for mission name, XP amount, and result summary.
/// - Prepare both buttons for future navigation actions.
/// - Do not implement backend logic yet.
/// - Do not add extra cards, sections, or decorative elements beyond what is
/// shown in the reference.
///
/// **Expected Result:**
///
/// A polished mission-completion screen that closely matches the provided
/// reference image, featuring a success illustration, completion message, XP
/// reward, mission badge, answer summary, and two clear action buttons.
///
/// Prioritize visual fidelity, clean structure, and consistency with the
/// FinQuest design system.
class PageMissaoConcluidaWidget extends StatefulWidget {
  const PageMissaoConcluidaWidget({
    super.key,
    String? missaoId,
    this.api,
    this.sessao,
  }) : missaoId = missaoId ?? 'missao2';

  final String missaoId;
  final MissoesApi? api;
  final SessaoAutenticacao? sessao;

  static String routeName = 'PageMissaoConcluida';
  static String routePath = '/pageMissaoConcluida';

  @override
  State<PageMissaoConcluidaWidget> createState() =>
      _PageMissaoConcluidaWidgetState();
}

class _PageMissaoConcluidaWidgetState extends State<PageMissaoConcluidaWidget> {
  late PageMissaoConcluidaModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();
  int? _pontosObtidos;
  String? _tituloMissao;

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => PageMissaoConcluidaModel());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _carregarResultado();
    });
  }

  Future<void> _carregarResultado() async {
    try {
      final api = widget.api ??
          MissoesApi(sessao: widget.sessao ?? SessaoAutenticacao.instance);
      final missoes = await api.listar();
      final missao = missoes.where((item) => item.codigo == widget.missaoId);
      if (!mounted || missao.isEmpty) return;
      setState(() {
        _pontosObtidos = missao.first.pontosObtidos;
        _tituloMissao = missao.first.titulo;
      });
    } on Object {
      // A tela continua neutra quando não consegue confirmar o resultado.
    }
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        body: SafeArea(
          top: true,
          child: Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 1,
                child: SingleChildScrollView(
                  primary: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                            20.0, 32.0, 20.0, 8.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(
                              width: 132.0,
                              height: 124.0,
                              child: Stack(
                                alignment: const AlignmentDirectional(0.0, 0.0),
                                children: [
                                  Opacity(
                                    opacity: 0.8,
                                    child: Transform.rotate(
                                      angle: 15.0 * (math.pi / 180),
                                      alignment:
                                          const AlignmentDirectional(0.0, 0.0),
                                      child: Container(
                                        width: 96.0,
                                        height: 96.0,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFD7F070),
                                          borderRadius:
                                              BorderRadius.circular(28.0),
                                          shape: BoxShape.rectangle,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Align(
                                    alignment:
                                        const AlignmentDirectional(0.0, 0.0),
                                    child: Container(
                                      width: 68.0,
                                      height: 78.0,
                                      decoration: BoxDecoration(
                                        color: FlutterFlowTheme.of(context)
                                            .primary,
                                        shape: BoxShape.rectangle,
                                      ),
                                      alignment:
                                          const AlignmentDirectional(0.0, 0.0),
                                      child: const Icon(
                                        Icons.check_rounded,
                                        color: Colors.white,
                                        size: 42.0,
                                      ),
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
                                  'Missão concluída.',
                                  textAlign: TextAlign.center,
                                  style: FlutterFlowTheme.of(context)
                                      .headlineMedium
                                      .override(
                                        font: GoogleFonts.interTight(
                                          fontWeight: FontWeight.bold,
                                          fontStyle:
                                              FlutterFlowTheme.of(context)
                                                  .headlineMedium
                                                  .fontStyle,
                                        ),
                                        color: FlutterFlowTheme.of(context)
                                            .primaryText,
                                        letterSpacing: 0.0,
                                        fontWeight: FontWeight.bold,
                                        fontStyle: FlutterFlowTheme.of(context)
                                            .headlineMedium
                                            .fontStyle,
                                      ),
                                ),
                                Text(
                                  'Mais um passo na sua jornada.',
                                  textAlign: TextAlign.center,
                                  style: FlutterFlowTheme.of(context)
                                      .bodyMedium
                                      .override(
                                        font: GoogleFonts.inter(
                                          fontWeight:
                                              FlutterFlowTheme.of(context)
                                                  .bodyMedium
                                                  .fontWeight,
                                          fontStyle:
                                              FlutterFlowTheme.of(context)
                                                  .bodyMedium
                                                  .fontStyle,
                                        ),
                                        color: FlutterFlowTheme.of(context)
                                            .secondaryText,
                                        letterSpacing: 0.0,
                                        fontWeight: FlutterFlowTheme.of(context)
                                            .bodyMedium
                                            .fontWeight,
                                        fontStyle: FlutterFlowTheme.of(context)
                                            .bodyMedium
                                            .fontStyle,
                                      ),
                                ),
                              ].divide(const SizedBox(height: 4.0)),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  _pontosObtidos == null
                                      ? '— XP'
                                      : '+$_pontosObtidos XP',
                                  textAlign: TextAlign.center,
                                  style: FlutterFlowTheme.of(context)
                                      .displaySmall
                                      .override(
                                        font: GoogleFonts.interTight(
                                          fontWeight: FontWeight.bold,
                                          fontStyle:
                                              FlutterFlowTheme.of(context)
                                                  .displaySmall
                                                  .fontStyle,
                                        ),
                                        color: FlutterFlowTheme.of(context)
                                            .primary,
                                        letterSpacing: 0.0,
                                        fontWeight: FontWeight.bold,
                                        fontStyle: FlutterFlowTheme.of(context)
                                            .displaySmall
                                            .fontStyle,
                                      ),
                                ),
                                Text(
                                  'Experiência conquistada',
                                  textAlign: TextAlign.center,
                                  style: FlutterFlowTheme.of(context)
                                      .labelMedium
                                      .override(
                                        font: GoogleFonts.inter(
                                          fontWeight:
                                              FlutterFlowTheme.of(context)
                                                  .labelMedium
                                                  .fontWeight,
                                          fontStyle:
                                              FlutterFlowTheme.of(context)
                                                  .labelMedium
                                                  .fontStyle,
                                        ),
                                        color: FlutterFlowTheme.of(context)
                                            .secondaryText,
                                        letterSpacing: 0.0,
                                        fontWeight: FlutterFlowTheme.of(context)
                                            .labelMedium
                                            .fontWeight,
                                        fontStyle: FlutterFlowTheme.of(context)
                                            .labelMedium
                                            .fontStyle,
                                      ),
                                ),
                              ].divide(const SizedBox(height: 0.0)),
                            ),
                            Container(
                              width: double.infinity,
                              height: 72.0,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE4F2D7),
                                borderRadius: BorderRadius.circular(16.0),
                                border: Border.all(
                                  color: const Color(0xFFD0E8C0),
                                  width: 1.0,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsetsDirectional.fromSTEB(
                                    14.0, 12.0, 14.0, 12.0),
                                child: Row(
                                  mainAxisSize: MainAxisSize.max,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 32.0,
                                      height: 32.0,
                                      decoration: BoxDecoration(
                                        color: FlutterFlowTheme.of(context)
                                            .primary,
                                        shape: BoxShape.circle,
                                      ),
                                      alignment:
                                          const AlignmentDirectional(0.0, 0.0),
                                      child: const Icon(
                                        Icons.check_rounded,
                                        color: Colors.white,
                                        size: 18.0,
                                      ),
                                    ),
                                    Column(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _tituloMissao ??
                                              (widget.missaoId == 'missao3'
                                                  ? 'Desejos e necessidades'
                                                  : 'Missão concluída'),
                                          style: FlutterFlowTheme.of(context)
                                              .bodyMedium
                                              .override(
                                                font: GoogleFonts.inter(
                                                  fontWeight: FontWeight.bold,
                                                  fontStyle:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .bodyMedium
                                                          .fontStyle,
                                                ),
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .primaryText,
                                                letterSpacing: 0.0,
                                                fontWeight: FontWeight.bold,
                                                fontStyle:
                                                    FlutterFlowTheme.of(context)
                                                        .bodyMedium
                                                        .fontStyle,
                                              ),
                                        ),
                                        Text(
                                          widget.missaoId == 'missao3'
                                              ? 'Você identificou um desejo.'
                                              : widget.missaoId == 'missao1'
                                                  ? 'R\$ 1.200 − R\$ 600 = R\$ 600'
                                                  : 'R\$ 1.200 − R\$ 900 = R\$ 300',
                                          style: FlutterFlowTheme.of(context)
                                              .bodySmall
                                              .override(
                                                font: GoogleFonts.inter(
                                                  fontWeight:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .bodySmall
                                                          .fontWeight,
                                                  fontStyle:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .bodySmall
                                                          .fontStyle,
                                                ),
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .secondaryText,
                                                letterSpacing: 0.0,
                                                fontWeight:
                                                    FlutterFlowTheme.of(context)
                                                        .bodySmall
                                                        .fontWeight,
                                                fontStyle:
                                                    FlutterFlowTheme.of(context)
                                                        .bodySmall
                                                        .fontStyle,
                                              ),
                                        ),
                                      ].divide(const SizedBox(height: 3.0)),
                                    ),
                                  ].divide(const SizedBox(width: 12.0)),
                                ),
                              ),
                            ),
                          ].divide(const SizedBox(height: 20.0)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding:
                    const EdgeInsetsDirectional.fromSTEB(20.0, 0.0, 20.0, 24.0),
                child: FFButtonWidget(
                  onPressed: () async {
                    context.pop(true);
                  },
                  text: 'Continuar',
                  options: FFButtonOptions(
                    width: double.infinity,
                    height: 50.0,
                    padding: const EdgeInsetsDirectional.fromSTEB(
                        0.0, 0.0, 0.0, 0.0),
                    iconPadding: const EdgeInsetsDirectional.fromSTEB(
                        0.0, 0.0, 0.0, 0.0),
                    color: FlutterFlowTheme.of(context).primary,
                    textStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16.0,
                    ),
                    borderRadius: BorderRadius.circular(12.0),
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
