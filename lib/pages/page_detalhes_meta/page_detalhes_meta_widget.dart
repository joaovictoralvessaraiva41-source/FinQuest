import '/backend/api_requests/metas_api.dart';
import '/backend/api_requests/autenticacao_api.dart';
import '/components/history_item_widget.dart';
import '/components/savings_confirmation_dialog_widget.dart';
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/custom_functions.dart' as functions;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'page_detalhes_meta_model.dart';
export 'page_detalhes_meta_model.dart';

/// **1.
///
/// Screen Description:**
///
/// Create a mobile Savings Goal Details Page (`DetalhesMetaPage`) for
/// **FinQuest**, a gamified financial education application where users learn
/// about personal finance through interactive lessons, challenges, and
/// virtual savings goals.
///
/// This screen allows users to track the progress of a specific financial
/// goal created in the Virtual Piggy Bank feature.
///
/// Users should be able to view their savings target, see how much they have
/// already saved, check how much is still needed, and manually record new
/// savings contributions.
///
/// The page must also display a history of previous savings contributions and
/// a simple monthly savings plan.
///
/// FinQuest is an educational financial simulator, not a banking application.
/// All savings amounts are entered manually by the user, and no real money
/// transactions or bank account connections are involved.
///
/// The interface should feel motivating, intuitive, accessible, and focused
/// on helping users develop better financial planning habits.
///
/// **2. Visual Style:**
///
/// Use a clean, modern, minimalist, and friendly design, consistent with the
/// existing FinQuest HomePage, CofrinhoPage, CriarMetaPage, and PerfilPage.
///
/// Maintain the FinQuest visual identity:
///
/// - Off-white background (#FAFAF8).
/// - Dark teal (#10544F) as the primary color.
/// - Lime green (#D8F276) for progress indicators and positive highlights.
/// - Soft lavender (#DDD8F4) for financial information cards.
/// - Soft light green (#E4F2D7) for savings indicators.
/// - Dark text (#222827).
/// - Light gray borders (#E1E5E3).
/// - Rounded cards with subtle shadows.
/// - Minimalist financial icons.
/// - Modern typography similar to Inter.
/// - Compact spacing and clear visual hierarchy.
///
/// Use large, readable financial values, rounded progress bars, soft pastel
/// backgrounds, and friendly financial illustrations.
///
/// The screen should look like a modern gamified savings tracker rather than
/// a traditional banking application.
///
/// Avoid excessive decorations, complex charts, and unnecessary features.
///
/// **3. Essential UI Elements:**
///
/// **Top Navigation Header:**
///
/// Create a horizontal navigation header containing:
///
/// - Back arrow icon on the left.
/// - Centered title: "Detalhes da meta".
/// - Small edit icon on the right, prepared for future goal editing
/// functionality.
///
/// The back arrow should navigate to `CofrinhoPage` in a future
/// implementation.
///
/// **Goal Information Section:**
///
/// Create a compact rounded card containing:
///
/// - Circular soft lavender icon background with a smartphone icon.
/// - Large bold title: "Meu celular novo".
/// - Small subtitle: "Categoria: Tecnologia".
/// - Small rounded status badge: "Em andamento".
///
/// This card should clearly identify the selected financial goal.
///
/// **Main Savings Progress Card:**
///
/// Create a prominent rounded dark teal card containing:
///
/// - Small uppercase label: "PROGRESSO DA META".
/// - Large bold value: "R$ 300,00".
/// - Supporting text: "economizados de R$ 1.200,00".
/// - Horizontal lime-green progress bar filled to 25%.
/// - Progress label: "25% concluído".
///
/// Below the progress bar, create two small information areas arranged
/// horizontally:
///
/// - "Falta economizar" — "R$ 900,00".
/// - "Meta total" — "R$ 1.200,00".
///
/// Use white text, lime-green highlights, and rounded corners.
///
/// **Monthly Savings Planning Card:**
///
/// Below the main progress card, create a rounded light-lavender card
/// containing:
///
/// - Calendar or calculator icon.
/// - Small title: "Seu planejamento".
/// - Label: "Prazo definido".
/// - Value: "6 meses".
/// - Label: "Economia mensal planejada".
/// - Value: "R$ 200,00".
///
/// Include a short supporting message:
///
/// "Continue guardando para alcançar seu objetivo!"
///
/// This card should represent the user's original savings plan.
///
/// **Add Savings Section:**
///
/// Create a clearly visible section titled:
///
/// "Adicionar economia"
///
/// Include a rounded white input card containing:
///
/// - Label: "Quanto você economizou?"
/// - Currency input field with placeholder: "R$ 0,00".
/// - Coin or wallet icon.
/// - Brazilian Real currency formatting.
///
/// Below the input field, create a wide dark teal button with:
///
/// - Plus icon.
/// - White bold text: "Adicionar ao cofrinho".
///
/// This button should be prepared to manually record a new savings
/// contribution.
///
/// When implemented, the contribution should update the saved amount,
/// remaining amount, progress percentage, and savings history.
///
/// Do not implement actual database or backend logic at this stage.
///
/// **Savings History Section:**
///
/// Add a section heading:
///
/// "Histórico de economias"
///
/// Below it, display three compact horizontal transaction-style cards
/// representing manually recorded savings contributions.
///
/// **History Item 1:**
/// - Circular light-green coin icon.
/// - Title: "Valor adicionado".
/// - Subtitle: "Hoje".
/// - Right-aligned value: "+ R$ 50,00".
///
/// **History Item 2:**
/// - Circular light-lavender coin icon.
/// - Title: "Valor adicionado".
/// - Subtitle: "Ontem".
/// - Right-aligned value: "+ R$ 100,00".
///
/// **History Item 3:**
/// - Circular light-green coin icon.
/// - Title: "Valor adicionado".
/// - Subtitle: "Anteriormente".
/// - Right-aligned value: "+ R$ 150,00".
///
/// Use thin separators, comfortable spacing, and dark teal amounts.
///
/// These represent manually entered savings records, not real bank
/// transactions.
///
/// **Motivational Tip Card:**
///
/// At the bottom of the content, create a compact rounded light-green card
/// containing:
///
/// - Lightbulb or sparkles icon.
/// - Title: "Dica FinQuest".
/// - Supporting text: "Cada valor guardado te deixa mais perto de realizar
/// seu sonho!"
///
/// **Additional Requirements:**
///
/// - Keep all visible UI text in Brazilian Portuguese.
/// - Create the screen as a full Page named `DetalhesMetaPage`, not a
/// reusable Component.
/// - Use native, editable FlutterFlow widgets.
/// - Use only one page-level Scaffold to avoid nested Scaffold errors.
/// - Use SafeArea for proper display on iOS and Android.
/// - Make the layout responsive for different smartphone sizes.
/// - Keep the main content vertically scrollable.
/// - Do not include the main bottom navigation bar on this page.
/// - Use placeholder values for goal name, target amount, saved amount,
/// monthly savings plan, progress percentage, and history.
/// - Prepare the page to receive dynamic information about the selected
/// savings goal.
/// - Prepare the savings input for future validation.
/// - Accept only positive savings amounts when validation is implemented.
/// - Prepare the Add Savings button for future database integration.
/// - Use Brazilian currency formatting (R$) with decimal commas.
/// - Prepare the progress bar for future dynamic calculations.
/// - Do not implement backend logic yet.
/// - Do not connect to bank accounts or process real money transactions.
/// - Avoid adding unrelated sections, banking features, or complex financial
/// charts.
/// - Prioritize visual consistency with the existing FinQuest design system.
///
/// **Expected Result:**
///
/// A polished, modern, and intuitive savings goal details screen that allows
/// users to visualize their financial goal, monitor savings progress, review
/// their monthly plan, manually add savings contributions, and view their
/// savings history.
///
/// The design should feel educational, motivating, friendly, and visually
/// consistent with the rest of the FinQuest application.
class PageDetalhesMetaWidget extends StatefulWidget {
  const PageDetalhesMetaWidget({
    super.key,
    String? metaId,
  }) : metaId = metaId ?? '';

  final String metaId;

  static String routeName = 'PageDetalhesMeta';
  static String routePath = '/pageDetalhesMeta';

  @override
  State<PageDetalhesMetaWidget> createState() => _PageDetalhesMetaWidgetState();
}

class _PageDetalhesMetaWidgetState extends State<PageDetalhesMetaWidget> {
  late PageDetalhesMetaModel _model;

  MetaRecebida? _meta;
  String? _erro;
  bool _registrando = false;
  String _valorRegistrado = '';
  int _carregamento = 0;

  void _avisar(Object erro) {
    final mensagem = erro is FalhaMetas
        ? erro.mensagem
        : erro is FalhaAutenticacao
            ? erro.mensagem
            : 'Não foi possível carregar a meta.';
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensagem)));
  }

  Future<void> _carregar() async {
    final versao = ++_carregamento;
    try {
      final id = int.tryParse(widget.metaId);
      if (id == null || id <= 0) {
        throw const FalhaMetas('Selecione uma meta válida.');
      }
      final meta = await MetasApi().detalhar(id);
      if (!mounted || versao != _carregamento) return;
      setState(() {
        _meta = meta;
        _erro = null;
      });
    } catch (erro) {
      if (!mounted || versao != _carregamento) return;
      setState(() {
        _meta = null;
        _erro = 'Meta indisponível';
      });
      _avisar(erro);
    }
  }

  Future<bool> _economizar() async {
    if (_registrando || _meta == null) return false;
    _registrando = true;
    final versao = _carregamento;
    try {
      final valor = _model.savingsAmountInputTextController!.text;
      final meta = await MetasApi().economizar(_meta!.id, valor);
      if (!mounted || versao != _carregamento) return false;
      setState(() {
        _meta = meta;
        _valorRegistrado = valor;
      });
      return true;
    } catch (erro) {
      if (mounted) _avisar(erro);
      // Não repetir automaticamente: a gravação pode ter ocorrido antes de uma falha de rede.
      await _carregar();
      return false;
    } finally {
      _registrando = false;
    }
  }

  @override
  void didUpdateWidget(covariant PageDetalhesMetaWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.metaId != widget.metaId) {
      _meta = null;
      _erro = null;
      _carregar();
    }
  }

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => PageDetalhesMetaModel());

    _model.savingsAmountInputTextController ??= TextEditingController();
    _model.savingsAmountInputFocusNode ??= FocusNode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _carregar();
    });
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
        backgroundColor: const Color(0xFFFAFAF8),
        body: SafeArea(
          top: true,
          child: Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: FlutterFlowTheme.of(context).secondaryBackground,
                  shape: BoxShape.rectangle,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                          24.0, 16.0, 24.0, 16.0),
                      child: Container(
                        child: Row(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            FlutterFlowIconButton(
                              borderRadius: 8.0,
                              buttonSize: 40.0,
                              fillColor: Colors.transparent,
                              icon: const Icon(
                                Icons.arrow_back_ios_new_rounded,
                                color: Color(0xFF10544F),
                                size: 20.0,
                              ),
                              onPressed: () async {
                                context.safePop();
                              },
                            ),
                            Expanded(
                              flex: 1,
                              child: Text(
                                'Detalhes da meta',
                                textAlign: TextAlign.center,
                                style: FlutterFlowTheme.of(context)
                                    .titleMedium
                                    .override(
                                      font: GoogleFonts.interTight(
                                        fontWeight: FontWeight.bold,
                                        fontStyle: FlutterFlowTheme.of(context)
                                            .titleMedium
                                            .fontStyle,
                                      ),
                                      color: const Color(0xFF222827),
                                      letterSpacing: 0.0,
                                      fontWeight: FontWeight.bold,
                                      fontStyle: FlutterFlowTheme.of(context)
                                          .titleMedium
                                          .fontStyle,
                                      lineHeight: 1.4,
                                    ),
                              ),
                            ),
                            SizedBox(
                              width: 48.0,
                              height: 48.0,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      height: 1.0,
                      decoration: BoxDecoration(
                        color: FlutterFlowTheme.of(context).alternate,
                        shape: BoxShape.rectangle,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 1,
                child: SingleChildScrollView(
                  primary: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Container(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  color: FlutterFlowTheme.of(context)
                                      .secondaryBackground,
                                  borderRadius: BorderRadius.circular(24.0),
                                  shape: BoxShape.rectangle,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Container(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          (FFMainAxisAlignment.start)
                                              .flutterValue,
                                      crossAxisAlignment:
                                          (FFCrossAxisAlignment.stretch)
                                              .flutterValue,
                                      textBaseline: TextBaseline.alphabetic,
                                      children: [
                                        Row(
                                          mainAxisSize: MainAxisSize.max,
                                          mainAxisAlignment:
                                              (FFMainAxisAlignment.start)
                                                  .flutterValue,
                                          crossAxisAlignment:
                                              (FFCrossAxisAlignment.center)
                                                  .flutterValue,
                                          textBaseline: TextBaseline.alphabetic,
                                          children: [
                                            Container(
                                              width: 56.0,
                                              height: 56.0,
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFDDD8F4),
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        9999.0),
                                                shape: BoxShape.rectangle,
                                              ),
                                              alignment:
                                                  const AlignmentDirectional(
                                                      0.0, 0.0),
                                              child: const Icon(
                                                Icons.smartphone_rounded,
                                                color: Color(0xFF10544F),
                                                size: 28.0,
                                              ),
                                            ),
                                            Expanded(
                                              flex: 1,
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    _meta?.titulo ??
                                                        _erro ??
                                                        'Carregando meta…',
                                                    style: FlutterFlowTheme.of(
                                                            context)
                                                        .titleLarge
                                                        .override(
                                                          font: GoogleFonts
                                                              .interTight(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontStyle:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .titleLarge
                                                                    .fontStyle,
                                                          ),
                                                          color: const Color(
                                                              0xFF222827),
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontStyle:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .titleLarge
                                                                  .fontStyle,
                                                          lineHeight: 1.4,
                                                        ),
                                                  ),
                                                  Text(
                                                    _meta == null
                                                        ? '—'
                                                        : 'Categoria: ${_meta!.categoria}',
                                                    style: FlutterFlowTheme.of(
                                                            context)
                                                        .bodySmall
                                                        .override(
                                                          font:
                                                              GoogleFonts.inter(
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
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .secondaryText,
                                                          letterSpacing: 0.0,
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
                                                          lineHeight: 1.4,
                                                        ),
                                                  ),
                                                ].divide(const SizedBox(
                                                    height: 4.0)),
                                              ),
                                            ),
                                          ].divide(const SizedBox(width: 12.0)),
                                        ),
                                        Align(
                                          alignment: const AlignmentDirectional(
                                              -1.0, 0.0),
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFE4F2D7),
                                              borderRadius:
                                                  BorderRadius.circular(9999.0),
                                            ),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsetsDirectional
                                                      .fromSTEB(
                                                      12.0, 4.0, 12.0, 4.0),
                                              child: Text(
                                                _meta == null
                                                    ? '—'
                                                    : (_meta!.concluida
                                                        ? 'Concluída'
                                                        : 'Em andamento'),
                                                style:
                                                    FlutterFlowTheme.of(context)
                                                        .labelSmall
                                                        .override(
                                                          font:
                                                              GoogleFonts.inter(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontStyle:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .labelSmall
                                                                    .fontStyle,
                                                          ),
                                                          color: const Color(
                                                              0xFF10544F),
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontStyle:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .labelSmall
                                                                  .fontStyle,
                                                        ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ].divide(const SizedBox(height: 10.0)),
                                    ),
                                  ),
                                ),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFF10544F),
                                  borderRadius: BorderRadius.circular(24.0),
                                  shape: BoxShape.rectangle,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(24.0),
                                  child: Container(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Text(
                                          'PROGRESSO DA META',
                                          style: FlutterFlowTheme.of(context)
                                              .labelSmall
                                              .override(
                                                font: GoogleFonts.inter(
                                                  fontWeight: FontWeight.bold,
                                                  fontStyle:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .labelSmall
                                                          .fontStyle,
                                                ),
                                                color: const Color(0xFFD8F276),
                                                letterSpacing: 0.0,
                                                fontWeight: FontWeight.bold,
                                                fontStyle:
                                                    FlutterFlowTheme.of(context)
                                                        .labelSmall
                                                        .fontStyle,
                                                lineHeight: 1.4,
                                              ),
                                        ),
                                        Column(
                                          mainAxisSize: MainAxisSize.min,
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Text(
                                              _meta?.dinheiro('saved_amount') ??
                                                  '—',
                                              style: FlutterFlowTheme.of(
                                                      context)
                                                  .headlineLarge
                                                  .override(
                                                    font:
                                                        GoogleFonts.interTight(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontStyle:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .headlineLarge
                                                              .fontStyle,
                                                    ),
                                                    color: Colors.white,
                                                    letterSpacing: 0.0,
                                                    fontWeight: FontWeight.bold,
                                                    fontStyle:
                                                        FlutterFlowTheme.of(
                                                                context)
                                                            .headlineLarge
                                                            .fontStyle,
                                                    lineHeight: 1.4,
                                                  ),
                                            ),
                                            Text(
                                              _meta == null
                                                  ? '—'
                                                  : 'economizados de ${_meta!.dinheiro('target_amount')}',
                                              style: FlutterFlowTheme.of(
                                                      context)
                                                  .bodyMedium
                                                  .override(
                                                    font: GoogleFonts.inter(
                                                      fontWeight:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .bodyMedium
                                                              .fontWeight,
                                                      fontStyle:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .bodyMedium
                                                              .fontStyle,
                                                    ),
                                                    color:
                                                        const Color(0xCCFFFFFF),
                                                    letterSpacing: 0.0,
                                                    fontWeight:
                                                        FlutterFlowTheme.of(
                                                                context)
                                                            .bodyMedium
                                                            .fontWeight,
                                                    fontStyle:
                                                        FlutterFlowTheme.of(
                                                                context)
                                                            .bodyMedium
                                                            .fontStyle,
                                                    lineHeight: 1.4,
                                                  ),
                                            ),
                                          ].divide(const SizedBox(height: 4.0)),
                                        ),
                                        Column(
                                          mainAxisSize: MainAxisSize.min,
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            LinearPercentIndicator(
                                              percent:
                                                  (_meta?.progresso ?? 0) / 100,
                                              lineHeight: 12.0,
                                              animation: true,
                                              animateFromLastPercent: true,
                                              progressColor:
                                                  const Color(0xFFD8F276),
                                              backgroundColor:
                                                  const Color(0x33FFFFFF),
                                              barRadius:
                                                  const Radius.circular(6.0),
                                              padding: EdgeInsets.zero,
                                            ),
                                            Text(
                                              _meta == null
                                                  ? '—'
                                                  : '${_meta!.progresso.toStringAsFixed(2).replaceAll('.', ',')}% concluído',
                                              style: FlutterFlowTheme.of(
                                                      context)
                                                  .labelMedium
                                                  .override(
                                                    font: GoogleFonts.inter(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      fontStyle:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .labelMedium
                                                              .fontStyle,
                                                    ),
                                                    color:
                                                        const Color(0xFFD8F276),
                                                    letterSpacing: 0.0,
                                                    fontWeight: FontWeight.w600,
                                                    fontStyle:
                                                        FlutterFlowTheme.of(
                                                                context)
                                                            .labelMedium
                                                            .fontStyle,
                                                    lineHeight: 1.4,
                                                  ),
                                            ),
                                          ].divide(const SizedBox(height: 8.0)),
                                        ),
                                        const Divider(
                                          height: 16.0,
                                          thickness: 1.0,
                                          indent: 0.0,
                                          endIndent: 0.0,
                                          color: Color(0x1AFFFFFF),
                                        ),
                                        Row(
                                          mainAxisSize: MainAxisSize.max,
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Column(
                                              mainAxisSize: MainAxisSize.min,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                Text(
                                                  'Falta economizar',
                                                  style: FlutterFlowTheme.of(
                                                          context)
                                                      .labelSmall
                                                      .override(
                                                        font: GoogleFonts.inter(
                                                          fontWeight:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .labelSmall
                                                                  .fontWeight,
                                                          fontStyle:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .labelSmall
                                                                  .fontStyle,
                                                        ),
                                                        color: const Color(
                                                            0x99FFFFFF),
                                                        letterSpacing: 0.0,
                                                        fontWeight:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .labelSmall
                                                                .fontWeight,
                                                        fontStyle:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .labelSmall
                                                                .fontStyle,
                                                        lineHeight: 1.4,
                                                      ),
                                                ),
                                                Text(
                                                  _meta?.dinheiro(
                                                          'remaining_amount') ??
                                                      '—',
                                                  style: FlutterFlowTheme.of(
                                                          context)
                                                      .titleMedium
                                                      .override(
                                                        font: GoogleFonts
                                                            .interTight(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontStyle:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .titleMedium
                                                                  .fontStyle,
                                                        ),
                                                        color: Colors.white,
                                                        letterSpacing: 0.0,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontStyle:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .titleMedium
                                                                .fontStyle,
                                                        lineHeight: 1.4,
                                                      ),
                                                ),
                                              ].divide(
                                                  const SizedBox(height: 4.0)),
                                            ),
                                            Column(
                                              mainAxisSize: MainAxisSize.min,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                              children: [
                                                Text(
                                                  'Meta total',
                                                  style: FlutterFlowTheme.of(
                                                          context)
                                                      .labelSmall
                                                      .override(
                                                        font: GoogleFonts.inter(
                                                          fontWeight:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .labelSmall
                                                                  .fontWeight,
                                                          fontStyle:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .labelSmall
                                                                  .fontStyle,
                                                        ),
                                                        color: const Color(
                                                            0x99FFFFFF),
                                                        letterSpacing: 0.0,
                                                        fontWeight:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .labelSmall
                                                                .fontWeight,
                                                        fontStyle:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .labelSmall
                                                                .fontStyle,
                                                        lineHeight: 1.4,
                                                      ),
                                                ),
                                                Text(
                                                  _meta?.dinheiro(
                                                          'target_amount') ??
                                                      '—',
                                                  style: FlutterFlowTheme.of(
                                                          context)
                                                      .titleMedium
                                                      .override(
                                                        font: GoogleFonts
                                                            .interTight(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontStyle:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .titleMedium
                                                                  .fontStyle,
                                                        ),
                                                        color: Colors.white,
                                                        letterSpacing: 0.0,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontStyle:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .titleMedium
                                                                .fontStyle,
                                                        lineHeight: 1.4,
                                                      ),
                                                ),
                                              ].divide(
                                                  const SizedBox(height: 4.0)),
                                            ),
                                          ],
                                        ),
                                      ].divide(const SizedBox(height: 16.0)),
                                    ),
                                  ),
                                ),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDDD8F4),
                                  borderRadius: BorderRadius.circular(24.0),
                                  shape: BoxShape.rectangle,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(24.0),
                                  child: Container(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisSize: MainAxisSize.max,
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            const Icon(
                                              Icons.event_note_rounded,
                                              color: Color(0xFF10544F),
                                              size: 20.0,
                                            ),
                                            Text(
                                              'Seu planejamento',
                                              style: FlutterFlowTheme.of(
                                                      context)
                                                  .titleSmall
                                                  .override(
                                                    font:
                                                        GoogleFonts.interTight(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontStyle:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .titleSmall
                                                              .fontStyle,
                                                    ),
                                                    color:
                                                        const Color(0xFF10544F),
                                                    letterSpacing: 0.0,
                                                    fontWeight: FontWeight.bold,
                                                    fontStyle:
                                                        FlutterFlowTheme.of(
                                                                context)
                                                            .titleSmall
                                                            .fontStyle,
                                                  ),
                                            ),
                                          ].divide(const SizedBox(width: 8.0)),
                                        ),
                                        Row(
                                          mainAxisSize: MainAxisSize.max,
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Expanded(
                                              flex: 1,
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    'Prazo definido',
                                                    style: FlutterFlowTheme.of(
                                                            context)
                                                        .labelSmall
                                                        .override(
                                                          font:
                                                              GoogleFonts.inter(
                                                            fontWeight:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .labelSmall
                                                                    .fontWeight,
                                                            fontStyle:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .labelSmall
                                                                    .fontStyle,
                                                          ),
                                                          color: const Color(
                                                              0xB310544F),
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .labelSmall
                                                                  .fontWeight,
                                                          fontStyle:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .labelSmall
                                                                  .fontStyle,
                                                          lineHeight: 1.4,
                                                        ),
                                                  ),
                                                  Text(
                                                    _meta?.prazo ?? '—',
                                                    style: FlutterFlowTheme.of(
                                                            context)
                                                        .bodyLarge
                                                        .override(
                                                          font:
                                                              GoogleFonts.inter(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontStyle:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .bodyLarge
                                                                    .fontStyle,
                                                          ),
                                                          color: const Color(
                                                              0xFF10544F),
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontStyle:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .bodyLarge
                                                                  .fontStyle,
                                                          lineHeight: 1.4,
                                                        ),
                                                  ),
                                                ].divide(const SizedBox(
                                                    height: 4.0)),
                                              ),
                                            ),
                                            Expanded(
                                              flex: 1,
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    'Economia mensal',
                                                    style: FlutterFlowTheme.of(
                                                            context)
                                                        .labelSmall
                                                        .override(
                                                          font:
                                                              GoogleFonts.inter(
                                                            fontWeight:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .labelSmall
                                                                    .fontWeight,
                                                            fontStyle:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .labelSmall
                                                                    .fontStyle,
                                                          ),
                                                          color: const Color(
                                                              0xB310544F),
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .labelSmall
                                                                  .fontWeight,
                                                          fontStyle:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .labelSmall
                                                                  .fontStyle,
                                                          lineHeight: 1.4,
                                                        ),
                                                  ),
                                                  Text(
                                                    _meta?.mensal ?? '—',
                                                    style: FlutterFlowTheme.of(
                                                            context)
                                                        .bodyLarge
                                                        .override(
                                                          font:
                                                              GoogleFonts.inter(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontStyle:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .bodyLarge
                                                                    .fontStyle,
                                                          ),
                                                          color: const Color(
                                                              0xFF10544F),
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontStyle:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .bodyLarge
                                                                  .fontStyle,
                                                          lineHeight: 1.4,
                                                        ),
                                                  ),
                                                ].divide(const SizedBox(
                                                    height: 4.0)),
                                              ),
                                            ),
                                          ].divide(const SizedBox(width: 24.0)),
                                        ),
                                        Text(
                                          'Continue guardando para alcançar seu objetivo!',
                                          style: FlutterFlowTheme.of(context)
                                              .bodySmall
                                              .override(
                                                font: GoogleFonts.inter(
                                                  fontWeight:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .bodySmall
                                                          .fontWeight,
                                                  fontStyle: FontStyle.italic,
                                                ),
                                                color: const Color(0xFF10544F),
                                                letterSpacing: 0.0,
                                                fontWeight:
                                                    FlutterFlowTheme.of(context)
                                                        .bodySmall
                                                        .fontWeight,
                                                fontStyle: FontStyle.italic,
                                                lineHeight: 1.4,
                                              ),
                                        ),
                                      ].divide(const SizedBox(height: 16.0)),
                                    ),
                                  ),
                                ),
                              ),
                              Form(
                                key: _model.formKey,
                                autovalidateMode: AutovalidateMode.disabled,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      'Adicionar economia',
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
                                            color: const Color(0xFF222827),
                                            letterSpacing: 0.0,
                                            fontWeight: FontWeight.bold,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .titleMedium
                                                    .fontStyle,
                                            lineHeight: 1.4,
                                          ),
                                    ),
                                    Text(
                                      'Quanto você economizou?',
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
                                            fontWeight:
                                                FlutterFlowTheme.of(context)
                                                    .labelMedium
                                                    .fontWeight,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .labelMedium
                                                    .fontStyle,
                                          ),
                                    ),
                                    Container(
                                      decoration: const BoxDecoration(),
                                      child: TextFormField(
                                        controller: _model
                                            .savingsAmountInputTextController,
                                        focusNode:
                                            _model.savingsAmountInputFocusNode,
                                        obscureText: false,
                                        decoration: InputDecoration(
                                          hintText: 'R\$ 0,00',
                                          hintStyle: TextStyle(
                                            color: FlutterFlowTheme.of(context)
                                                .secondaryText,
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color:
                                                  FlutterFlowTheme.of(context)
                                                      .alternate,
                                              width: 1.0,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(14.0),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderSide: const BorderSide(
                                              color: Color(0x00000000),
                                              width: 1.0,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(14.0),
                                          ),
                                          errorBorder: OutlineInputBorder(
                                            borderSide: const BorderSide(
                                              color: Color(0x00000000),
                                              width: 1.0,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(14.0),
                                          ),
                                          focusedErrorBorder:
                                              OutlineInputBorder(
                                            borderSide: const BorderSide(
                                              color: Color(0x00000000),
                                              width: 1.0,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(14.0),
                                          ),
                                          filled: true,
                                          fillColor:
                                              FlutterFlowTheme.of(context)
                                                  .secondaryBackground,
                                          contentPadding:
                                              const EdgeInsetsDirectional
                                                  .fromSTEB(
                                                  14.0, 12.0, 14.0, 12.0),
                                          prefixIcon: Icon(
                                            Icons
                                                .account_balance_wallet_rounded,
                                            color: FlutterFlowTheme.of(context)
                                                .secondaryText,
                                            size: 20.0,
                                          ),
                                        ),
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
                                              letterSpacing: 0.0,
                                              fontWeight:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontWeight,
                                              fontStyle:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontStyle,
                                            ),
                                        maxLines: null,
                                        keyboardType: (FFKeyboardType.decimal)
                                            .flutterValue,
                                        validator: _model
                                            .savingsAmountInputTextControllerValidator
                                            .asValidator(context),
                                      ),
                                    ),
                                    Builder(
                                      builder: (context) => FFButtonWidget(
                                        onPressed: () async {
                                          if (_model.formKey.currentState ==
                                                  null ||
                                              !_model.formKey.currentState!
                                                  .validate()) {
                                            return;
                                          }
                                          if (!await _economizar() ||
                                              !context.mounted) {
                                            return;
                                          }
                                          final confirmado = await showDialog<bool>(
                                            barrierColor:
                                                const Color(0x99000000),
                                            context: context,
                                            builder: (dialogContext) {
                                              return Dialog(
                                                elevation: 0,
                                                insetPadding: EdgeInsets.zero,
                                                backgroundColor:
                                                    Colors.transparent,
                                                alignment:
                                                    const AlignmentDirectional(
                                                            0.0, 0.0)
                                                        .resolve(
                                                            Directionality.of(
                                                                context)),
                                                child: GestureDetector(
                                                  onTap: () {
                                                    FocusScope.of(dialogContext)
                                                        .unfocus();
                                                    FocusManager
                                                        .instance.primaryFocus
                                                        ?.unfocus();
                                                  },
                                                  child: SizedBox(
                                                    width: 340.0,
                                                    child:
                                                        SavingsConfirmationDialogWidget(
                                                      amount: functions
                                                          .formatBrazilianCurrency(
                                                              _valorRegistrado),
                                                    ),
                                                  ),
                                                ),
                                              );
                                            },
                                          );
                                          if (!context.mounted || confirmado != true) {
                                            return;
                                          }
                                          _model.savingsAmountInputTextController!
                                              .value = const TextEditingValue();
                                        },
                                        text: 'Adicionar ao cofrinho',
                                        options: FFButtonOptions(
                                          width: double.infinity,
                                          height: 50.0,
                                          padding: const EdgeInsetsDirectional
                                              .fromSTEB(0.0, 0.0, 0.0, 0.0),
                                          iconPadding:
                                              const EdgeInsetsDirectional
                                                  .fromSTEB(0.0, 0.0, 0.0, 0.0),
                                          color: FlutterFlowTheme.of(context)
                                              .primary,
                                          textStyle: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 16.0,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(12.0),
                                        ),
                                      ),
                                    ),
                                  ].divide(const SizedBox(height: 12.0)),
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'Histórico de economias',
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
                                          color: const Color(0xFF222827),
                                          letterSpacing: 0.0,
                                          fontWeight: FontWeight.bold,
                                          fontStyle:
                                              FlutterFlowTheme.of(context)
                                                  .titleMedium
                                                  .fontStyle,
                                          lineHeight: 1.4,
                                        ),
                                  ),
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      if (_meta != null &&
                                          _meta!.historico.isEmpty)
                                        const Text(
                                            'Nenhuma economia registrada.'),
                                      for (final entrada in _meta?.historico ??
                                          <Map<String, dynamic>>[])
                                        HistoryItemWidget(
                                          key: ValueKey(entrada['id']),
                                          iconBg: _meta!.historico
                                                  .indexOf(entrada)
                                                  .isOdd
                                              ? const Color(0xFFDDD8F4)
                                              : const Color(0xFFE4F2D7),
                                          icon: const Icon(
                                              Icons.savings_rounded,
                                              color: Color(0xFF10544F),
                                              size: 20.0),
                                          title: 'Valor adicionado',
                                          date: dateTimeFormat(
                                              'dd/MM/yyyy HH:mm',
                                              DateTime.parse(
                                                  entrada['created_at']
                                                      as String)),
                                          amount:
                                              '+ ${formatarDinheiro(entrada['amount'] as String)}',
                                        ),
                                    ].divide(const SizedBox(height: 8.0)),
                                  ),
                                ].divide(const SizedBox(height: 16.0)),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE4F2D7),
                                  borderRadius: BorderRadius.circular(24.0),
                                  shape: BoxShape.rectangle,
                                  border: Border.all(
                                    color: const Color(0x1A10544F),
                                    width: 1.0,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsetsDirectional.fromSTEB(
                                      24.0, 16.0, 24.0, 16.0),
                                  child: Container(
                                    child: Row(
                                      mainAxisSize: MainAxisSize.max,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          Icons.auto_awesome_rounded,
                                          color: Color(0xFF10544F),
                                          size: 24.0,
                                        ),
                                        Expanded(
                                          flex: 1,
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Text(
                                                'Dica FinQuest',
                                                style:
                                                    FlutterFlowTheme.of(context)
                                                        .labelLarge
                                                        .override(
                                                          font:
                                                              GoogleFonts.inter(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontStyle:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .labelLarge
                                                                    .fontStyle,
                                                          ),
                                                          color: const Color(
                                                              0xFF10544F),
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontStyle:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .labelLarge
                                                                  .fontStyle,
                                                          lineHeight: 1.4,
                                                        ),
                                              ),
                                              Text(
                                                'Cada valor guardado te deixa mais perto de realizar seu sonho!',
                                                style:
                                                    FlutterFlowTheme.of(context)
                                                        .bodySmall
                                                        .override(
                                                          font:
                                                              GoogleFonts.inter(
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
                                                          color: const Color(
                                                              0xFF10544F),
                                                          letterSpacing: 0.0,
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
                                                          lineHeight: 1.4,
                                                        ),
                                              ),
                                            ].divide(
                                                const SizedBox(height: 4.0)),
                                          ),
                                        ),
                                      ].divide(const SizedBox(width: 16.0)),
                                    ),
                                  ),
                                ),
                              ),
                            ].divide(const SizedBox(height: 24.0)),
                          ),
                        ),
                      ),
                    ],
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
