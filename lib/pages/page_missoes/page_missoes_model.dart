import '/components/mission_node_widget.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'page_missoes_widget.dart' show PageMissoesWidget;
import 'package:flutter/material.dart';

class PageMissoesModel extends FlutterFlowModel<PageMissoesWidget> {
  ///  State fields for stateful widgets in this page.

  // Model for MissionNode.
  late MissionNodeModel missionNodeModel1;
  // Model for MissionNode.
  late MissionNodeModel missionNodeModel2;
  // Model for MissionNode.
  late MissionNodeModel missionNodeModel3;

  @override
  void initState(BuildContext context) {
    missionNodeModel1 = createModel(context, () => MissionNodeModel());
    missionNodeModel2 = createModel(context, () => MissionNodeModel());
    missionNodeModel3 = createModel(context, () => MissionNodeModel());
  }

  @override
  void dispose() {
    missionNodeModel1.dispose();
    missionNodeModel2.dispose();
    missionNodeModel3.dispose();
  }
}
