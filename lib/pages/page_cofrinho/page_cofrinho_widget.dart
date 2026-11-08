import '/backend/api_requests/metas_api.dart';
import '/backend/api_requests/autenticacao_api.dart';
import '/components/activity_item_widget.dart';
import '/components/confirmar_exclusao_meta_dialog.dart';
import '/backend/sessao_autenticacao.dart';
import '/components/goal_card_widget.dart';
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'page_cofrinho_model.dart';
export 'page_cofrinho_model.dart';

/// **1.
///
/// Screen Description:**
///
/// Create a mobile Virtual Savings Piggy Bank Page (`CofrinhoPage`) for
/// **FinQuest**, a gamified financial education application where users learn
/// about personal finance through interactive lessons, financial challenges,
/// savings goals, and XP rewards.
///
/// This screen serves as the user's personal virtual savings dashboard,
/// allowing them to create savings goals, track saved amounts, monitor
/// progress, and develop healthy financial habits.
///
/// The Virtual Piggy Bank is an educational savings simulator, not a real
/// banking application. All financial values are entered manually by the
/// user, without connecting to bank accounts or handling real money.
///
/// The screen should feel motivating, friendly, intuitive, and easy to use,
/// helping users visualize how small savings contribute to larger financial
/// goals.
///
/// **2. Visual Style:**
///
/// Use a clean, modern, minimalist, and friendly design consistent with the
/// existing FinQuest HomePage, MissoesPage, ConquistasPage, and PerfilPage.
///
/// Maintain the FinQuest visual identity:
///
/// - Off-white background (#FAFAF8).
/// - Dark teal (#10544F) as the primary color.
/// - Lime green (#D8F276) for savings progress and positive highlights.
/// - Soft lavender (#DDD8F4) for secondary information cards.
/// - Soft light green (#E4F2D7) for financial progress indicators.
/// - Dark text (#222827).
/// - Light gray borders (#E1E5E3).
/// - Rounded cards with subtle shadows.
/// - Minimalist financial icons and friendly illustrations.
/// - Modern typography similar to Inter.
/// - Compact spacing and clear visual hierarchy.
///
/// The interface should resemble a modern financial education application,
/// combining the simplicity of a savings tracker with the friendly appearance
/// of a gamified learning platform.
///
/// Use soft pastel cards, large readable financial values, progress bars, and
/// rounded buttons.
///
/// Avoid complex financial charts, excessive decorations, and traditional
/// banking interface elements.
///
/// **3. Essential UI Elements:**
///
/// **Page Header:**
///
/// At the top of the screen, display:
///
/// - Large bold title: "Meu cofrinho".
/// - Subtitle: "Cada economia te aproxima dos seus sonhos."
/// - Small piggy bank icon on the upper-right side.
///
/// **Total Savings Summary Card:**
///
/// Create a prominent rounded dark teal card displaying the user's total
/// simulated savings.
///
/// Include:
///
/// - Small uppercase label: "TOTAL ECONOMIZADO".
/// - Large bold value: "R$ 450,00".
/// - Supporting text: "Seu dinheiro está crescendo!"
/// - A decorative piggy bank or coin illustration on the right side.
/// - Small lime-green decorative elements.
///
/// Use white typography and a dark teal background.
///
/// This card should visually stand out as the main dashboard summary.
///
/// **Savings Goals Section:**
///
/// Below the total savings card, display a section heading:
///
/// "Minhas metas"
///
/// Add a small text indicator on the right:
///
/// "2 metas"
///
/// Create two rounded goal cards, vertically stacked, displaying financial
/// goals and progress.
///
/// **Goal Card 1 — New Smartphone:**
///
/// Use a white or very light green card with rounded corners.
///
/// Include:
///
/// - Circular light-lavender icon background.
/// - Smartphone icon.
/// - Goal title: "Meu celular novo".
/// - Small subtitle: "Meta de economia".
/// - Saved amount: "R$ 300".
/// - Target amount: "de R$ 1.200".
/// - Horizontal dark teal progress bar filled to 25%.
/// - Small progress label: "25% concluído".
/// - Right-arrow icon indicating that the card can open the goal details
/// page.
///
/// **Goal Card 2 — Emergency Fund:**
///
/// Use a white or very light lavender card.
///
/// Include:
///
/// - Circular light-green icon background.
/// - Shield or wallet icon.
/// - Goal title: "Reserva de emergência".
/// - Small subtitle: "Meta de economia".
/// - Saved amount: "R$ 150".
/// - Target amount: "de R$ 500".
/// - Horizontal dark teal progress bar filled to 30%.
/// - Small progress label: "30% concluído".
/// - Right-arrow icon.
///
/// Maintain consistent alignment, spacing, and card proportions.
///
/// **Create New Goal Button:**
///
/// Below the savings goals, add a wide rounded button with a lime-green
/// background.
///
/// Include:
///
/// - Plus icon.
/// - Bold dark teal text: "Criar nova meta".
///
/// This button should be prepared for navigation to `CriarMetaPage`.
///
/// **Savings Motivation Card:**
///
/// Create a compact rounded light-lavender card containing:
///
/// - Lightbulb or sparkles icon.
/// - Small title: "Dica FinQuest".
/// - Supporting text: "Guardar um pouquinho de cada vez também é uma grande
/// conquista!"
///
/// The card should encourage users to develop consistent savings habits.
///
/// **Recent Savings Activity Section:**
///
/// Add a section heading:
///
/// "Últimas economias"
///
/// Below it, create two compact horizontal activity items.
///
/// **Activity 1:**
/// - Circular coin icon on a light-green background.
/// - Title: "Meu celular novo".
/// - Subtitle: "Valor adicionado".
/// - Right-aligned value: "+ R$ 50,00".
///
/// **Activity 2:**
/// - Circular coin icon on a light-lavender background.
/// - Title: "Reserva de emergência".
/// - Subtitle: "Valor adicionado".
/// - Right-aligned value: "+ R$ 30,00".
///
/// Use subtle separators, compact spacing, and dark teal values.
///
/// These entries represent manually recorded savings, not bank transactions.
///
/// **Bottom Navigation Bar:**
///
/// Create a fixed white bottom navigation bar containing five equally spaced
/// items:
///
/// - "Início" — home icon.
/// - "Missões" — flag icon.
/// - "Cofrinho" — piggy bank icon.
/// - "Conquistas" — trophy icon.
/// - "Perfil" — user icon.
///
/// Highlight the active "Cofrinho" tab with a rounded lime-green background
/// and dark teal icon.
///
/// Other navigation items should use dark minimalist icons without
/// highlighted backgrounds.
///
/// **Additional Requirements:**
///
/// - Keep all visible UI text in Brazilian Portuguese.
/// - Create the screen as a full Page named `CofrinhoPage`, not a reusable
/// Component.
/// - Use native, editable FlutterFlow widgets.
/// - Use only one page-level Scaffold to prevent nested Scaffold errors.
/// - Use SafeArea for proper mobile display.
/// - Make the layout responsive for iOS and Android.
/// - Keep the main content vertically scrollable.
/// - Keep the bottom navigation bar fixed.
/// - Use Brazilian currency formatting (R$).
/// - Use placeholder values for saved amounts, financial goals, progress
/// percentages, and activity history.
/// - Prepare all financial values for future database integration.
/// - Calculate progress percentages from saved amounts and target values in a
/// future implementation.
/// - Prepare navigation to `CriarMetaPage` and `DetalhesMetaPage`.
/// - Do not implement backend logic yet.
/// - Do not connect to bank accounts or payment services.
/// - Do not implement real money transfers.
/// - Avoid unnecessary sections and complex financial features.
/// - Prioritize visual consistency with the existing FinQuest application.
///
/// **Expected Result:**
///
/// A polished, modern, and motivating virtual savings dashboard where users
/// can visualize their total simulated savings, track financial goals,
/// monitor progress, create new savings objectives, and review manually
/// recorded savings.
///
/// The interface should feel friendly, educational, and rewarding,
/// maintaining the compact, rounded, and minimalist design of FinQuest.
class PageCofrinhoWidget extends StatefulWidget {
  const PageCofrinhoWidget({super.key, this.api, this.sessao});

  final MetasApi? api;
  final SessaoAutenticacao? sessao;

  static String routeName = 'PageCofrinho';
  static String routePath = '/pageCofrinho';

  @override
  State<PageCofrinhoWidget> createState() => _PageCofrinhoWidgetState();
}

class _PageCofrinhoWidgetState extends State<PageCofrinhoWidget> {
  late PageCofrinhoModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context,
        () => PageCofrinhoModel(api: widget.api, sessao: widget.sessao));
    _model.controle.addListener(_atualizarTela);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _model.controle.carregar();
    });
  }

  @override
  void dispose() {
    _model.controle.removeListener(_atualizarTela);
    _model.dispose();

    super.dispose();
  }

  void _atualizarTela() {
    if (mounted) setState(() {});
  }

  Future<void> _atualizarMetas() => _model.controle.carregar(atualizar: true);

  bool _confirmandoExclusao = false;
  Future<void> _confirmarExclusao(MetaRecebida meta) async {
    if (_confirmandoExclusao || _model.controle.excluindo.isNotEmpty) return;
    _confirmandoExclusao = true;
    final sessao = widget.sessao ?? SessaoAutenticacao.instance;
    final usuario = sessao.usuario;
    try {
      Object? falha;
      await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (_) => ConfirmarExclusaoMetaDialog(
                tituloMeta: meta.titulo,
                confirmar: () async {
                  if (!mounted ||
                      usuario == null ||
                      !identical(sessao.usuario, usuario)) {
                    return false;
                  }
                  try {
                    return await _model.controle.excluir(meta.id);
                  } catch (erro) {
                    falha = erro;
                    return false;
                  }
                },
              ));
      if (falha != null) throw falha!;
    } catch (erro) {
      if (!mounted) return;
      final mensagem = erro is FalhaMetas
          ? erro.mensagem
          : erro is FalhaAutenticacao
              ? erro.mensagem
              : 'Não foi possível excluir a meta. Tente novamente.';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(mensagem)));
    } finally {
      _confirmandoExclusao = false;
    }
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
              Expanded(
                flex: 1,
                child: Container(
                  child: SingleChildScrollView(
                    primary: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                              20.0, 14.0, 20.0, 24.0),
                          child: Container(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.max,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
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
                                            'Meu cofrinho',
                                            style: FlutterFlowTheme.of(context)
                                                .headlineLarge
                                                .override(
                                                  font: GoogleFonts.interTight(
                                                    fontWeight: FontWeight.bold,
                                                    fontStyle:
                                                        FlutterFlowTheme.of(
                                                                context)
                                                            .headlineLarge
                                                            .fontStyle,
                                                  ),
                                                  color:
                                                      const Color(0xFF10544F),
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
                                            'Cada economia te aproxima dos seus sonhos.',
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
                                                  color: FlutterFlowTheme.of(
                                                          context)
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
                                        ].divide(const SizedBox(height: 4.0)),
                                      ),
                                    ),
                                    const Icon(
                                      Icons.savings_rounded,
                                      color: Color(0xFFD8F276),
                                      size: 32.0,
                                    ),
                                  ],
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
                                      child: Stack(
                                        alignment: const AlignmentDirectional(
                                            -1.0, -1.0),
                                        children: [
                                          Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'TOTAL ECONOMIZADO',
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
                                                              0xFFD8F276),
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontStyle:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .labelSmall
                                                                  .fontStyle,
                                                          lineHeight: 1.4,
                                                        ),
                                              ),
                                              Text(
                                                _model
                                                    .controle.totalEconomizado,
                                                style:
                                                    FlutterFlowTheme.of(context)
                                                        .bodyMedium
                                                        .override(
                                                          font:
                                                              GoogleFonts.inter(
                                                            fontWeight:
                                                                FontWeight.w900,
                                                            fontStyle:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .bodyMedium
                                                                    .fontStyle,
                                                          ),
                                                          color: Colors.white,
                                                          fontSize: 32.0,
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FontWeight.w900,
                                                          fontStyle:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .bodyMedium
                                                                  .fontStyle,
                                                          lineHeight: 1.4,
                                                        ),
                                              ),
                                              Text(
                                                'Seu dinheiro está crescendo!',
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
                                                              0xCCFFFFFF),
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
                                          Opacity(
                                            opacity: 0.2,
                                            child: Align(
                                              alignment:
                                                  const AlignmentDirectional(
                                                      1.0, -1.0),
                                              child: SizedBox(
                                                width: 60.0,
                                                height: 60.0,
                                                child: const Icon(
                                                  Icons
                                                      .account_balance_wallet_rounded,
                                                  color: Colors.white,
                                                  size: 60.0,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Wrap(
                                      alignment: WrapAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Minhas metas',
                                          style: FlutterFlowTheme.of(context)
                                              .titleMedium
                                              .override(
                                                font: GoogleFonts.interTight(
                                                  fontWeight: FontWeight.bold,
                                                  fontStyle:
                                                      FlutterFlowTheme.of(
                                                              context)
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
                                          _model.controle.quantidade,
                                          style: FlutterFlowTheme.of(context)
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
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .secondaryText,
                                                letterSpacing: 0.0,
                                                fontWeight:
                                                    FlutterFlowTheme.of(context)
                                                        .labelSmall
                                                        .fontWeight,
                                                fontStyle:
                                                    FlutterFlowTheme.of(context)
                                                        .labelSmall
                                                        .fontStyle,
                                                lineHeight: 1.4,
                                              ),
                                        ),
                                      ],
                                    ),
                                    if (_model.controle.carregando &&
                                        !_model.controle.carregou)
                                      Text('Carregando metas…',
                                          style: FlutterFlowTheme.of(context)
                                              .bodySmall),
                                    if (_model.controle.erro != null)
                                      InkWell(
                                        onTap: _atualizarMetas,
                                        child: Text(
                                            '${_model.controle.erro} Toque para tentar novamente.',
                                            style: FlutterFlowTheme.of(context)
                                                .bodySmall),
                                      ),
                                    if (_model.controle.carregou &&
                                        _model.controle.metas.isEmpty)
                                      Text(
                                          'Você ainda não tem metas. Crie sua primeira meta!',
                                          style: FlutterFlowTheme.of(context)
                                              .bodySmall),
                                    for (final entrada
                                        in _model.controle.metas.indexed)
                                      GoalCardWidget(
                                        key: ValueKey('meta-${entrada.$2.id}'),
                                        iconBg: entrada.$1.isEven
                                            ? const Color(0xFFDDD8F4)
                                            : const Color(0xFFE4F2D7),
                                        icon: Icon(
                                          entrada.$1.isEven
                                              ? Icons.smartphone_rounded
                                              : Icons.shield_rounded,
                                          color: const Color(0xFF10544F),
                                          size: 24.0,
                                        ),
                                        title:
                                            '${entrada.$2.titulo} · ${entrada.$2.categoria}',
                                        saved:
                                            entrada.$2.dinheiro('saved_amount'),
                                        target:
                                            'de ${entrada.$2.dinheiro('target_amount')}',
                                        progressTxt:
                                            '${entrada.$2.progresso.toStringAsFixed(2).replaceAll('.', ',')}%',
                                        progressVal: entrada.$2.progresso / 100,
                                        metaId: entrada.$2.id.toString(),
                                        aoRetornar: _atualizarMetas,
                                        aoExcluir: () =>
                                            _confirmarExclusao(entrada.$2),
                                        excluindo: _model
                                            .controle.excluindo.isNotEmpty,
                                      ),
                                  ].divide(const SizedBox(height: 16.0)),
                                ),
                                InkWell(
                                  splashColor: Colors.transparent,
                                  focusColor: Colors.transparent,
                                  hoverColor: Colors.transparent,
                                  highlightColor: Colors.transparent,
                                  onTap: () async {
                                    final metaId =
                                        await context.pushNamed<String>(
                                      PageCriarMetaWidget.routeName,
                                      extra: <String, dynamic>{
                                        '__transition_info__':
                                            const TransitionInfo(
                                          hasTransition: true,
                                          transitionType:
                                              PageTransitionType.rightToLeft,
                                          duration: Duration(milliseconds: 300),
                                        ),
                                      },
                                    );
                                    if (!context.mounted) return;
                                    if (metaId != null) {
                                      await _atualizarMetas();
                                      if (!context.mounted) return;
                                      await context.pushNamed(
                                        PageDetalhesMetaWidget.routeName,
                                        queryParameters: {'metaId': metaId},
                                      );
                                    }
                                    if (mounted) await _atualizarMetas();
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFD8F276),
                                      borderRadius: BorderRadius.circular(24.0),
                                      shape: BoxShape.rectangle,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(16.0),
                                      child: Container(
                                        child: Container(
                                          alignment: const AlignmentDirectional(
                                              0.0, 0.0),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              const Icon(
                                                Icons.add_rounded,
                                                color: Color(0xFF10544F),
                                                size: 24.0,
                                              ),
                                              Flexible(
                                                  child: Text(
                                                'Criar nova meta',
                                                style:
                                                    FlutterFlowTheme.of(context)
                                                        .bodyMedium
                                                        .override(
                                                          font:
                                                              GoogleFonts.inter(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontStyle:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .bodyMedium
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
                                                                  .bodyMedium
                                                                  .fontStyle,
                                                          lineHeight: 1.4,
                                                        ),
                                              )),
                                            ].divide(
                                                const SizedBox(width: 8.0)),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDDD8F4),
                                    borderRadius: BorderRadius.circular(24.0),
                                    shape: BoxShape.rectangle,
                                    border: Border.all(
                                      color: const Color(0xFFC5BEE9),
                                      width: 1.0,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Container(
                                      child: Row(
                                        mainAxisSize: MainAxisSize.max,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          const Icon(
                                            Icons.lightbulb_rounded,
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
                                                  style: FlutterFlowTheme.of(
                                                          context)
                                                      .labelLarge
                                                      .override(
                                                        font: GoogleFonts.inter(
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
                                                  'Guardar um pouquinho de cada vez também é uma grande conquista!',
                                                  style: FlutterFlowTheme.of(
                                                          context)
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
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      'Últimas economias',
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
                                    Container(
                                      decoration: BoxDecoration(
                                        color: FlutterFlowTheme.of(context)
                                            .secondaryBackground,
                                        borderRadius:
                                            BorderRadius.circular(24.0),
                                        shape: BoxShape.rectangle,
                                        border: Border.all(
                                          color: FlutterFlowTheme.of(context)
                                              .alternate,
                                          width: 1.0,
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(16.0),
                                        child: Container(
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              if (_model
                                                      .controle.erroEconomias !=
                                                  null)
                                                InkWell(
                                                    onTap: _atualizarMetas,
                                                    child: Text(
                                                        _model.controle
                                                            .erroEconomias!,
                                                        style:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .bodySmall)),
                                              if (!_model.controle
                                                      .economiasCarregadas &&
                                                  _model.controle
                                                          .erroEconomias ==
                                                      null)
                                                Text('Carregando economias…',
                                                    style: FlutterFlowTheme.of(
                                                            context)
                                                        .bodySmall),
                                              if (_model.controle
                                                      .economiasCarregadas &&
                                                  _model.controle.economias
                                                      .isEmpty)
                                                Text(
                                                  'Nenhuma economia registrada.',
                                                  style: FlutterFlowTheme.of(
                                                          context)
                                                      .bodySmall,
                                                ),
                                              for (final item
                                                  in _model.controle.economias)
                                                ActivityItemWidget(
                                                  key: ValueKey(
                                                      'economia-${item.id}'),
                                                  title: item.titulo,
                                                  value:
                                                      '+ ${formatarDinheiro(item.valor)}',
                                                  data: dateTimeFormat(
                                                      'dd/MM/yyyy HH:mm',
                                                      item.data),
                                                ),
                                            ].divide(
                                                const SizedBox(height: 4.0)),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ].divide(const SizedBox(height: 8.0)),
                                ),
                              ].divide(const SizedBox(height: 24.0)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Align(
                alignment: const AlignmentDirectional(0.0, 1.0),
                child: SafeArea(
                  child: Container(
                    decoration: BoxDecoration(
                      color: FlutterFlowTheme.of(context).secondaryBackground,
                    ),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                          8.0, 8.0, 8.0, 8.0),
                      child: Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment:
                            (FFMainAxisAlignment.spaceAround).flutterValue,
                        crossAxisAlignment:
                            (FFCrossAxisAlignment.center).flutterValue,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Flexible(
                              child: InkWell(
                            splashColor: Colors.transparent,
                            focusColor: Colors.transparent,
                            hoverColor: Colors.transparent,
                            highlightColor: Colors.transparent,
                            onTap: () async {
                              context.goNamed(
                                PageHomeWidget.routeName,
                                extra: <String, dynamic>{
                                  '__transition_info__': const TransitionInfo(
                                    hasTransition: true,
                                    transitionType: PageTransitionType.fade,
                                    duration: Duration(milliseconds: 300),
                                  ),
                                },
                              );
                            },
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment:
                                  (FFMainAxisAlignment.start).flutterValue,
                              crossAxisAlignment:
                                  (FFCrossAxisAlignment.center).flutterValue,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Icon(
                                  Icons.home_rounded,
                                  color: FlutterFlowTheme.of(context)
                                      .secondaryText,
                                  size: 24.0,
                                ),
                                Text(
                                  'Início',
                                  style: FlutterFlowTheme.of(context)
                                      .labelSmall
                                      .override(
                                        font: GoogleFonts.inter(
                                          fontWeight:
                                              FlutterFlowTheme.of(context)
                                                  .labelSmall
                                                  .fontWeight,
                                          fontStyle:
                                              FlutterFlowTheme.of(context)
                                                  .labelSmall
                                                  .fontStyle,
                                        ),
                                        color: FlutterFlowTheme.of(context)
                                            .secondaryText,
                                        letterSpacing: 0.0,
                                        fontWeight: FlutterFlowTheme.of(context)
                                            .labelSmall
                                            .fontWeight,
                                        fontStyle: FlutterFlowTheme.of(context)
                                            .labelSmall
                                            .fontStyle,
                                      ),
                                ),
                              ].divide(const SizedBox(height: 4.0)),
                            ),
                          )),
                          Flexible(
                              child: InkWell(
                            splashColor: Colors.transparent,
                            focusColor: Colors.transparent,
                            hoverColor: Colors.transparent,
                            highlightColor: Colors.transparent,
                            onTap: () async {
                              context.goNamed(
                                PageMissoesWidget.routeName,
                                extra: <String, dynamic>{
                                  '__transition_info__': const TransitionInfo(
                                    hasTransition: true,
                                    transitionType: PageTransitionType.fade,
                                    duration: Duration(milliseconds: 300),
                                  ),
                                },
                              );
                            },
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment:
                                  (FFMainAxisAlignment.start).flutterValue,
                              crossAxisAlignment:
                                  (FFCrossAxisAlignment.center).flutterValue,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Icon(
                                  Icons.flag_rounded,
                                  color: FlutterFlowTheme.of(context)
                                      .secondaryText,
                                  size: 24.0,
                                ),
                                Text(
                                  'Missões',
                                  style: FlutterFlowTheme.of(context)
                                      .labelSmall
                                      .override(
                                        font: GoogleFonts.inter(
                                          fontWeight:
                                              FlutterFlowTheme.of(context)
                                                  .labelSmall
                                                  .fontWeight,
                                          fontStyle:
                                              FlutterFlowTheme.of(context)
                                                  .labelSmall
                                                  .fontStyle,
                                        ),
                                        color: FlutterFlowTheme.of(context)
                                            .secondaryText,
                                        letterSpacing: 0.0,
                                        fontWeight: FlutterFlowTheme.of(context)
                                            .labelSmall
                                            .fontWeight,
                                        fontStyle: FlutterFlowTheme.of(context)
                                            .labelSmall
                                            .fontStyle,
                                      ),
                                ),
                              ].divide(const SizedBox(height: 4.0)),
                            ),
                          )),
                          Flexible(
                              child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment:
                                (FFMainAxisAlignment.start).flutterValue,
                            crossAxisAlignment:
                                (FFCrossAxisAlignment.center).flutterValue,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Container(
                                width: 48.0,
                                height: 32.0,
                                decoration: BoxDecoration(
                                  color: FlutterFlowTheme.of(context).secondary,
                                  borderRadius: BorderRadius.circular(9999.0),
                                ),
                                alignment: const AlignmentDirectional(0.0, 0.0),
                                child: Icon(
                                  Icons.savings_rounded,
                                  color: FlutterFlowTheme.of(context).primary,
                                  size: 24.0,
                                ),
                              ),
                              Text(
                                'Cofrinho',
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
                            ].divide(const SizedBox(height: 4.0)),
                          )),
                          Flexible(
                              child: InkWell(
                            splashColor: Colors.transparent,
                            focusColor: Colors.transparent,
                            hoverColor: Colors.transparent,
                            highlightColor: Colors.transparent,
                            onTap: () async {
                              context.goNamed(
                                PagePerfilWidget.routeName,
                                extra: <String, dynamic>{
                                  '__transition_info__': const TransitionInfo(
                                    hasTransition: true,
                                    transitionType: PageTransitionType.fade,
                                    duration: Duration(milliseconds: 300),
                                  ),
                                },
                              );
                            },
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment:
                                  (FFMainAxisAlignment.start).flutterValue,
                              crossAxisAlignment:
                                  (FFCrossAxisAlignment.center).flutterValue,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Icon(
                                  Icons.person_outline_rounded,
                                  color: FlutterFlowTheme.of(context)
                                      .secondaryText,
                                  size: 24.0,
                                ),
                                Text(
                                  'Perfil',
                                  style: FlutterFlowTheme.of(context)
                                      .labelSmall
                                      .override(
                                        font: GoogleFonts.inter(
                                          fontWeight:
                                              FlutterFlowTheme.of(context)
                                                  .labelSmall
                                                  .fontWeight,
                                          fontStyle:
                                              FlutterFlowTheme.of(context)
                                                  .labelSmall
                                                  .fontStyle,
                                        ),
                                        color: FlutterFlowTheme.of(context)
                                            .secondaryText,
                                        letterSpacing: 0.0,
                                        fontWeight: FlutterFlowTheme.of(context)
                                            .labelSmall
                                            .fontWeight,
                                        fontStyle: FlutterFlowTheme.of(context)
                                            .labelSmall
                                            .fontStyle,
                                      ),
                                ),
                              ].divide(const SizedBox(height: 4.0)),
                            ),
                          )),
                        ],
                      ),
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
