import '/backend/api_requests/missoes_api.dart';
import '/backend/api_requests/autenticacao_api.dart';
import '/backend/sessao_autenticacao.dart';
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'page_desafios_model.dart';
export 'page_desafios_model.dart';

/// **1.
///
/// Screen Description:**
///
/// Create a mobile Challenge Page (`DesafioPage`) for **FinQuest**, a
/// gamified financial education application where users learn personal
/// finance through interactive lessons, quizzes, challenges, and XP rewards.
///
/// This screen represents an interactive financial quiz where users answer
/// multiple-choice questions to test their knowledge.
///
/// The challenge should present a financial situation, display relevant
/// values, allow users to select an answer, and provide a button to verify
/// their response.
///
/// The interface should be simple, intuitive, educational, and engaging,
/// closely following the provided reference image.
///
/// **2. Visual Style:**
///
/// Use a clean, modern, minimalist, and friendly design consistent with the
/// existing FinQuest HomePage and MissoesPage.
///
/// Maintain the FinQuest visual identity:
///
/// - Off-white background (#FAFAF8).
/// - Dark teal (#10544F) as the primary color.
/// - Lime green (#D8F276) for correct answers and highlights.
/// - Soft lavender (#DDD8F4) for financial information cards.
/// - Dark text (#222827).
/// - Light gray borders (#B8C1C2).
/// - Rounded corners, subtle shadows, compact spacing, and minimalist icons.
/// - Modern typography similar to Inter.
///
/// The layout should closely resemble the provided reference image, with
/// clear visual hierarchy, large readable question text, and interactive
/// answer cards.
///
/// **3. Essential UI Elements:**
///
/// **Top Challenge Navigation:**
///
/// Create a horizontal navigation section at the top containing:
///
/// - A close (X) icon on the left.
/// - A horizontal progress bar in dark teal, showing approximately 90%
/// completion.
/// - A progress label on the right: "5 de 5".
///
/// The close icon should be prepared to navigate back to the previous screen.
///
/// **Audio Button:**
///
/// Below the progress bar, add a small rounded light-gray button containing:
///
/// - Speaker icon.
/// - Text: "Ouvir".
///
/// This button should be prepared for future text-to-speech functionality.
///
/// **Challenge Header:**
///
/// Create a compact section containing:
///
/// - A small vertical lime-green accent line on the left.
/// - Small uppercase label: "ENTRADAS E SAÍDAS".
/// - Large bold title: "Saldo do mês".
///
/// **Question Section:**
///
/// Display the following financial scenario using large, readable text:
///
/// "Você recebeu R$ 1.200 e gastou R$ 900 no mês. Qual foi o saldo?"
///
/// The text should be left-aligned and visually prominent.
///
/// **Financial Value Cards:**
///
/// Below the question, add two small rounded cards side by side:
///
/// - **Income Card:** Soft light-green background, containing "+ R$ 1.200" in
/// bold dark text.
/// - **Expense Card:** Soft lavender background, containing "− R$ 900" in
/// bold dark text.
///
/// Use balanced spacing and equal card widths.
///
/// **Multiple-Choice Answer Section:**
///
/// Create three vertically stacked answer cards with rounded corners, thin
/// borders, and radio-button-style selection indicators on the left.
///
/// - **Option 1:** "R$ 200" — unselected, white background, gray border,
/// empty circular indicator.
/// - **Option 2:** "R$ 300" — selected, pale lime-green background, dark teal
/// border, filled circular indicator with a white checkmark.
/// - **Option 3:** "R$ 400" — unselected, white background, gray border,
/// empty circular indicator.
///
/// Only one answer can be selected at a time.
///
/// The selected answer should be visually highlighted with a green background
/// and dark teal border.
///
/// **Primary Action Button:**
///
/// At the bottom of the challenge content, add a wide dark teal button
/// containing:
///
/// "Verificar"
///
/// Use white bold text, rounded corners, and a prominent design.
///
/// The button should be prepared to validate the selected answer and display
/// feedback in a future implementation.
///
/// **Additional Requirements:**
///
/// - Keep all visible UI text in Brazilian Portuguese.
/// - Create the screen as a full Page named `DesafioPage`, not a reusable
/// Component.
/// - Use native, editable FlutterFlow widgets.
/// - Use only one page-level Scaffold to avoid nested Scaffold errors.
/// - Use SafeArea for proper display on iOS and Android.
/// - Make the layout responsive for different mobile screen sizes.
/// - Keep the "Verificar" button near the bottom of the screen.
/// - Do not include the main bottom navigation bar on this page.
/// - Use placeholder data for the question, progress, and answer options.
/// - Prepare the answer cards for future selection logic and backend
/// integration.
/// - The initial selected answer should be "R$ 300", matching the reference
/// image.
/// - Do not implement backend logic or actual answer validation yet.
/// - Avoid adding unnecessary sections or decorative elements.
///
/// **Expected Result:**
///
/// A polished, compact, interactive financial challenge screen that closely
/// matches the provided reference image, featuring a progress indicator,
/// financial scenario, income and expense cards, multiple-choice answers, and
/// a prominent verification button.
///
/// Prioritize visual accuracy, readability, and consistency with the existing
/// FinQuest design system.
class PageDesafiosWidget extends StatefulWidget {
  const PageDesafiosWidget({
    super.key,
    String? missaoId,
    this.api,
    this.sessao,
  }) : missaoId = missaoId ?? 'missao2';

  final String missaoId;
  final MissoesApi? api;
  final SessaoAutenticacao? sessao;

  static String routeName = 'PageDesafios';
  static String routePath = '/pageDesafios';

  @override
  State<PageDesafiosWidget> createState() => _PageDesafiosWidgetState();
}

class _PageDesafiosWidgetState extends State<PageDesafiosWidget> {
  late PageDesafiosModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  String get _opcaoCorreta => 'R\$ 300';

  String _textoOpcao(String opcao) {
    if (widget.missaoId == 'missao1') {
      return switch (opcao) {
        'R\$ 200' => 'R\$ 400',
        'R\$ 300' => 'R\$ 600',
        _ => 'R\$ 800',
      };
    }
    if (widget.missaoId == 'missao3') {
      return switch (opcao) {
        'R\$ 200' => 'Necessidade',
        'R\$ 300' => 'Desejo',
        _ => 'Pode esperar',
      };
    }
    return opcao;
  }

  String _respostaParaApi() => switch (widget.missaoId) {
        'missao1' => 'R\$ 600',
        'missao3' => 'Desejo',
        _ => 'R\$ 300',
      };

  String get _titulo =>
      widget.missaoId == 'missao3' ? 'Desejos e necessidades' : 'Saldo do mês';

  String get _pergunta => widget.missaoId == 'missao3'
      ? 'Comprar um videogame novo quando você já tem um funcionando é uma necessidade ou um desejo?'
      : widget.missaoId == 'missao1'
          ? 'Você recebeu R\$ 1.200 e gastou R\$ 600. Qual foi o saldo?'
          : 'Você recebeu R\$ 1.200 e gastou R\$ 900 no mês. Qual foi o saldo?';

  Future<void> _concluir() async {
    try {
      await (widget.api ??
              MissoesApi(sessao: widget.sessao ?? SessaoAutenticacao.instance))
          .concluir(widget.missaoId, [_respostaParaApi()]);
      if (!mounted) return;
      final concluiu = await context.pushNamed<bool>(
        PageMissaoConcluidaWidget.routeName,
        queryParameters: {
          'missaoId': serializeParam(widget.missaoId, ParamType.String),
        }.withoutNulls,
        extra: <String, dynamic>{
          '__transition_info__': const TransitionInfo(
            hasTransition: true,
            transitionType: PageTransitionType.fade,
            duration: Duration(milliseconds: 350),
          ),
        },
      );
      if (!mounted || concluiu != true) return;
      context.pop(true);
    } on FalhaMissoes catch (falha) {
      if (!mounted) return;
      _model.answerVerifiedCorrectly = false;
      _model.answerVerifiedIncorrectly = true;
      safeSetState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(falha.mensagem)),
      );
    } on FalhaAutenticacao catch (falha) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(falha.mensagem)),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => PageDesafiosModel());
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
                child: ListView(
                  padding: EdgeInsets.zero,
                  primary: false,
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                          20.0, 14.0, 20.0, 16.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment:
                            (FFMainAxisAlignment.start).flutterValue,
                        crossAxisAlignment:
                            (FFCrossAxisAlignment.stretch).flutterValue,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.max,
                            mainAxisAlignment:
                                (FFMainAxisAlignment.start).flutterValue,
                            crossAxisAlignment:
                                (FFCrossAxisAlignment.center).flutterValue,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              FlutterFlowIconButton(
                                borderRadius: 8.0,
                                buttonSize: 40.0,
                                fillColor: Colors.transparent,
                                icon: Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  color: FlutterFlowTheme.of(context).primary,
                                  size: 20.0,
                                ),
                                onPressed: () async {
                                  context.safePop();
                                },
                              ),
                              Expanded(
                                flex: 1,
                                child: LinearPercentIndicator(
                                  percent: 1.0,
                                  lineHeight: 8.0,
                                  animation: true,
                                  animateFromLastPercent: true,
                                  progressColor:
                                      FlutterFlowTheme.of(context).primary,
                                  backgroundColor:
                                      FlutterFlowTheme.of(context).alternate,
                                  barRadius: const Radius.circular(9999.0),
                                  padding: EdgeInsets.zero,
                                ),
                              ),
                              Text(
                                '1 de 1',
                                style: FlutterFlowTheme.of(context)
                                    .labelMedium
                                    .override(
                                      font: GoogleFonts.inter(
                                        fontWeight: FontWeight.bold,
                                        fontStyle: FlutterFlowTheme.of(context)
                                            .labelMedium
                                            .fontStyle,
                                      ),
                                      color: FlutterFlowTheme.of(context)
                                          .primaryText,
                                      letterSpacing: 0.0,
                                      fontWeight: FontWeight.bold,
                                      fontStyle: FlutterFlowTheme.of(context)
                                          .labelMedium
                                          .fontStyle,
                                    ),
                              ),
                            ].divide(const SizedBox(width: 12.0)),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.max,
                            mainAxisAlignment:
                                (FFMainAxisAlignment.start).flutterValue,
                            crossAxisAlignment:
                                (FFCrossAxisAlignment.center).flutterValue,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Container(
                                width: 4.0,
                                height: 16.0,
                                decoration: BoxDecoration(
                                  color: FlutterFlowTheme.of(context).secondary,
                                  borderRadius: BorderRadius.circular(9999.0),
                                  shape: BoxShape.rectangle,
                                ),
                              ),
                              Text(
                                widget.missaoId == 'missao3'
                                    ? 'DESEJOS E NECESSIDADES'
                                    : 'ENTRADAS E SAÍDAS',
                                style: FlutterFlowTheme.of(context)
                                    .labelSmall
                                    .override(
                                      font: GoogleFonts.inter(
                                        fontWeight: FontWeight.bold,
                                        fontStyle: FlutterFlowTheme.of(context)
                                            .labelSmall
                                            .fontStyle,
                                      ),
                                      color:
                                          FlutterFlowTheme.of(context).primary,
                                      letterSpacing: 0.0,
                                      fontWeight: FontWeight.bold,
                                      fontStyle: FlutterFlowTheme.of(context)
                                          .labelSmall
                                          .fontStyle,
                                    ),
                              ),
                            ].divide(const SizedBox(width: 8.0)),
                          ),
                          Text(
                            _titulo,
                            style: FlutterFlowTheme.of(context)
                                .headlineMedium
                                .override(
                                  font: GoogleFonts.interTight(
                                    fontWeight: FontWeight.bold,
                                    fontStyle: FlutterFlowTheme.of(context)
                                        .headlineMedium
                                        .fontStyle,
                                  ),
                                  color:
                                      FlutterFlowTheme.of(context).primaryText,
                                  letterSpacing: 0.0,
                                  fontWeight: FontWeight.bold,
                                  fontStyle: FlutterFlowTheme.of(context)
                                      .headlineMedium
                                      .fontStyle,
                                ),
                          ),
                          Text(
                            _pergunta,
                            style: FlutterFlowTheme.of(context)
                                .titleLarge
                                .override(
                                  font: GoogleFonts.interTight(
                                    fontWeight: FlutterFlowTheme.of(context)
                                        .titleLarge
                                        .fontWeight,
                                    fontStyle: FlutterFlowTheme.of(context)
                                        .titleLarge
                                        .fontStyle,
                                  ),
                                  color:
                                      FlutterFlowTheme.of(context).primaryText,
                                  letterSpacing: 0.0,
                                  fontWeight: FlutterFlowTheme.of(context)
                                      .titleLarge
                                      .fontWeight,
                                  fontStyle: FlutterFlowTheme.of(context)
                                      .titleLarge
                                      .fontStyle,
                                  lineHeight: 1.4,
                                ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.max,
                            mainAxisAlignment:
                                (FFMainAxisAlignment.start).flutterValue,
                            crossAxisAlignment:
                                (FFCrossAxisAlignment.center).flutterValue,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Expanded(
                                flex: 1,
                                child: Container(
                                  height: 56.0,
                                  decoration: BoxDecoration(
                                    color: const Color(0x4DD8F276),
                                    borderRadius: BorderRadius.circular(16.0),
                                    border: Border.all(
                                      color: FlutterFlowTheme.of(context)
                                          .secondary,
                                      width: 1.0,
                                    ),
                                  ),
                                  alignment:
                                      const AlignmentDirectional(0.0, 0.0),
                                  child: Text(
                                    widget.missaoId == 'missao3'
                                        ? 'Compra planejada'
                                        : '+ R\$ 1.200',
                                    textAlign: TextAlign.center,
                                    style: FlutterFlowTheme.of(context)
                                        .titleMedium
                                        .override(
                                          font: GoogleFonts.interTight(
                                            fontWeight: FontWeight.bold,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .titleMedium
                                                    .fontStyle,
                                          ),
                                          color: FlutterFlowTheme.of(context)
                                              .primaryText,
                                          letterSpacing: 0.0,
                                          fontWeight: FontWeight.bold,
                                          fontStyle:
                                              FlutterFlowTheme.of(context)
                                                  .titleMedium
                                                  .fontStyle,
                                        ),
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 1,
                                child: Container(
                                  height: 56.0,
                                  decoration: BoxDecoration(
                                    color:
                                        FlutterFlowTheme.of(context).tertiary,
                                    borderRadius: BorderRadius.circular(16.0),
                                  ),
                                  alignment:
                                      const AlignmentDirectional(0.0, 0.0),
                                  child: Text(
                                    widget.missaoId == 'missao3'
                                        ? 'Compra desejada'
                                        : widget.missaoId == 'missao1'
                                            ? '− R\$ 600'
                                            : '− R\$ 900',
                                    textAlign: TextAlign.center,
                                    style: FlutterFlowTheme.of(context)
                                        .titleMedium
                                        .override(
                                          font: GoogleFonts.interTight(
                                            fontWeight: FontWeight.bold,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .titleMedium
                                                    .fontStyle,
                                          ),
                                          color: FlutterFlowTheme.of(context)
                                              .primaryText,
                                          letterSpacing: 0.0,
                                          fontWeight: FontWeight.bold,
                                          fontStyle:
                                              FlutterFlowTheme.of(context)
                                                  .titleMedium
                                                  .fontStyle,
                                        ),
                                  ),
                                ),
                              ),
                            ].divide(const SizedBox(width: 12.0)),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment:
                                (FFMainAxisAlignment.start).flutterValue,
                            crossAxisAlignment:
                                (FFCrossAxisAlignment.stretch).flutterValue,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              InkWell(
                                splashColor: Colors.transparent,
                                focusColor: Colors.transparent,
                                hoverColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                onTap: () async {
                                  if (!_model.answerVerifiedCorrectly!) {
                                    _model.selectedAnswer = 'R\$ 200';
                                    safeSetState(() {});
                                    _model.answerVerifiedIncorrectly = false;
                                    safeSetState(() {});
                                  }
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: () {
                                      if (_model.answerVerifiedIncorrectly! &&
                                          (_model.selectedAnswer ==
                                              'R\$ 200')) {
                                        return FlutterFlowTheme.of(context)
                                            .answerIncorrectBackground;
                                      } else if (_model.selectedAnswer ==
                                          'R\$ 200') {
                                        return const Color(0x33D8F276);
                                      } else {
                                        return FlutterFlowTheme.of(context)
                                            .secondaryBackground;
                                      }
                                    }(),
                                    borderRadius: BorderRadius.circular(24.0),
                                    shape: BoxShape.rectangle,
                                    border: Border.all(
                                      color: () {
                                        if (_model.answerVerifiedIncorrectly! &&
                                            (_model.selectedAnswer ==
                                                'R\$ 200')) {
                                          return FlutterFlowTheme.of(context)
                                              .answerIncorrectBorder;
                                        } else if (_model.selectedAnswer ==
                                            'R\$ 200') {
                                          return const Color(0xFF10544F);
                                        } else {
                                          return const Color(0xFFB8C1C2);
                                        }
                                      }(),
                                      width: 2.0,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Container(
                                      child: Padding(
                                        padding: const EdgeInsets.all(16.0),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          mainAxisAlignment:
                                              (FFMainAxisAlignment.start)
                                                  .flutterValue,
                                          crossAxisAlignment:
                                              (FFCrossAxisAlignment.center)
                                                  .flutterValue,
                                          textBaseline: TextBaseline.alphabetic,
                                          children: [
                                            Container(
                                              width: 24.0,
                                              height: 24.0,
                                              decoration: BoxDecoration(
                                                color: () {
                                                  if (_model
                                                          .answerVerifiedIncorrectly! &&
                                                      (_model.selectedAnswer ==
                                                          'R\$ 200')) {
                                                    return FlutterFlowTheme.of(
                                                            context)
                                                        .answerIncorrectBorder;
                                                  } else if (_model
                                                          .selectedAnswer ==
                                                      'R\$ 200') {
                                                    return const Color(
                                                        0xFF10544F);
                                                  } else {
                                                    return Colors.transparent;
                                                  }
                                                }(),
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        9999.0),
                                                shape: BoxShape.rectangle,
                                                border: Border.all(
                                                  color: () {
                                                    if (_model
                                                            .answerVerifiedIncorrectly! &&
                                                        (_model.selectedAnswer ==
                                                            'R\$ 200')) {
                                                      return FlutterFlowTheme
                                                              .of(context)
                                                          .answerIncorrectBorder;
                                                    } else if (_model
                                                            .selectedAnswer ==
                                                        'R\$ 200') {
                                                      return const Color(
                                                          0xFF10544F);
                                                    } else {
                                                      return const Color(
                                                          0xFFB8C1C2);
                                                    }
                                                  }(),
                                                  width: 2.0,
                                                ),
                                              ),
                                              alignment:
                                                  const AlignmentDirectional(
                                                      0.0, 0.0),
                                              child: Stack(
                                                alignment:
                                                    const AlignmentDirectional(
                                                        0.0, 0.0),
                                                children: [
                                                  if (_model
                                                          .answerVerifiedIncorrectly! &&
                                                      (_model.selectedAnswer ==
                                                          'R\$ 200'))
                                                    Icon(
                                                      Icons.close_rounded,
                                                      color: FlutterFlowTheme
                                                              .of(context)
                                                          .answerIncorrectBorder,
                                                      size: 16.0,
                                                    ),
                                                ],
                                              ),
                                            ),
                                            Text(
                                              _textoOpcao('R\$ 200'),
                                              style: FlutterFlowTheme.of(
                                                      context)
                                                  .titleMedium
                                                  .override(
                                                    font:
                                                        GoogleFonts.interTight(
                                                      fontWeight:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .titleMedium
                                                              .fontWeight,
                                                      fontStyle:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .titleMedium
                                                              .fontStyle,
                                                    ),
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .primaryText,
                                                    letterSpacing: 0.0,
                                                    fontWeight:
                                                        FlutterFlowTheme.of(
                                                                context)
                                                            .titleMedium
                                                            .fontWeight,
                                                    fontStyle:
                                                        FlutterFlowTheme.of(
                                                                context)
                                                            .titleMedium
                                                            .fontStyle,
                                                    lineHeight: 1.4,
                                                  ),
                                            ),
                                          ].divide(const SizedBox(width: 16.0)),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              InkWell(
                                splashColor: Colors.transparent,
                                focusColor: Colors.transparent,
                                hoverColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                onTap: () async {
                                  if (!_model.answerVerifiedCorrectly!) {
                                    _model.selectedAnswer = 'R\$ 300';
                                    safeSetState(() {});
                                    _model.answerVerifiedIncorrectly = false;
                                    safeSetState(() {});
                                  }
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: () {
                                      if (_model.answerVerifiedCorrectly! &&
                                          (_model.selectedAnswer ==
                                              'R\$ 300')) {
                                        return FlutterFlowTheme.of(context)
                                            .answerCorrectBackground;
                                      } else if (_model.selectedAnswer ==
                                          'R\$ 300') {
                                        return const Color(0x33D8F276);
                                      } else {
                                        return FlutterFlowTheme.of(context)
                                            .secondaryBackground;
                                      }
                                    }(),
                                    borderRadius: BorderRadius.circular(24.0),
                                    shape: BoxShape.rectangle,
                                    border: Border.all(
                                      color: () {
                                        if (_model.answerVerifiedCorrectly! &&
                                            (_model.selectedAnswer ==
                                                'R\$ 300')) {
                                          return FlutterFlowTheme.of(context)
                                              .answerCorrectBorder;
                                        } else if (_model.selectedAnswer ==
                                            'R\$ 300') {
                                          return const Color(0xFF10544F);
                                        } else {
                                          return const Color(0xFFB8C1C2);
                                        }
                                      }(),
                                      width: 2.0,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Container(
                                      child: Padding(
                                        padding: const EdgeInsets.all(16.0),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          mainAxisAlignment:
                                              (FFMainAxisAlignment.start)
                                                  .flutterValue,
                                          crossAxisAlignment:
                                              (FFCrossAxisAlignment.center)
                                                  .flutterValue,
                                          textBaseline: TextBaseline.alphabetic,
                                          children: [
                                            Container(
                                              width: 24.0,
                                              height: 24.0,
                                              decoration: BoxDecoration(
                                                color: () {
                                                  if (_model
                                                          .answerVerifiedCorrectly! &&
                                                      (_model.selectedAnswer ==
                                                          'R\$ 300')) {
                                                    return FlutterFlowTheme.of(
                                                            context)
                                                        .answerCorrectBorder;
                                                  } else if (_model
                                                          .selectedAnswer ==
                                                      'R\$ 300') {
                                                    return const Color(
                                                        0xFF10544F);
                                                  } else {
                                                    return Colors.transparent;
                                                  }
                                                }(),
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        9999.0),
                                                shape: BoxShape.rectangle,
                                                border: Border.all(
                                                  color: () {
                                                    if (_model
                                                            .answerVerifiedCorrectly! &&
                                                        (_model.selectedAnswer ==
                                                            'R\$ 300')) {
                                                      return FlutterFlowTheme
                                                              .of(context)
                                                          .answerCorrectBorder;
                                                    } else if (_model
                                                            .selectedAnswer ==
                                                        'R\$ 300') {
                                                      return const Color(
                                                          0xFF10544F);
                                                    } else {
                                                      return const Color(
                                                          0xFFB8C1C2);
                                                    }
                                                  }(),
                                                  width: 2.0,
                                                ),
                                              ),
                                              alignment:
                                                  const AlignmentDirectional(
                                                      0.0, 0.0),
                                              child: Visibility(
                                                visible: (_model
                                                            .selectedAnswer ==
                                                        'R\$ 300') &&
                                                    _model
                                                        .answerVerifiedCorrectly!,
                                                child: Icon(
                                                  Icons.check_rounded,
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .answerCorrectBorder,
                                                  size: 16.0,
                                                ),
                                              ),
                                            ),
                                            Text(
                                              _textoOpcao('R\$ 300'),
                                              style: FlutterFlowTheme.of(
                                                      context)
                                                  .titleMedium
                                                  .override(
                                                    font:
                                                        GoogleFonts.interTight(
                                                      fontWeight:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .titleMedium
                                                              .fontWeight,
                                                      fontStyle:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .titleMedium
                                                              .fontStyle,
                                                    ),
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .primaryText,
                                                    letterSpacing: 0.0,
                                                    fontWeight:
                                                        FlutterFlowTheme.of(
                                                                context)
                                                            .titleMedium
                                                            .fontWeight,
                                                    fontStyle:
                                                        FlutterFlowTheme.of(
                                                                context)
                                                            .titleMedium
                                                            .fontStyle,
                                                    lineHeight: 1.4,
                                                  ),
                                            ),
                                          ].divide(const SizedBox(width: 16.0)),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              InkWell(
                                splashColor: Colors.transparent,
                                focusColor: Colors.transparent,
                                hoverColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                onTap: () async {
                                  if (!_model.answerVerifiedCorrectly!) {
                                    _model.selectedAnswer = 'R\$ 400';
                                    safeSetState(() {});
                                    _model.answerVerifiedIncorrectly = false;
                                    safeSetState(() {});
                                  }
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: () {
                                      if (_model.answerVerifiedIncorrectly! &&
                                          (_model.selectedAnswer ==
                                              'R\$ 400')) {
                                        return FlutterFlowTheme.of(context)
                                            .answerIncorrectBackground;
                                      } else if (_model.selectedAnswer ==
                                          'R\$ 400') {
                                        return const Color(0x33D8F276);
                                      } else {
                                        return FlutterFlowTheme.of(context)
                                            .secondaryBackground;
                                      }
                                    }(),
                                    borderRadius: BorderRadius.circular(24.0),
                                    shape: BoxShape.rectangle,
                                    border: Border.all(
                                      color: () {
                                        if (_model.answerVerifiedIncorrectly! &&
                                            (_model.selectedAnswer ==
                                                'R\$ 400')) {
                                          return FlutterFlowTheme.of(context)
                                              .answerIncorrectBorder;
                                        } else if (_model.selectedAnswer ==
                                            'R\$ 400') {
                                          return const Color(0xFF10544F);
                                        } else {
                                          return const Color(0xFFB8C1C2);
                                        }
                                      }(),
                                      width: 2.0,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Container(
                                      child: Padding(
                                        padding: const EdgeInsets.all(16.0),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          mainAxisAlignment:
                                              (FFMainAxisAlignment.start)
                                                  .flutterValue,
                                          crossAxisAlignment:
                                              (FFCrossAxisAlignment.center)
                                                  .flutterValue,
                                          textBaseline: TextBaseline.alphabetic,
                                          children: [
                                            Container(
                                              width: 24.0,
                                              height: 24.0,
                                              decoration: BoxDecoration(
                                                color: () {
                                                  if (_model
                                                          .answerVerifiedIncorrectly! &&
                                                      (_model.selectedAnswer ==
                                                          'R\$ 400')) {
                                                    return FlutterFlowTheme.of(
                                                            context)
                                                        .answerIncorrectBorder;
                                                  } else if (_model
                                                          .selectedAnswer ==
                                                      'R\$ 400') {
                                                    return const Color(
                                                        0xFF10544F);
                                                  } else {
                                                    return Colors.transparent;
                                                  }
                                                }(),
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        9999.0),
                                                shape: BoxShape.rectangle,
                                                border: Border.all(
                                                  color: () {
                                                    if (_model
                                                            .answerVerifiedIncorrectly! &&
                                                        (_model.selectedAnswer ==
                                                            'R\$ 400')) {
                                                      return FlutterFlowTheme
                                                              .of(context)
                                                          .answerIncorrectBorder;
                                                    } else if (_model
                                                            .selectedAnswer ==
                                                        'R\$ 400') {
                                                      return const Color(
                                                          0xFF10544F);
                                                    } else {
                                                      return const Color(
                                                          0xFFB8C1C2);
                                                    }
                                                  }(),
                                                  width: 2.0,
                                                ),
                                              ),
                                              alignment:
                                                  const AlignmentDirectional(
                                                      0.0, 0.0),
                                              child: Stack(
                                                alignment:
                                                    const AlignmentDirectional(
                                                        0.0, 0.0),
                                                children: [
                                                  if (_model
                                                          .answerVerifiedIncorrectly! &&
                                                      (_model.selectedAnswer ==
                                                          'R\$ 400'))
                                                    Icon(
                                                      Icons.close_rounded,
                                                      color: FlutterFlowTheme
                                                              .of(context)
                                                          .answerIncorrectBorder,
                                                      size: 16.0,
                                                    ),
                                                ],
                                              ),
                                            ),
                                            Text(
                                              _textoOpcao('R\$ 400'),
                                              style: FlutterFlowTheme.of(
                                                      context)
                                                  .titleMedium
                                                  .override(
                                                    font:
                                                        GoogleFonts.interTight(
                                                      fontWeight:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .titleMedium
                                                              .fontWeight,
                                                      fontStyle:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .titleMedium
                                                              .fontStyle,
                                                    ),
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .primaryText,
                                                    letterSpacing: 0.0,
                                                    fontWeight:
                                                        FlutterFlowTheme.of(
                                                                context)
                                                            .titleMedium
                                                            .fontWeight,
                                                    fontStyle:
                                                        FlutterFlowTheme.of(
                                                                context)
                                                            .titleMedium
                                                            .fontStyle,
                                                    lineHeight: 1.4,
                                                  ),
                                            ),
                                          ].divide(const SizedBox(width: 16.0)),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ].divide(const SizedBox(height: 12.0)),
                          ),
                        ].divide(const SizedBox(height: 12.0)),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                      20.0, 12.0, 20.0, 12.0),
                  child: FFButtonWidget(
                    onPressed: () async {
                      if (_model.selectedAnswer == '') {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Selecione uma resposta antes de verificar.',
                              style: TextStyle(),
                            ),
                            duration: Duration(milliseconds: 4000),
                          ),
                        );
                      } else if (_model.selectedAnswer == _opcaoCorreta) {
                        _model.answerVerifiedCorrectly = true;
                        safeSetState(() {});
                        _model.answerVerifiedIncorrectly = false;
                        safeSetState(() {});
                        await _concluir();
                      } else {
                        _model.answerVerifiedCorrectly = false;
                        safeSetState(() {});
                        _model.answerVerifiedIncorrectly = true;
                        safeSetState(() {});
                      }
                    },
                    text: 'Verificar',
                    options: FFButtonOptions(
                      width: double.infinity,
                      height: 52.0,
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
