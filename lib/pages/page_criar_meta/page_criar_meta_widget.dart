import '/components/category_card_widget.dart';
import '/backend/api_requests/metas_api.dart';
import '/backend/api_requests/autenticacao_api.dart';
import '/components/goal_validation_error_dialog_widget.dart';
import '/components/time_option_widget.dart';
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/custom_functions.dart' as functions;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'page_criar_meta_model.dart';
export 'page_criar_meta_model.dart';

/// **1.
///
/// Screen Description:**
///
/// Create a mobile Create Savings Goal Page (`CriarMetaPage`) for
/// **FinQuest**, a gamified financial education application where users learn
/// personal finance through interactive lessons, financial challenges,
/// savings goals, and XP rewards.
///
/// This screen allows users to create personalized financial savings goals
/// inside the Virtual Piggy Bank feature.
///
/// Users should be able to name their savings goal, choose a category, enter
/// the total amount they want to save, and define a deadline for achieving
/// their objective.
///
/// The screen should also display an estimated monthly savings amount based
/// on the goal value and selected timeframe.
///
/// FinQuest is an educational financial simulator, not a banking application.
/// All values represent manually tracked savings goals without real bank
/// transactions or financial account connections.
///
/// The goal creation experience should feel simple, motivating, accessible,
/// and beginner-friendly.
///
/// **2. Visual Style:**
///
/// Use a clean, modern, minimalist, and friendly design consistent with the
/// existing FinQuest HomePage, CofrinhoPage, MissoesPage, and PerfilPage.
///
/// Maintain the FinQuest visual identity:
///
/// - Off-white background (#FAFAF8).
/// - Dark teal (#10544F) as the primary color.
/// - Lime green (#D8F276) for highlights and important actions.
/// - Soft lavender (#DDD8F4) for informational cards.
/// - Soft light green (#E4F2D7) for savings indicators.
/// - Dark text (#222827).
/// - Light gray borders (#E1E5E3).
/// - Rounded cards with subtle shadows.
/// - Minimalist financial icons.
/// - Modern typography similar to Inter.
/// - Compact spacing and clear visual hierarchy.
///
/// Use large, rounded input fields, soft pastel selection cards, and a
/// friendly financial illustration.
///
/// The interface should feel like a modern gamified savings planner rather
/// than a traditional banking form.
///
/// Avoid excessive decorations, complex charts, or unnecessary financial
/// terminology.
///
/// **3. Essential UI Elements:**
///
/// **Top Navigation Header:**
///
/// Create a clean horizontal header containing:
///
/// - Back arrow icon on the left.
/// - Centered title: "Criar meta".
/// - Small piggy bank icon on the right.
///
/// The back arrow should be prepared to navigate to `CofrinhoPage`.
///
/// **Introduction Section:**
///
/// Below the header, display:
///
/// - Large bold title: "Qual é o seu próximo sonho?"
/// - Subtitle: "Defina uma meta e descubra quanto guardar para realizá-la."
///
/// Add a small decorative illustration containing a piggy bank, coins, or a
/// target icon in a soft lavender or lime-green circular background.
///
/// **Goal Name Input:**
///
/// Create a labeled text input field:
///
/// Label: "Nome da meta"
///
/// Placeholder: "Ex: Meu celular novo"
///
/// Include a small target icon on the left side of the input.
///
/// Use a white background, light-gray border, rounded corners, and
/// comfortable internal padding.
///
/// **Goal Category Selection:**
///
/// Add a section title:
///
/// "Categoria"
///
/// Below it, display a two-column grid containing four selectable rounded
/// category cards:
///
/// - "Tecnologia" — smartphone icon.
/// - "Educação" — graduation cap icon.
/// - "Viagem" — airplane icon.
/// - "Outros" — target icon.
///
/// The selected category should have a pale lime-green background, dark teal
/// border, and dark teal icon.
///
/// The other categories should have white or light-gray backgrounds with
/// subtle borders.
///
/// Use "Tecnologia" as the initially selected category.
///
/// Only one category can be selected at a time.
///
/// **Savings Target Input:**
///
/// Create a labeled currency input field:
///
/// Label: "Quanto você quer economizar?"
///
/// Placeholder value: "R$ 1.200,00"
///
/// Use a large bold currency display with dark teal typography.
///
/// Include a small wallet or coins icon.
///
/// The field should be prepared to accept Brazilian Real (BRL) values.
///
/// **Deadline Selection:**
///
/// Add a section title:
///
/// "Em quanto tempo?"
///
/// Below it, display three horizontally aligned selectable rounded options:
///
/// - "3 meses"
/// - "6 meses"
/// - "12 meses"
///
/// Highlight the selected "6 meses" option with a lime-green background and
/// dark teal border.
///
/// Other options should have white backgrounds and light-gray borders.
///
/// Below the options, add a small calendar icon and supporting text:
///
/// "Escolha um prazo para alcançar seu objetivo."
///
/// **Monthly Savings Simulation Card:**
///
/// Create a prominent rounded light-lavender card containing:
///
/// - Small calculator or coins icon.
/// - Small uppercase label: "PLANEJAMENTO DA META".
/// - Title: "Você precisa guardar".
/// - Large bold value: "R$ 200,00".
/// - Supporting text: "por mês durante 6 meses".
///
/// Below the estimated amount, add a small explanatory line:
///
/// "R$ 1.200,00 ÷ 6 meses = R$ 200,00 por mês"
///
/// Use dark teal typography and lime-green highlights.
///
/// The displayed values should initially be placeholders but prepared for
/// future dynamic calculations based on the entered target amount and
/// selected deadline.
///
/// **Motivational Tip Card:**
///
/// Create a compact rounded light-green card containing:
///
/// - Lightbulb icon.
/// - Title: "Dica FinQuest".
/// - Text: "Começar com pequenos valores é o primeiro passo para realizar
/// seus sonhos!"
///
/// Use friendly typography and comfortable spacing.
///
/// **Primary Action Button:**
///
/// At the bottom of the screen, add a wide dark teal button with rounded
/// corners.
///
/// Include:
///
/// - Plus or checkmark icon.
/// - White bold text: "Criar minha meta".
///
/// The button should be prepared to save the financial goal and navigate back
/// to `CofrinhoPage` after successful creation.
///
/// **Secondary Action:**
///
/// Below the primary button, add a small centered text action:
///
/// "Cancelar"
///
/// Use muted gray typography.
///
/// This action should be prepared to return to the previous screen without
/// saving changes.
///
/// **Additional Requirements:**
///
/// - Keep all visible UI text in Brazilian Portuguese.
/// - Create the screen as a full Page named `CriarMetaPage`, not a reusable
/// Component.
/// - Use native, editable FlutterFlow widgets.
/// - Use only one page-level Scaffold to avoid nested Scaffold errors.
/// - Use SafeArea for proper display on iOS and Android.
/// - Make the layout responsive for different smartphone sizes.
/// - Use a vertically scrollable main content area.
/// - Keep the primary action button accessible near the bottom of the screen.
/// - Do not include the main bottom navigation bar on this page.
/// - Use placeholder values for the goal name, category, amount, timeframe,
/// and monthly savings estimate.
/// - Prepare the input fields for future form validation.
/// - Prepare the savings simulation for future dynamic calculation.
/// - Use Brazilian currency formatting (R$) with decimal commas.
/// - The monthly savings estimate should be calculated by dividing the target
/// amount by the selected number of months.
/// - Do not implement database connections or backend logic yet.
/// - Do not connect to bank accounts or process real financial transactions.
/// - Do not add unnecessary sections or unrelated features.
/// - Prioritize visual consistency with the existing FinQuest application.
///
/// **Expected Result:**
///
/// A polished, intuitive, and motivating savings goal creation screen where
/// users can define a financial objective, choose a category, enter a target
/// amount, select a timeframe, and visualize how much they need to save each
/// month.
///
/// The design should be compact, friendly, modern, and consistent with the
/// FinQuest visual identity, combining financial education with an engaging
/// goal-setting experience.
class PageCriarMetaWidget extends StatefulWidget {
  const PageCriarMetaWidget({super.key});

  static String routeName = 'PageCriarMeta';
  static String routePath = '/pageCriarMeta';

  @override
  State<PageCriarMetaWidget> createState() => _PageCriarMetaWidgetState();
}

class _PageCriarMetaWidgetState extends State<PageCriarMetaWidget> {
  late PageCriarMetaModel _model;

  bool _criando = false;

  Future<void> _criarMeta() async {
    if (_criando) return;
    _criando = true;
    try {
      final meta = await MetasApi().criar(
        _model.goalNameInputTextController!.text,
        _model.selectedCategory ?? '',
        _model.goalAmountInputTextController!.text,
        _model.selectedMonths ?? 0,
      );
      if (!mounted) return;
      context.pop(meta.id.toString());
    } catch (erro) {
      if (!mounted) return;
      final mensagem = erro is FalhaMetas
          ? erro.mensagem
          : erro is FalhaAutenticacao
              ? erro.mensagem
              : 'Não foi possível criar a meta.';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(mensagem)));
    } finally {
      _criando = false;
    }
  }

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => PageCriarMetaModel());

    _model.goalNameInputTextController ??= TextEditingController();
    _model.goalNameInputFocusNode ??= FocusNode();

    _model.goalAmountInputTextController ??= TextEditingController();
    _model.goalAmountInputFocusNode ??= FocusNode();
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        splashFactory: NoSplash.splashFactory,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
      ),
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(overscroll: false),
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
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
                              20.0, 14.0, 20.0, 16.0),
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
                                    Icons.arrow_back_rounded,
                                    color: Color(0xFF10544F),
                                    size: 24.0,
                                  ),
                                  onPressed: () async {
                                    context.safePop();
                                  },
                                ),
                                Expanded(
                                  flex: 1,
                                  child: Text(
                                    'Criar meta',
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
                          decoration: const BoxDecoration(
                            color: Color(0xFFE1E5E3),
                            shape: BoxShape.rectangle,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Container(
                      child: SingleChildScrollView(
                        primary: false,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: const EdgeInsetsDirectional.fromSTEB(
                                  20.0, 16.0, 20.0, 24.0),
                              child: Container(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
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
                                                'Qual é o seu próximo sonho?',
                                                style:
                                                    FlutterFlowTheme.of(context)
                                                        .headlineSmall
                                                        .override(
                                                          font: GoogleFonts
                                                              .interTight(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontStyle:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .headlineSmall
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
                                                                  .headlineSmall
                                                                  .fontStyle,
                                                        ),
                                              ),
                                              Text(
                                                'Defina uma meta e descubra quanto guardar para realizá-la.',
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
                                                      color:
                                                          FlutterFlowTheme.of(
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
                                            ].divide(
                                                const SizedBox(height: 4.0)),
                                          ),
                                        ),
                                        Container(
                                          width: 60.0,
                                          height: 60.0,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFDDD8F4),
                                            borderRadius:
                                                BorderRadius.circular(9999.0),
                                            shape: BoxShape.rectangle,
                                          ),
                                          alignment: const AlignmentDirectional(
                                              0.0, 0.0),
                                          child: const Icon(
                                            Icons.track_changes_rounded,
                                            color: Color(0xFF10544F),
                                            size: 32.0,
                                          ),
                                        ),
                                      ].divide(const SizedBox(width: 16.0)),
                                    ),
                                    Column(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Nome da meta',
                                          style: FlutterFlowTheme.of(context)
                                              .labelMedium
                                              .override(
                                                font: GoogleFonts.inter(
                                                  fontWeight:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .labelMedium
                                                          .fontWeight,
                                                  fontStyle:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .labelMedium
                                                          .fontStyle,
                                                ),
                                                color:
                                                    FlutterFlowTheme.of(context)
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
                                                lineHeight: 1.4,
                                              ),
                                        ),
                                        TextFormField(
                                          controller: _model
                                              .goalNameInputTextController,
                                          focusNode:
                                              _model.goalNameInputFocusNode,
                                          obscureText: false,
                                          decoration: InputDecoration(
                                            hintText: 'Ex: Meu celular novo',
                                            hintStyle: TextStyle(
                                              color:
                                                  FlutterFlowTheme.of(context)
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
                                              Icons.track_changes_rounded,
                                              color:
                                                  FlutterFlowTheme.of(context)
                                                      .secondaryText,
                                              size: 20.0,
                                            ),
                                          ),
                                          style: FlutterFlowTheme.of(context)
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
                                          validator: _model
                                              .goalNameInputTextControllerValidator
                                              .asValidator(context),
                                        ),
                                      ].divide(const SizedBox(height: 8.0)),
                                    ),
                                    Column(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Categoria',
                                          style: FlutterFlowTheme.of(context)
                                              .labelMedium
                                              .override(
                                                font: GoogleFonts.inter(
                                                  fontWeight:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .labelMedium
                                                          .fontWeight,
                                                  fontStyle:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .labelMedium
                                                          .fontStyle,
                                                ),
                                                color:
                                                    FlutterFlowTheme.of(context)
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
                                                lineHeight: 1.4,
                                              ),
                                        ),
                                        GridView(
                                          padding: EdgeInsets.zero,
                                          gridDelegate:
                                              const SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: 2,
                                            crossAxisSpacing: 12.0,
                                            mainAxisSpacing: 12.0,
                                            childAspectRatio: 1.0,
                                          ),
                                          primary: false,
                                          keyboardDismissBehavior:
                                              ScrollViewKeyboardDismissBehavior
                                                  .onDrag,
                                          shrinkWrap: true,
                                          scrollDirection: Axis.vertical,
                                          children: [
                                            InkWell(
                                              splashColor: Colors.transparent,
                                              focusColor: Colors.transparent,
                                              hoverColor: Colors.transparent,
                                              highlightColor:
                                                  Colors.transparent,
                                              onTap: () async {
                                                _model.selectedCategory =
                                                    'Tecnologia';
                                                safeSetState(() {});
                                              },
                                              child: Container(
                                                child: wrapWithModel(
                                                  model:
                                                      _model.categoryCardModel1,
                                                  updateCallback: () =>
                                                      safeSetState(() {}),
                                                  child: CategoryCardWidget(
                                                    selected: _model
                                                            .selectedCategory ==
                                                        'Tecnologia',
                                                    icon: Icon(
                                                      Icons.smartphone_rounded,
                                                      color:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .primaryText,
                                                      size: 24.0,
                                                    ),
                                                    label: 'Tecnologia',
                                                  ),
                                                ),
                                              ),
                                            ),
                                            InkWell(
                                              splashColor: Colors.transparent,
                                              focusColor: Colors.transparent,
                                              hoverColor: Colors.transparent,
                                              highlightColor:
                                                  Colors.transparent,
                                              onTap: () async {
                                                _model.selectedCategory =
                                                    'Educação';
                                                safeSetState(() {});
                                              },
                                              child: Container(
                                                child: wrapWithModel(
                                                  model:
                                                      _model.categoryCardModel2,
                                                  updateCallback: () =>
                                                      safeSetState(() {}),
                                                  child: CategoryCardWidget(
                                                    selected: _model
                                                            .selectedCategory ==
                                                        'Educação',
                                                    icon: Icon(
                                                      Icons.school_rounded,
                                                      color:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .primaryText,
                                                      size: 24.0,
                                                    ),
                                                    label: 'Educação',
                                                  ),
                                                ),
                                              ),
                                            ),
                                            InkWell(
                                              splashColor: Colors.transparent,
                                              focusColor: Colors.transparent,
                                              hoverColor: Colors.transparent,
                                              highlightColor:
                                                  Colors.transparent,
                                              onTap: () async {
                                                _model.selectedCategory =
                                                    'Viagem';
                                                safeSetState(() {});
                                              },
                                              child: Container(
                                                child: wrapWithModel(
                                                  model:
                                                      _model.categoryCardModel3,
                                                  updateCallback: () =>
                                                      safeSetState(() {}),
                                                  child: CategoryCardWidget(
                                                    selected: _model
                                                            .selectedCategory ==
                                                        'Viagem',
                                                    icon: Icon(
                                                      Icons.flight_rounded,
                                                      color:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .primaryText,
                                                      size: 24.0,
                                                    ),
                                                    label: 'Viagem',
                                                  ),
                                                ),
                                              ),
                                            ),
                                            InkWell(
                                              splashColor: Colors.transparent,
                                              focusColor: Colors.transparent,
                                              hoverColor: Colors.transparent,
                                              highlightColor:
                                                  Colors.transparent,
                                              onTap: () async {
                                                _model.selectedCategory =
                                                    'Outros';
                                                safeSetState(() {});
                                              },
                                              child: Container(
                                                child: wrapWithModel(
                                                  model:
                                                      _model.categoryCardModel4,
                                                  updateCallback: () =>
                                                      safeSetState(() {}),
                                                  child: CategoryCardWidget(
                                                    selected: _model
                                                            .selectedCategory ==
                                                        'Outros',
                                                    icon: Icon(
                                                      Icons.ads_click_rounded,
                                                      color:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .primaryText,
                                                      size: 24.0,
                                                    ),
                                                    label: 'Outros',
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ].divide(const SizedBox(height: 8.0)),
                                    ),
                                    Column(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Quanto você quer economizar?',
                                          style: FlutterFlowTheme.of(context)
                                              .labelMedium
                                              .override(
                                                font: GoogleFonts.inter(
                                                  fontWeight:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .labelMedium
                                                          .fontWeight,
                                                  fontStyle:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .labelMedium
                                                          .fontStyle,
                                                ),
                                                color:
                                                    FlutterFlowTheme.of(context)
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
                                              color: const Color(0xFFE1E5E3),
                                              width: 1.0,
                                            ),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(24.0),
                                            child: Container(
                                              child: Form(
                                                key: _model.formKey,
                                                autovalidateMode:
                                                    AutovalidateMode.disabled,
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.center,
                                                  children: [
                                                    Text(
                                                      'R\$',
                                                      style: FlutterFlowTheme
                                                              .of(context)
                                                          .bodyMedium
                                                          .override(
                                                            font: GoogleFonts
                                                                .inter(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              fontStyle:
                                                                  FlutterFlowTheme.of(
                                                                          context)
                                                                      .bodyMedium
                                                                      .fontStyle,
                                                            ),
                                                            color: const Color(
                                                                0xFF10544F),
                                                            fontSize: 24.0,
                                                            letterSpacing: 0.0,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontStyle:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .bodyMedium
                                                                    .fontStyle,
                                                          ),
                                                    ),
                                                    Expanded(
                                                      flex: 1,
                                                      child: TextFormField(
                                                        controller: _model
                                                            .goalAmountInputTextController,
                                                        focusNode: _model
                                                            .goalAmountInputFocusNode,
                                                        onChanged: (_) =>
                                                            EasyDebounce
                                                                .debounce(
                                                          '_model.goalAmountInputTextController',
                                                          const Duration(
                                                              milliseconds:
                                                                  2000),
                                                          () => safeSetState(
                                                              () {}),
                                                        ),
                                                        obscureText: false,
                                                        decoration:
                                                            const InputDecoration(
                                                          enabledBorder:
                                                              InputBorder.none,
                                                          focusedBorder:
                                                              InputBorder.none,
                                                          errorBorder:
                                                              InputBorder.none,
                                                          focusedErrorBorder:
                                                              InputBorder.none,
                                                          filled: true,
                                                        ),
                                                        style: FlutterFlowTheme
                                                                .of(context)
                                                            .bodyMedium
                                                            .override(
                                                              font: GoogleFonts
                                                                  .inter(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                fontStyle: FlutterFlowTheme.of(
                                                                        context)
                                                                    .bodyMedium
                                                                    .fontStyle,
                                                              ),
                                                              color: const Color(
                                                                  0xFF10544F),
                                                              fontSize: 24.0,
                                                              letterSpacing:
                                                                  0.0,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              fontStyle:
                                                                  FlutterFlowTheme.of(
                                                                          context)
                                                                      .bodyMedium
                                                                      .fontStyle,
                                                            ),
                                                        maxLines: null,
                                                        keyboardType:
                                                            (FFKeyboardType
                                                                    .decimal)
                                                                .flutterValue,
                                                        validator: _model
                                                            .goalAmountInputTextControllerValidator
                                                            .asValidator(
                                                                context),
                                                        inputFormatters: [
                                                          FilteringTextInputFormatter
                                                              .allow(RegExp(
                                                                  '[0-9,.]'))
                                                        ],
                                                      ),
                                                    ),
                                                  ].divide(const SizedBox(
                                                      width: 4.0)),
                                                ),
                                              ),
                                            ),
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
                                        Text(
                                          'Em quanto tempo?',
                                          style: FlutterFlowTheme.of(context)
                                              .labelMedium
                                              .override(
                                                font: GoogleFonts.inter(
                                                  fontWeight:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .labelMedium
                                                          .fontWeight,
                                                  fontStyle:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .labelMedium
                                                          .fontStyle,
                                                ),
                                                color:
                                                    FlutterFlowTheme.of(context)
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
                                                lineHeight: 1.4,
                                              ),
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
                                              child: InkWell(
                                                splashColor: Colors.transparent,
                                                focusColor: Colors.transparent,
                                                hoverColor: Colors.transparent,
                                                highlightColor:
                                                    Colors.transparent,
                                                onTap: () async {
                                                  _model.selectedMonths = 3;
                                                  safeSetState(() {});
                                                },
                                                child: Container(
                                                  child: wrapWithModel(
                                                    model:
                                                        _model.timeOptionModel1,
                                                    updateCallback: () =>
                                                        safeSetState(() {}),
                                                    child: TimeOptionWidget(
                                                      selected: _model
                                                              .selectedMonths ==
                                                          3,
                                                      label: '3 meses',
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              flex: 1,
                                              child: InkWell(
                                                splashColor: Colors.transparent,
                                                focusColor: Colors.transparent,
                                                hoverColor: Colors.transparent,
                                                highlightColor:
                                                    Colors.transparent,
                                                onTap: () async {
                                                  _model.selectedMonths = 6;
                                                  safeSetState(() {});
                                                },
                                                child: Container(
                                                  child: wrapWithModel(
                                                    model:
                                                        _model.timeOptionModel2,
                                                    updateCallback: () =>
                                                        safeSetState(() {}),
                                                    child: TimeOptionWidget(
                                                      selected: _model
                                                              .selectedMonths ==
                                                          6,
                                                      label: '6 meses',
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              flex: 1,
                                              child: InkWell(
                                                splashColor: Colors.transparent,
                                                focusColor: Colors.transparent,
                                                hoverColor: Colors.transparent,
                                                highlightColor:
                                                    Colors.transparent,
                                                onTap: () async {
                                                  _model.selectedMonths = 12;
                                                  safeSetState(() {});
                                                },
                                                child: Container(
                                                  child: wrapWithModel(
                                                    model:
                                                        _model.timeOptionModel3,
                                                    updateCallback: () =>
                                                        safeSetState(() {}),
                                                    child: TimeOptionWidget(
                                                      selected: _model
                                                              .selectedMonths ==
                                                          12,
                                                      label: '12 meses',
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ].divide(const SizedBox(width: 16.0)),
                                        ),
                                        Row(
                                          mainAxisSize: MainAxisSize.max,
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.calendar_today_rounded,
                                              color:
                                                  FlutterFlowTheme.of(context)
                                                      .secondaryText,
                                              size: 14.0,
                                            ),
                                            Text(
                                              'Escolha um prazo para alcançar seu objetivo.',
                                              style:
                                                  FlutterFlowTheme.of(context)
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
                                                            FlutterFlowTheme.of(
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
                                          ].divide(const SizedBox(width: 4.0)),
                                        ),
                                      ].divide(const SizedBox(height: 8.0)),
                                    ),
                                    Container(
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFDDD8F4),
                                        borderRadius:
                                            BorderRadius.circular(24.0),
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
                                              Row(
                                                mainAxisSize: MainAxisSize.max,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: [
                                                  const Icon(
                                                    Icons.calculate_rounded,
                                                    color: Color(0xFF10544F),
                                                    size: 18.0,
                                                  ),
                                                  Text(
                                                    'PLANEJAMENTO DA META',
                                                    style: FlutterFlowTheme.of(
                                                            context)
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
                                                          lineHeight: 1.4,
                                                        ),
                                                  ),
                                                ].divide(
                                                    const SizedBox(width: 8.0)),
                                              ),
                                              Column(
                                                mainAxisSize: MainAxisSize.min,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    'Você precisa guardar',
                                                    style: FlutterFlowTheme.of(
                                                            context)
                                                        .bodyMedium
                                                        .override(
                                                          font:
                                                              GoogleFonts.inter(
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
                                                          color: const Color(
                                                              0xFF222827),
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
                                                  Text(
                                                    'R\$ ${functions.monthlySavingsText(_model.goalAmountInputTextController.text, _model.selectedMonths!)}',
                                                    style: FlutterFlowTheme.of(
                                                            context)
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
                                                          color: const Color(
                                                              0xFF10544F),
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
                                                    'por mês durante ${_model.selectedMonths?.toString()} meses',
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
                                                          color: const Color(
                                                              0xFF222827),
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
                                              const Divider(
                                                height: 16.0,
                                                thickness: 1.0,
                                                indent: 0.0,
                                                endIndent: 0.0,
                                                color: Color(0x1A10544F),
                                              ),
                                              Text(
                                                'R\$ ${functions.formatBrazilianCurrency(_model.goalAmountInputTextController.text)} ÷ ${_model.selectedMonths?.toString()} meses = R\$ ${functions.monthlySavingsText(_model.goalAmountInputTextController.text, _model.selectedMonths!)} por mês',
                                                textAlign: TextAlign.center,
                                                style:
                                                    FlutterFlowTheme.of(context)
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
                                                              0xFF10544F),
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
                                            ].divide(
                                                const SizedBox(height: 16.0)),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Container(
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE4F2D7),
                                        borderRadius:
                                            BorderRadius.circular(24.0),
                                        shape: BoxShape.rectangle,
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
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.center,
                                                  children: [
                                                    Text(
                                                      'Dica FinQuest',
                                                      style: FlutterFlowTheme
                                                              .of(context)
                                                          .labelLarge
                                                          .override(
                                                            font: GoogleFonts
                                                                .inter(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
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
                                                      'Começar com pequenos valores é o primeiro passo para realizar seus sonhos!',
                                                      style:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .bodySmall
                                                              .override(
                                                                font:
                                                                    GoogleFonts
                                                                        .inter(
                                                                  fontWeight: FlutterFlowTheme.of(
                                                                          context)
                                                                      .bodySmall
                                                                      .fontWeight,
                                                                  fontStyle: FlutterFlowTheme.of(
                                                                          context)
                                                                      .bodySmall
                                                                      .fontStyle,
                                                                ),
                                                                color: const Color(
                                                                    0xFF222827),
                                                                letterSpacing:
                                                                    0.0,
                                                                fontWeight: FlutterFlowTheme.of(
                                                                        context)
                                                                    .bodySmall
                                                                    .fontWeight,
                                                                fontStyle: FlutterFlowTheme.of(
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
                                            ].divide(
                                                const SizedBox(width: 16.0)),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Builder(
                                      builder: (context) => FFButtonWidget(
                                        onPressed: () async {
                                          if (!functions.isGoalNamePresent(
                                              _model.goalNameInputTextController
                                                  .text)) {
                                            await showDialog(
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
                                                      FocusScope.of(
                                                              dialogContext)
                                                          .unfocus();
                                                      FocusManager
                                                          .instance.primaryFocus
                                                          ?.unfocus();
                                                    },
                                                    child: SizedBox(
                                                      width: 340.0,
                                                      child:
                                                          const GoalValidationErrorDialogWidget(
                                                        title:
                                                            'Falta uma informação!',
                                                        message:
                                                            'Preencha o nome da sua meta para continuar.',
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },
                                            );
                                          } else if (!functions
                                              .isPositiveBrazilianAmount(_model
                                                  .goalAmountInputTextController
                                                  .text)) {
                                            await showDialog(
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
                                                      FocusScope.of(
                                                              dialogContext)
                                                          .unfocus();
                                                      FocusManager
                                                          .instance.primaryFocus
                                                          ?.unfocus();
                                                    },
                                                    child: SizedBox(
                                                      width: 340.0,
                                                      child:
                                                          const GoalValidationErrorDialogWidget(
                                                        title:
                                                            'Valor inválido!',
                                                        message:
                                                            'Informe um valor maior que zero para sua meta.',
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },
                                            );
                                          } else {
                                            await _criarMeta();
                                          }
                                        },
                                        text: 'Criar minha meta',
                                        options: FFButtonOptions(
                                          width: double.infinity,
                                          height: 52.0,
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
                                  ].divide(const SizedBox(height: 16.0)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
