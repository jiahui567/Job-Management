//
// import 'dart:math';
// import 'dart:ui';
// import 'package:flutter/material.dart';
// import 'package:flutter/scheduler.dart';
// import 'package:flutter_animate/flutter_animate.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:provider/provider.dart';
//
//
// class INVDashboardWidget extends StatefulWidget {
//   const INVDashboardWidget({super.key});
//
//   static String routeName = 'INV_Dashboard';
//   static String routePath = 'iNVDashboard';
//
//   @override
//   State<INVDashboardWidget> createState() => _INVDashboardWidgetState();
// }
//
// class _INVDashboardWidgetState extends State<INVDashboardWidget>
//     with TickerProviderStateMixin {
//
//   final scaffoldKey = GlobalKey<ScaffoldState>();
//
//   final animationsMap = <String, AnimationInfo>{};
//
//   @override
//   void initState() {
//     super.initState();
//
//     animationsMap.addAll({
//       'containerOnPageLoadAnimation1': AnimationInfo(
//         trigger: AnimationTrigger.onPageLoad,
//         effectsBuilder: () => [
//           FadeEffect(
//             curve: Curves.easeInOut,
//             delay: 0.0.ms,
//             duration: 600.0.ms,
//             begin: 0.0,
//             end: 1.0,
//           ),
//           MoveEffect(
//             curve: Curves.easeInOut,
//             delay: 0.0.ms,
//             duration: 600.0.ms,
//             begin: Offset(0.0, 49.0),
//             end: Offset(0.0, 0.0),
//           ),
//           ScaleEffect(
//             curve: Curves.easeInOut,
//             delay: 0.0.ms,
//             duration: 600.0.ms,
//             begin: Offset(1.0, 1.0),
//             end: Offset(1.0, 1.0),
//           ),
//         ],
//       ),
//       'containerOnPageLoadAnimation2': AnimationInfo(
//         trigger: AnimationTrigger.onPageLoad,
//         effectsBuilder: () => [
//           FadeEffect(
//             curve: Curves.easeInOut,
//             delay: 0.0.ms,
//             duration: 600.0.ms,
//             begin: 0.0,
//             end: 1.0,
//           ),
//           MoveEffect(
//             curve: Curves.easeInOut,
//             delay: 0.0.ms,
//             duration: 600.0.ms,
//             begin: Offset(0.0, 49.0),
//             end: Offset(0.0, 0.0),
//           ),
//           ScaleEffect(
//             curve: Curves.easeInOut,
//             delay: 0.0.ms,
//             duration: 600.0.ms,
//             begin: Offset(1.0, 1.0),
//             end: Offset(1.0, 1.0),
//           ),
//         ],
//       ),
//       'containerOnPageLoadAnimation3': AnimationInfo(
//         trigger: AnimationTrigger.onPageLoad,
//         effectsBuilder: () => [
//           FadeEffect(
//             curve: Curves.easeInOut,
//             delay: 0.0.ms,
//             duration: 600.0.ms,
//             begin: 0.0,
//             end: 1.0,
//           ),
//           MoveEffect(
//             curve: Curves.easeInOut,
//             delay: 0.0.ms,
//             duration: 600.0.ms,
//             begin: Offset(0.0, 49.0),
//             end: Offset(0.0, 0.0),
//           ),
//           ScaleEffect(
//             curve: Curves.easeInOut,
//             delay: 0.0.ms,
//             duration: 600.0.ms,
//             begin: Offset(1.0, 1.0),
//             end: Offset(1.0, 1.0),
//           ),
//         ],
//       ),
//       'containerOnPageLoadAnimation4': AnimationInfo(
//         trigger: AnimationTrigger.onPageLoad,
//         effectsBuilder: () => [
//           FadeEffect(
//             curve: Curves.easeInOut,
//             delay: 50.0.ms,
//             duration: 600.0.ms,
//             begin: 0.0,
//             end: 1.0,
//           ),
//           MoveEffect(
//             curve: Curves.easeInOut,
//             delay: 50.0.ms,
//             duration: 600.0.ms,
//             begin: Offset(0.0, 51.0),
//             end: Offset(0.0, 0.0),
//           ),
//           ScaleEffect(
//             curve: Curves.easeInOut,
//             delay: 50.0.ms,
//             duration: 600.0.ms,
//             begin: Offset(1.0, 1.0),
//             end: Offset(1.0, 1.0),
//           ),
//         ],
//       ),
//     });
//     setupAnimations(
//       animationsMap.values.where((anim) =>
//       anim.trigger == AnimationTrigger.onActionTrigger ||
//           !anim.applyInitialState),
//       this,
//     );
//   }
//
//   @override
//   void dispose() {
//     _model.dispose();
//
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () {
//         FocusScope.of(context).unfocus();
//         FocusManager.instance.primaryFocus?.unfocus();
//       },
//       child: Scaffold(
//         key: scaffoldKey,
//         backgroundColor: Color(0xFFefecec),
//         appBar: AppBar(
//           backgroundColor: Color(0xFF021036),
//           automaticallyImplyLeading: false,
//           title: Text(
//             'Invoice Dashboard',
//             style: GoogleFonts.urbanist(
//               textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
//               letterSpacing: 0.0,
//               // color: const Color(0xFF161c24),
//               fontSize: 20,
//               fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//           actions: [],
//           centerTitle: true,
//           elevation: 0,
//         ),
//         body: SafeArea(
//           top: true,
//           child: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.max,
//               children: [
//                 Padding(
//                   padding: EdgeInsets.all(12),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.max,
//                     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                     crossAxisAlignment: CrossAxisAlignment.center,
//                     children: [
//                       Container(
//                         width: MediaQuery.sizeOf(context).width * 0.44,
//                         height: 110,
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           boxShadow: [
//                             BoxShadow(
//                               blurRadius: 4,
//                               color: Color(0x3F14181B),
//                               offset: Offset(
//                                 0.0,
//                                 3,
//                               ),
//                             )
//                           ],
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Padding(
//                           padding: EdgeInsets.all(12),
//                           child: Column(
//                             mainAxisSize: MainAxisSize.max,
//                             mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Row(
//                                 mainAxisSize: MainAxisSize.max,
//                                 crossAxisAlignment: CrossAxisAlignment.end,
//                                 children: [
//                                   Padding(
//                                     padding: EdgeInsetsDirectional.fromSTEB(
//                                         0, 8, 0, 5),
//                                     child: Text(
//                                       '+ RM',
//                                       textAlign: TextAlign.start,
//                                       style: FlutterFlowTheme.of(context)
//                                           .displaySmall
//                                           .override(
//                                         fontFamily:
//                                         FlutterFlowTheme.of(context)
//                                             .displaySmallFamily,
//                                         color: FlutterFlowTheme.of(context)
//                                             .vibrantGreen,
//                                         fontSize: 19,
//                                         letterSpacing: 0.0,
//                                         useGoogleFonts:
//                                         !FlutterFlowTheme.of(context)
//                                             .displaySmallIsCustom,
//                                       ),
//                                     ),
//                                   ),
//                                   Padding(
//                                     padding: EdgeInsetsDirectional.fromSTEB(
//                                         4, 8, 0, 3),
//                                     child: Text(
//                                       '2000',
//                                       textAlign: TextAlign.start,
//                                       style: FlutterFlowTheme.of(context)
//                                           .displaySmall
//                                           .override(
//                                         fontFamily:
//                                         FlutterFlowTheme.of(context)
//                                             .displaySmallFamily,
//                                         color: FlutterFlowTheme.of(context)
//                                             .vibrantGreen,
//                                         fontSize: 29,
//                                         letterSpacing: 0.0,
//                                         useGoogleFonts:
//                                         !FlutterFlowTheme.of(context)
//                                             .displaySmallIsCustom,
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                               Text(
//                                 'Earn',
//                                 textAlign: TextAlign.start,
//                                 style: FlutterFlowTheme.of(context)
//                                     .bodySmall
//                                     .override(
//                                   fontFamily: FlutterFlowTheme.of(context)
//                                       .bodySmallFamily,
//                                   color: FlutterFlowTheme.of(context)
//                                       .richTealBlue,
//                                   fontSize: 25,
//                                   letterSpacing: 0.0,
//                                   fontWeight: FontWeight.w800,
//                                   useGoogleFonts:
//                                   !FlutterFlowTheme.of(context)
//                                       .bodySmallIsCustom,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ).animateOnPageLoad(
//                           animationsMap['containerOnPageLoadAnimation1']!),
//                       Container(
//                         width: MediaQuery.sizeOf(context).width * 0.44,
//                         height: 110,
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           boxShadow: [
//                             BoxShadow(
//                               blurRadius: 4,
//                               color: Color(0x3F14181B),
//                               offset: Offset(
//                                 0.0,
//                                 3,
//                               ),
//                             )
//                           ],
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Padding(
//                           padding: EdgeInsetsDirectional.fromSTEB(12, 8, 12, 0),
//                           child: Column(
//                             mainAxisSize: MainAxisSize.max,
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 'Total Invoice:',
//                                 textAlign: TextAlign.start,
//                                 style: FlutterFlowTheme.of(context)
//                                     .bodySmall
//                                     .override(
//                                   fontFamily: FlutterFlowTheme.of(context)
//                                       .bodySmallFamily,
//                                   color: FlutterFlowTheme.of(context)
//                                       .richTealBlue,
//                                   fontSize: 18,
//                                   letterSpacing: 0.0,
//                                   fontWeight: FontWeight.w800,
//                                   useGoogleFonts:
//                                   !FlutterFlowTheme.of(context)
//                                       .bodySmallIsCustom,
//                                 ),
//                               ),
//                               Padding(
//                                 padding:
//                                 EdgeInsetsDirectional.fromSTEB(0, 8, 0, 12),
//                                 child: Text(
//                                   '57',
//                                   textAlign: TextAlign.start,
//                                   style: FlutterFlowTheme.of(context)
//                                       .displaySmall
//                                       .override(
//                                     fontFamily: FlutterFlowTheme.of(context)
//                                         .displaySmallFamily,
//                                     color: FlutterFlowTheme.of(context)
//                                         .richDimmBlue,
//                                     fontSize: 26,
//                                     letterSpacing: 0.0,
//                                     useGoogleFonts:
//                                     !FlutterFlowTheme.of(context)
//                                         .displaySmallIsCustom,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ).animateOnPageLoad(
//                           animationsMap['containerOnPageLoadAnimation2']!),
//                     ],
//                   ),
//                 ),
//                 Padding(
//                   padding: EdgeInsets.all(12),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.max,
//                     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                     children: [
//                       Container(
//                         width: MediaQuery.sizeOf(context).width * 0.44,
//                         height: 110,
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           boxShadow: [
//                             BoxShadow(
//                               blurRadius: 4,
//                               color: Color(0x3F14181B),
//                               offset: Offset(
//                                 0.0,
//                                 3,
//                               ),
//                             )
//                           ],
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Padding(
//                           padding: EdgeInsets.all(12),
//                           child: Column(
//                             mainAxisSize: MainAxisSize.max,
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 'Total Paid:',
//                                 textAlign: TextAlign.start,
//                                 style: FlutterFlowTheme.of(context)
//                                     .bodySmall
//                                     .override(
//                                   fontFamily: FlutterFlowTheme.of(context)
//                                       .bodySmallFamily,
//                                   color: FlutterFlowTheme.of(context)
//                                       .richTealBlue,
//                                   fontSize: 15,
//                                   letterSpacing: 0.0,
//                                   fontWeight: FontWeight.w800,
//                                   useGoogleFonts:
//                                   !FlutterFlowTheme.of(context)
//                                       .bodySmallIsCustom,
//                                 ),
//                               ),
//                               Row(
//                                 mainAxisSize: MainAxisSize.max,
//                                 children: [
//                                   Padding(
//                                     padding: EdgeInsetsDirectional.fromSTEB(
//                                         0, 8, 0, 5),
//                                     child: Text(
//                                       'RM',
//                                       textAlign: TextAlign.start,
//                                       style: FlutterFlowTheme.of(context)
//                                           .displaySmall
//                                           .override(
//                                         fontFamily:
//                                         FlutterFlowTheme.of(context)
//                                             .displaySmallFamily,
//                                         color: FlutterFlowTheme.of(context)
//                                             .richTealBlue,
//                                         fontSize: 17,
//                                         letterSpacing: 0.0,
//                                         useGoogleFonts:
//                                         !FlutterFlowTheme.of(context)
//                                             .displaySmallIsCustom,
//                                       ),
//                                     ),
//                                   ),
//                                   Padding(
//                                     padding: EdgeInsetsDirectional.fromSTEB(
//                                         4, 8, 0, 12),
//                                     child: Text(
//                                       '12,402',
//                                       textAlign: TextAlign.start,
//                                       style: FlutterFlowTheme.of(context)
//                                           .displaySmall
//                                           .override(
//                                         fontFamily:
//                                         FlutterFlowTheme.of(context)
//                                             .displaySmallFamily,
//                                         color: FlutterFlowTheme.of(context)
//                                             .vibrantGreen,
//                                         fontSize: 26,
//                                         letterSpacing: 0.0,
//                                         useGoogleFonts:
//                                         !FlutterFlowTheme.of(context)
//                                             .displaySmallIsCustom,
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),
//                       ).animateOnPageLoad(
//                           animationsMap['containerOnPageLoadAnimation3']!),
//                       Container(
//                         width: MediaQuery.sizeOf(context).width * 0.44,
//                         height: 110,
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           boxShadow: [
//                             BoxShadow(
//                               blurRadius: 4,
//                               color: Color(0x3F14181B),
//                               offset: Offset(
//                                 0.0,
//                                 3,
//                               ),
//                             )
//                           ],
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Padding(
//                           padding: EdgeInsets.all(12),
//                           child: Column(
//                             mainAxisSize: MainAxisSize.max,
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 'Total Overdue:',
//                                 textAlign: TextAlign.start,
//                                 style: FlutterFlowTheme.of(context)
//                                     .bodySmall
//                                     .override(
//                                   fontFamily: FlutterFlowTheme.of(context)
//                                       .bodySmallFamily,
//                                   color: FlutterFlowTheme.of(context)
//                                       .richTealBlue,
//                                   fontSize: 15,
//                                   letterSpacing: 0.0,
//                                   fontWeight: FontWeight.w800,
//                                   useGoogleFonts:
//                                   !FlutterFlowTheme.of(context)
//                                       .bodySmallIsCustom,
//                                 ),
//                               ),
//                               Row(
//                                 mainAxisSize: MainAxisSize.max,
//                                 children: [
//                                   Padding(
//                                     padding: EdgeInsetsDirectional.fromSTEB(
//                                         0, 8, 0, 5),
//                                     child: Text(
//                                       'RM',
//                                       textAlign: TextAlign.start,
//                                       style: FlutterFlowTheme.of(context)
//                                           .displaySmall
//                                           .override(
//                                         fontFamily:
//                                         FlutterFlowTheme.of(context)
//                                             .displaySmallFamily,
//                                         color: FlutterFlowTheme.of(context)
//                                             .richTealBlue,
//                                         fontSize: 17,
//                                         letterSpacing: 0.0,
//                                         useGoogleFonts:
//                                         !FlutterFlowTheme.of(context)
//                                             .displaySmallIsCustom,
//                                       ),
//                                     ),
//                                   ),
//                                   Padding(
//                                     padding: EdgeInsetsDirectional.fromSTEB(
//                                         4, 8, 0, 12),
//                                     child: Text(
//                                       '8,402',
//                                       textAlign: TextAlign.start,
//                                       style: FlutterFlowTheme.of(context)
//                                           .displaySmall
//                                           .override(
//                                         fontFamily:
//                                         FlutterFlowTheme.of(context)
//                                             .displaySmallFamily,
//                                         color: FlutterFlowTheme.of(context)
//                                             .imperialRed,
//                                         fontSize: 26,
//                                         letterSpacing: 0.0,
//                                         useGoogleFonts:
//                                         !FlutterFlowTheme.of(context)
//                                             .displaySmallIsCustom,
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),
//                       ).animateOnPageLoad(
//                           animationsMap['containerOnPageLoadAnimation4']!),
//                     ],
//                   ),
//                 ),
//                 Column(
//                   mainAxisSize: MainAxisSize.max,
//                   children: [
//                     Row(
//                       mainAxisSize: MainAxisSize.max,
//                       children: [
//                         Expanded(
//                           child: Padding(
//                             padding: EdgeInsets.all(15),
//                             child: Container(
//                               width: double.infinity,
//                               height: 184,
//                               decoration: BoxDecoration(
//                                 color:
//                                 FlutterFlowTheme.of(context).richTealBlue,
//                                 borderRadius: BorderRadius.circular(24),
//                               ),
//                               child: Padding(
//                                 padding: EdgeInsets.all(10),
//                                 child: Column(
//                                   mainAxisSize: MainAxisSize.max,
//                                   mainAxisAlignment: MainAxisAlignment.center,
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       'Invoices Overview',
//                                       textAlign: TextAlign.start,
//                                       style: FlutterFlowTheme.of(context)
//                                           .bodyMedium
//                                           .override(
//                                         font: GoogleFonts.notoSans(
//                                           fontWeight: FontWeight.bold,
//                                           fontStyle:
//                                           FlutterFlowTheme.of(context)
//                                               .bodyMedium
//                                               .fontStyle,
//                                         ),
//                                         color: FlutterFlowTheme.of(context)
//                                             .secondaryBackground,
//                                         fontSize: 20,
//                                         letterSpacing: 0.0,
//                                         fontWeight: FontWeight.bold,
//                                         fontStyle:
//                                         FlutterFlowTheme.of(context)
//                                             .bodyMedium
//                                             .fontStyle,
//                                         lineHeight: 1.5,
//                                       ),
//                                     ),
//                                     Text(
//                                       'View all invoices and manage',
//                                       style: FlutterFlowTheme.of(context)
//                                           .bodyMedium
//                                           .override(
//                                         font: GoogleFonts.urbanist(
//                                           fontWeight:
//                                           FlutterFlowTheme.of(context)
//                                               .bodyMedium
//                                               .fontWeight,
//                                           fontStyle:
//                                           FlutterFlowTheme.of(context)
//                                               .bodyMedium
//                                               .fontStyle,
//                                         ),
//                                         color: FlutterFlowTheme.of(context)
//                                             .secondaryBackground,
//                                         fontSize: 14,
//                                         letterSpacing: 0.0,
//                                         fontWeight:
//                                         FlutterFlowTheme.of(context)
//                                             .bodyMedium
//                                             .fontWeight,
//                                         fontStyle:
//                                         FlutterFlowTheme.of(context)
//                                             .bodyMedium
//                                             .fontStyle,
//                                       ),
//                                     ),
//                                     FFButtonWidget(
//                                       onPressed: () async {
//                                         context.pushNamed(
//                                             INVViewInvWidget.routeName);
//                                       },
//                                       text: 'View',
//                                       options: FFButtonOptions(
//                                         height: 40,
//                                         padding: EdgeInsetsDirectional.fromSTEB(
//                                             16, 0, 16, 0),
//                                         iconPadding:
//                                         EdgeInsetsDirectional.fromSTEB(
//                                             0, 0, 0, 0),
//                                         color: FlutterFlowTheme.of(context)
//                                             .culturedWhite1,
//                                         textStyle: FlutterFlowTheme.of(context)
//                                             .titleSmall
//                                             .override(
//                                           fontFamily:
//                                           FlutterFlowTheme.of(context)
//                                               .titleSmallFamily,
//                                           color:
//                                           FlutterFlowTheme.of(context)
//                                               .darkCyanBlue,
//                                           letterSpacing: 0.0,
//                                           useGoogleFonts:
//                                           !FlutterFlowTheme.of(context)
//                                               .titleSmallIsCustom,
//                                         ),
//                                         elevation: 0,
//                                         borderRadius: BorderRadius.circular(30),
//                                       ),
//                                     ),
//                                   ].divide(SizedBox(height: 10)),
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                         Expanded(
//                           child: Padding(
//                             padding: EdgeInsets.all(15),
//                             child: Container(
//                               width: double.infinity,
//                               height: 184,
//                               decoration: BoxDecoration(
//                                 color:
//                                 FlutterFlowTheme.of(context).richTealBlue,
//                                 borderRadius: BorderRadius.circular(24),
//                               ),
//                               child: Padding(
//                                 padding: EdgeInsets.all(10),
//                                 child: Column(
//                                   mainAxisSize: MainAxisSize.max,
//                                   mainAxisAlignment: MainAxisAlignment.center,
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     const SizedBox(height:10),
//                                     Text(
//                                       'Billing & Payments',
//                                       textAlign: TextAlign.start,
//                                       style: FlutterFlowTheme.of(context)
//                                           .bodyMedium
//                                           .override(
//                                         font: GoogleFonts.notoSans(
//                                           fontWeight: FontWeight.bold,
//                                           fontStyle:
//                                           FlutterFlowTheme.of(context)
//                                               .bodyMedium
//                                               .fontStyle,
//                                         ),
//                                         color: FlutterFlowTheme.of(context)
//                                             .secondaryBackground,
//                                         fontSize: 20,
//                                         letterSpacing: 0.0,
//                                         fontWeight: FontWeight.bold,
//                                         fontStyle:
//                                         FlutterFlowTheme.of(context)
//                                             .bodyMedium
//                                             .fontStyle,
//                                         lineHeight: 1.5,
//                                       ),
//                                     ),
//                                     const SizedBox(height:10),
//                                     Text(
//                                       'Track all payment status',
//                                       style: FlutterFlowTheme.of(context)
//                                           .bodyMedium
//                                           .override(
//                                         font: GoogleFonts.urbanist(
//                                           fontWeight:
//                                           FlutterFlowTheme.of(context)
//                                               .bodyMedium
//                                               .fontWeight,
//                                           fontStyle:
//                                           FlutterFlowTheme.of(context)
//                                               .bodyMedium
//                                               .fontStyle,
//                                         ),
//                                         color: FlutterFlowTheme.of(context)
//                                             .secondaryBackground,
//                                         fontSize: 14,
//                                         letterSpacing: 0.0,
//                                         fontWeight:
//                                         FlutterFlowTheme.of(context)
//                                             .bodyMedium
//                                             .fontWeight,
//                                         fontStyle:
//                                         FlutterFlowTheme.of(context)
//                                             .bodyMedium
//                                             .fontStyle,
//                                       ),
//                                     ),
//                                     FFButtonWidget(
//                                       onPressed: () async {
//                                         context.pushNamed(
//                                             INVViewBillingWidget.routeName);
//                                       },
//                                       text: 'View',
//                                       options: FFButtonOptions(
//                                         height: 40,
//                                         padding: EdgeInsetsDirectional.fromSTEB(
//                                             16, 0, 16, 0),
//                                         iconPadding:
//                                         EdgeInsetsDirectional.fromSTEB(
//                                             0, 0, 0, 0),
//                                         color: FlutterFlowTheme.of(context)
//                                             .culturedWhite1,
//                                         textStyle: FlutterFlowTheme.of(context)
//                                             .titleSmall
//                                             .override(
//                                           fontFamily:
//                                           FlutterFlowTheme.of(context)
//                                               .titleSmallFamily,
//                                           color:
//                                           FlutterFlowTheme.of(context)
//                                               .darkCyanBlue,
//                                           letterSpacing: 0.0,
//                                           useGoogleFonts:
//                                           !FlutterFlowTheme.of(context)
//                                               .titleSmallIsCustom,
//                                         ),
//                                         elevation: 0,
//                                         borderRadius: BorderRadius.circular(30),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//                 Padding(
//                   padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
//                   child: Container(
//                     width: double.infinity,
//                     decoration: BoxDecoration(
//                       color: FlutterFlowTheme.of(context).primaryBackground,
//                     ),
//                     child: Padding(
//                       padding: EdgeInsets.all(16),
//                       child: Column(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           Padding(
//                             padding: EdgeInsetsDirectional.fromSTEB(5, 0, 0, 0),
//                             child: Row(
//                               mainAxisSize: MainAxisSize.max,
//                               mainAxisAlignment: MainAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   'Recent Invoices',
//                                   style: FlutterFlowTheme.of(context)
//                                       .titleMedium
//                                       .override(
//                                     fontFamily: FlutterFlowTheme.of(context)
//                                         .titleMediumFamily,
//                                     color: FlutterFlowTheme.of(context)
//                                         .richTealBlue,
//                                     fontSize: 24,
//                                     letterSpacing: 0.0,
//                                     fontWeight: FontWeight.w800,
//                                     useGoogleFonts:
//                                     !FlutterFlowTheme.of(context)
//                                         .titleMediumIsCustom,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           Container(
//                             width: double.infinity,
//                             decoration: BoxDecoration(
//                               color: FlutterFlowTheme.of(context)
//                                   .secondaryBackground,
//                               boxShadow: [
//                                 BoxShadow(
//                                   blurRadius: 6,
//                                   color: Color(0x33000000),
//                                   offset: Offset(
//                                     0,
//                                     2,
//                                   ),
//                                 )
//                               ],
//                               borderRadius: BorderRadius.circular(8),
//                               border: Border.all(
//                                 color: FlutterFlowTheme.of(context).alternate,
//                                 width: 1,
//                               ),
//                             ),
//                             child: Padding(
//                               padding: EdgeInsetsDirectional.fromSTEB(
//                                   16, 16, 16, 16),
//                               child: Column(
//                                 mainAxisSize: MainAxisSize.min,
//                                 children: [
//                                   Padding(
//                                     padding: EdgeInsetsDirectional.fromSTEB(
//                                         12, 0, 12, 0),
//                                     child: Row(
//                                       mainAxisSize: MainAxisSize.max,
//                                       mainAxisAlignment:
//                                       MainAxisAlignment.spaceBetween,
//                                       children: [
//                                         Text(
//                                           '#INV-2024-001',
//                                           style: FlutterFlowTheme.of(context)
//                                               .bodyMedium
//                                               .override(
//                                             fontFamily:
//                                             FlutterFlowTheme.of(context)
//                                                 .bodyMediumFamily,
//                                             color:
//                                             FlutterFlowTheme.of(context)
//                                                 .richDimmBlue,
//                                             letterSpacing: 0.0,
//                                             fontWeight: FontWeight.w600,
//                                             useGoogleFonts:
//                                             !FlutterFlowTheme.of(
//                                                 context)
//                                                 .bodyMediumIsCustom,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding:
//                                           EdgeInsetsDirectional.fromSTEB(
//                                               4, 8, 4, 8),
//                                           child: Container(
//                                             decoration: BoxDecoration(
//                                               color:
//                                               FlutterFlowTheme.of(context)
//                                                   .vibrantGreen,
//                                               borderRadius:
//                                               BorderRadius.circular(12),
//                                             ),
//                                             child: Padding(
//                                               padding: EdgeInsets.all(8),
//                                               child: Text(
//                                                 'PAID',
//                                                 style: FlutterFlowTheme.of(
//                                                     context)
//                                                     .labelSmall
//                                                     .override(
//                                                   fontFamily:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .labelSmallFamily,
//                                                   color:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .culturedWhite1,
//                                                   letterSpacing: 0.0,
//                                                   useGoogleFonts:
//                                                   !FlutterFlowTheme.of(
//                                                       context)
//                                                       .labelSmallIsCustom,
//                                                 ),
//                                               ),
//                                             ),
//                                           ),
//                                         ),
//                                       ].divide(SizedBox(width: 8)),
//                                     ),
//                                   ),
//                                   Padding(
//                                     padding: EdgeInsetsDirectional.fromSTEB(
//                                         12, 0, 12, 0),
//                                     child: Row(
//                                       mainAxisSize: MainAxisSize.max,
//                                       mainAxisAlignment:
//                                       MainAxisAlignment.spaceBetween,
//                                       children: [
//                                         Expanded(
//                                           child: Column(
//                                             mainAxisSize: MainAxisSize.min,
//                                             crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                             children: [
//                                               Text(
//                                                 'Customer Name',
//                                                 style: FlutterFlowTheme.of(
//                                                     context)
//                                                     .bodyLarge
//                                                     .override(
//                                                   fontFamily:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .bodyLargeFamily,
//                                                   color:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .richDimmBlue,
//                                                   letterSpacing: 0.0,
//                                                   fontWeight:
//                                                   FontWeight.bold,
//                                                   useGoogleFonts:
//                                                   !FlutterFlowTheme.of(
//                                                       context)
//                                                       .bodyLargeIsCustom,
//                                                 ),
//                                               ),
//                                               Text(
//                                                 'Car Type: xxx',
//                                                 style: FlutterFlowTheme.of(
//                                                     context)
//                                                     .labelMedium
//                                                     .override(
//                                                   fontFamily:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .labelMediumFamily,
//                                                   color:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .mediumGrey,
//                                                   fontSize: 14,
//                                                   letterSpacing: 0.0,
//                                                   useGoogleFonts:
//                                                   !FlutterFlowTheme.of(
//                                                       context)
//                                                       .labelMediumIsCustom,
//                                                 ),
//                                               ),
//                                               Text(
//                                                 'Plate: ABC-123',
//                                                 style: FlutterFlowTheme.of(
//                                                     context)
//                                                     .labelMedium
//                                                     .override(
//                                                   fontFamily:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .labelMediumFamily,
//                                                   color:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .mediumGrey,
//                                                   fontSize: 14,
//                                                   letterSpacing: 0.0,
//                                                   useGoogleFonts:
//                                                   !FlutterFlowTheme.of(
//                                                       context)
//                                                       .labelMediumIsCustom,
//                                                 ),
//                                               ),
//                                             ].divide(SizedBox(height: 4)),
//                                           ),
//                                         ),
//                                         Column(
//                                           mainAxisSize: MainAxisSize.min,
//                                           crossAxisAlignment:
//                                           CrossAxisAlignment.end,
//                                           children: [
//                                             Text(
//                                               'RM 1,250.00',
//                                               style: FlutterFlowTheme.of(
//                                                   context)
//                                                   .titleMedium
//                                                   .override(
//                                                 fontFamily:
//                                                 FlutterFlowTheme.of(
//                                                     context)
//                                                     .titleMediumFamily,
//                                                 color: FlutterFlowTheme.of(
//                                                     context)
//                                                     .richDimmBlue,
//                                                 letterSpacing: 0.0,
//                                                 useGoogleFonts:
//                                                 !FlutterFlowTheme.of(
//                                                     context)
//                                                     .titleMediumIsCustom,
//                                               ),
//                                             ),
//                                             Text(
//                                               'Dec 15, 2024',
//                                               style: FlutterFlowTheme.of(
//                                                   context)
//                                                   .labelMedium
//                                                   .override(
//                                                 fontFamily:
//                                                 FlutterFlowTheme.of(
//                                                     context)
//                                                     .labelMediumFamily,
//                                                 color: FlutterFlowTheme.of(
//                                                     context)
//                                                     .mediumGrey,
//                                                 fontSize: 14,
//                                                 letterSpacing: 0.0,
//                                                 useGoogleFonts:
//                                                 !FlutterFlowTheme.of(
//                                                     context)
//                                                     .labelMediumIsCustom,
//                                               ),
//                                             ),
//                                           ].divide(SizedBox(height: 4)),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                           Container(
//                             width: double.infinity,
//                             decoration: BoxDecoration(
//                               color: FlutterFlowTheme.of(context)
//                                   .secondaryBackground,
//                               boxShadow: [
//                                 BoxShadow(
//                                   blurRadius: 6,
//                                   color: Color(0x33000000),
//                                   offset: Offset(
//                                     0,
//                                     2,
//                                   ),
//                                 )
//                               ],
//                               borderRadius: BorderRadius.circular(8),
//                               border: Border.all(
//                                 color: FlutterFlowTheme.of(context).alternate,
//                                 width: 1,
//                               ),
//                             ),
//                             child: Padding(
//                               padding: EdgeInsetsDirectional.fromSTEB(
//                                   16, 16, 16, 16),
//                               child: Column(
//                                 mainAxisSize: MainAxisSize.min,
//                                 children: [
//                                   Padding(
//                                     padding: EdgeInsetsDirectional.fromSTEB(
//                                         12, 0, 12, 0),
//                                     child: Row(
//                                       mainAxisSize: MainAxisSize.max,
//                                       mainAxisAlignment:
//                                       MainAxisAlignment.spaceBetween,
//                                       children: [
//                                         Text(
//                                           '#INV-2024-002',
//                                           style: FlutterFlowTheme.of(context)
//                                               .bodyMedium
//                                               .override(
//                                             fontFamily:
//                                             FlutterFlowTheme.of(context)
//                                                 .bodyMediumFamily,
//                                             color:
//                                             FlutterFlowTheme.of(context)
//                                                 .richDimmBlue,
//                                             letterSpacing: 0.0,
//                                             fontWeight: FontWeight.w600,
//                                             useGoogleFonts:
//                                             !FlutterFlowTheme.of(
//                                                 context)
//                                                 .bodyMediumIsCustom,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding:
//                                           EdgeInsetsDirectional.fromSTEB(
//                                               4, 8, 4, 8),
//                                           child: Container(
//                                             decoration: BoxDecoration(
//                                               color:
//                                               FlutterFlowTheme.of(context)
//                                                   .vibrantRed,
//                                               borderRadius:
//                                               BorderRadius.circular(12),
//                                             ),
//                                             child: Padding(
//                                               padding: EdgeInsets.all(8),
//                                               child: Text(
//                                                 'OVERDUE',
//                                                 style: FlutterFlowTheme.of(
//                                                     context)
//                                                     .labelSmall
//                                                     .override(
//                                                   fontFamily:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .labelSmallFamily,
//                                                   color:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .culturedWhite1,
//                                                   letterSpacing: 0.0,
//                                                   useGoogleFonts:
//                                                   !FlutterFlowTheme.of(
//                                                       context)
//                                                       .labelSmallIsCustom,
//                                                 ),
//                                               ),
//                                             ),
//                                           ),
//                                         ),
//                                       ].divide(SizedBox(width: 8)),
//                                     ),
//                                   ),
//                                   Padding(
//                                     padding: EdgeInsetsDirectional.fromSTEB(
//                                         12, 0, 12, 0),
//                                     child: Row(
//                                       mainAxisSize: MainAxisSize.max,
//                                       mainAxisAlignment:
//                                       MainAxisAlignment.spaceBetween,
//                                       children: [
//                                         Expanded(
//                                           child: Column(
//                                             mainAxisSize: MainAxisSize.min,
//                                             crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                             children: [
//                                               Text(
//                                                 'Customer Name',
//                                                 style: FlutterFlowTheme.of(
//                                                     context)
//                                                     .bodyLarge
//                                                     .override(
//                                                   fontFamily:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .bodyLargeFamily,
//                                                   color:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .richDimmBlue,
//                                                   letterSpacing: 0.0,
//                                                   fontWeight:
//                                                   FontWeight.bold,
//                                                   useGoogleFonts:
//                                                   !FlutterFlowTheme.of(
//                                                       context)
//                                                       .bodyLargeIsCustom,
//                                                 ),
//                                               ),
//                                               Text(
//                                                 'Car Type: xxx',
//                                                 style: FlutterFlowTheme.of(
//                                                     context)
//                                                     .labelMedium
//                                                     .override(
//                                                   fontFamily:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .labelMediumFamily,
//                                                   color:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .mediumGrey,
//                                                   fontSize: 14,
//                                                   letterSpacing: 0.0,
//                                                   useGoogleFonts:
//                                                   !FlutterFlowTheme.of(
//                                                       context)
//                                                       .labelMediumIsCustom,
//                                                 ),
//                                               ),
//                                               Text(
//                                                 'Plate: XYZ-789',
//                                                 style: FlutterFlowTheme.of(
//                                                     context)
//                                                     .labelMedium
//                                                     .override(
//                                                   fontFamily:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .labelMediumFamily,
//                                                   color:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .mediumGrey,
//                                                   fontSize: 14,
//                                                   letterSpacing: 0.0,
//                                                   useGoogleFonts:
//                                                   !FlutterFlowTheme.of(
//                                                       context)
//                                                       .labelMediumIsCustom,
//                                                 ),
//                                               ),
//                                             ].divide(SizedBox(height: 4)),
//                                           ),
//                                         ),
//                                         Column(
//                                           mainAxisSize: MainAxisSize.min,
//                                           crossAxisAlignment:
//                                           CrossAxisAlignment.end,
//                                           children: [
//                                             Text(
//                                               'RM 875.50',
//                                               style: FlutterFlowTheme.of(
//                                                   context)
//                                                   .titleMedium
//                                                   .override(
//                                                 fontFamily:
//                                                 FlutterFlowTheme.of(
//                                                     context)
//                                                     .titleMediumFamily,
//                                                 color: FlutterFlowTheme.of(
//                                                     context)
//                                                     .richDimmBlue,
//                                                 letterSpacing: 0.0,
//                                                 useGoogleFonts:
//                                                 !FlutterFlowTheme.of(
//                                                     context)
//                                                     .titleMediumIsCustom,
//                                               ),
//                                             ),
//                                             Text(
//                                               'Dec 10, 2024',
//                                               style: FlutterFlowTheme.of(
//                                                   context)
//                                                   .labelMedium
//                                                   .override(
//                                                 fontFamily:
//                                                 FlutterFlowTheme.of(
//                                                     context)
//                                                     .labelMediumFamily,
//                                                 color: FlutterFlowTheme.of(
//                                                     context)
//                                                     .mediumGrey,
//                                                 fontSize: 14,
//                                                 letterSpacing: 0.0,
//                                                 useGoogleFonts:
//                                                 !FlutterFlowTheme.of(
//                                                     context)
//                                                     .labelMediumIsCustom,
//                                               ),
//                                             ),
//                                           ].divide(SizedBox(height: 4)),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                           Container(
//                             width: double.infinity,
//                             decoration: BoxDecoration(
//                               color: FlutterFlowTheme.of(context)
//                                   .secondaryBackground,
//                               boxShadow: [
//                                 BoxShadow(
//                                   blurRadius: 6,
//                                   color: Color(0x33000000),
//                                   offset: Offset(
//                                     0,
//                                     2,
//                                   ),
//                                 )
//                               ],
//                               borderRadius: BorderRadius.circular(8),
//                               border: Border.all(
//                                 color: FlutterFlowTheme.of(context).alternate,
//                                 width: 1,
//                               ),
//                             ),
//                             child: Padding(
//                               padding: EdgeInsetsDirectional.fromSTEB(
//                                   16, 16, 16, 16),
//                               child: Column(
//                                 mainAxisSize: MainAxisSize.min,
//                                 children: [
//                                   Padding(
//                                     padding: EdgeInsetsDirectional.fromSTEB(
//                                         12, 0, 12, 0),
//                                     child: Row(
//                                       mainAxisSize: MainAxisSize.max,
//                                       mainAxisAlignment:
//                                       MainAxisAlignment.spaceBetween,
//                                       children: [
//                                         Text(
//                                           '#INV-2024-003',
//                                           style: FlutterFlowTheme.of(context)
//                                               .bodyMedium
//                                               .override(
//                                             fontFamily:
//                                             FlutterFlowTheme.of(context)
//                                                 .bodyMediumFamily,
//                                             color:
//                                             FlutterFlowTheme.of(context)
//                                                 .richDimmBlue,
//                                             letterSpacing: 0.0,
//                                             fontWeight: FontWeight.w600,
//                                             useGoogleFonts:
//                                             !FlutterFlowTheme.of(
//                                                 context)
//                                                 .bodyMediumIsCustom,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding:
//                                           EdgeInsetsDirectional.fromSTEB(
//                                               4, 8, 4, 8),
//                                           child: Container(
//                                             decoration: BoxDecoration(
//                                               color:
//                                               FlutterFlowTheme.of(context)
//                                                   .vibrantGreen,
//                                               borderRadius:
//                                               BorderRadius.circular(12),
//                                             ),
//                                             child: Padding(
//                                               padding: EdgeInsets.all(8),
//                                               child: Text(
//                                                 'PAID',
//                                                 style: FlutterFlowTheme.of(
//                                                     context)
//                                                     .labelSmall
//                                                     .override(
//                                                   fontFamily:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .labelSmallFamily,
//                                                   color:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .culturedWhite1,
//                                                   letterSpacing: 0.0,
//                                                   useGoogleFonts:
//                                                   !FlutterFlowTheme.of(
//                                                       context)
//                                                       .labelSmallIsCustom,
//                                                 ),
//                                               ),
//                                             ),
//                                           ),
//                                         ),
//                                       ].divide(SizedBox(width: 8)),
//                                     ),
//                                   ),
//                                   Padding(
//                                     padding: EdgeInsetsDirectional.fromSTEB(
//                                         12, 0, 12, 0),
//                                     child: Row(
//                                       mainAxisSize: MainAxisSize.max,
//                                       mainAxisAlignment:
//                                       MainAxisAlignment.spaceBetween,
//                                       children: [
//                                         Expanded(
//                                           child: Column(
//                                             mainAxisSize: MainAxisSize.min,
//                                             crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                             children: [
//                                               Text(
//                                                 'Customer Name',
//                                                 style: FlutterFlowTheme.of(
//                                                     context)
//                                                     .bodyLarge
//                                                     .override(
//                                                   fontFamily:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .bodyLargeFamily,
//                                                   color:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .richDimmBlue,
//                                                   letterSpacing: 0.0,
//                                                   fontWeight:
//                                                   FontWeight.bold,
//                                                   useGoogleFonts:
//                                                   !FlutterFlowTheme.of(
//                                                       context)
//                                                       .bodyLargeIsCustom,
//                                                 ),
//                                               ),
//                                               Text(
//                                                 'Car Type: xxx',
//                                                 style: FlutterFlowTheme.of(
//                                                     context)
//                                                     .labelMedium
//                                                     .override(
//                                                   fontFamily:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .labelMediumFamily,
//                                                   color:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .mediumGrey,
//                                                   fontSize: 14,
//                                                   letterSpacing: 0.0,
//                                                   useGoogleFonts:
//                                                   !FlutterFlowTheme.of(
//                                                       context)
//                                                       .labelMediumIsCustom,
//                                                 ),
//                                               ),
//                                               Text(
//                                                 'Plate: DEF-456',
//                                                 style: FlutterFlowTheme.of(
//                                                     context)
//                                                     .labelMedium
//                                                     .override(
//                                                   fontFamily:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .labelMediumFamily,
//                                                   color:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .mediumGrey,
//                                                   fontSize: 14,
//                                                   letterSpacing: 0.0,
//                                                   useGoogleFonts:
//                                                   !FlutterFlowTheme.of(
//                                                       context)
//                                                       .labelMediumIsCustom,
//                                                 ),
//                                               ),
//                                             ].divide(SizedBox(height: 4)),
//                                           ),
//                                         ),
//                                         Column(
//                                           mainAxisSize: MainAxisSize.min,
//                                           crossAxisAlignment:
//                                           CrossAxisAlignment.end,
//                                           children: [
//                                             Text(
//                                               'RM 2,100.75',
//                                               style: FlutterFlowTheme.of(
//                                                   context)
//                                                   .titleMedium
//                                                   .override(
//                                                 fontFamily:
//                                                 FlutterFlowTheme.of(
//                                                     context)
//                                                     .titleMediumFamily,
//                                                 color: FlutterFlowTheme.of(
//                                                     context)
//                                                     .richDimmBlue,
//                                                 letterSpacing: 0.0,
//                                                 useGoogleFonts:
//                                                 !FlutterFlowTheme.of(
//                                                     context)
//                                                     .titleMediumIsCustom,
//                                               ),
//                                             ),
//                                             Text(
//                                               'Dec 8, 2024',
//                                               style: FlutterFlowTheme.of(
//                                                   context)
//                                                   .labelMedium
//                                                   .override(
//                                                 fontFamily:
//                                                 FlutterFlowTheme.of(
//                                                     context)
//                                                     .labelMediumFamily,
//                                                 color: FlutterFlowTheme.of(
//                                                     context)
//                                                     .mediumGrey,
//                                                 fontSize: 14,
//                                                 letterSpacing: 0.0,
//                                                 useGoogleFonts:
//                                                 !FlutterFlowTheme.of(
//                                                     context)
//                                                     .labelMediumIsCustom,
//                                               ),
//                                             ),
//                                           ].divide(SizedBox(height: 4)),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                           Container(
//                             width: double.infinity,
//                             decoration: BoxDecoration(
//                               color: FlutterFlowTheme.of(context)
//                                   .secondaryBackground,
//                               boxShadow: [
//                                 BoxShadow(
//                                   blurRadius: 6,
//                                   color: Color(0x33000000),
//                                   offset: Offset(
//                                     0,
//                                     2,
//                                   ),
//                                 )
//                               ],
//                               borderRadius: BorderRadius.circular(8),
//                               border: Border.all(
//                                 color: FlutterFlowTheme.of(context).alternate,
//                                 width: 1,
//                               ),
//                             ),
//                             child: Padding(
//                               padding: EdgeInsetsDirectional.fromSTEB(
//                                   16, 16, 16, 16),
//                               child: Column(
//                                 mainAxisSize: MainAxisSize.min,
//                                 children: [
//                                   Padding(
//                                     padding: EdgeInsetsDirectional.fromSTEB(
//                                         12, 0, 12, 0),
//                                     child: Row(
//                                       mainAxisSize: MainAxisSize.max,
//                                       mainAxisAlignment:
//                                       MainAxisAlignment.spaceBetween,
//                                       children: [
//                                         Text(
//                                           '#INV-2024-004',
//                                           style: FlutterFlowTheme.of(context)
//                                               .bodyMedium
//                                               .override(
//                                             fontFamily:
//                                             FlutterFlowTheme.of(context)
//                                                 .bodyMediumFamily,
//                                             letterSpacing: 0.0,
//                                             fontWeight: FontWeight.w600,
//                                             useGoogleFonts:
//                                             !FlutterFlowTheme.of(
//                                                 context)
//                                                 .bodyMediumIsCustom,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding:
//                                           EdgeInsetsDirectional.fromSTEB(
//                                               4, 8, 4, 8),
//                                           child: Container(
//                                             decoration: BoxDecoration(
//                                               color:
//                                               FlutterFlowTheme.of(context)
//                                                   .vibrantOrange,
//                                               borderRadius:
//                                               BorderRadius.circular(12),
//                                             ),
//                                             child: Padding(
//                                               padding: EdgeInsets.all(8),
//                                               child: Text(
//                                                 'PENDING',
//                                                 style: FlutterFlowTheme.of(
//                                                     context)
//                                                     .labelSmall
//                                                     .override(
//                                                   fontFamily:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .labelSmallFamily,
//                                                   color:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .culturedWhite1,
//                                                   letterSpacing: 0.0,
//                                                   useGoogleFonts:
//                                                   !FlutterFlowTheme.of(
//                                                       context)
//                                                       .labelSmallIsCustom,
//                                                 ),
//                                               ),
//                                             ),
//                                           ),
//                                         ),
//                                       ].divide(SizedBox(width: 8)),
//                                     ),
//                                   ),
//                                   Padding(
//                                     padding: EdgeInsetsDirectional.fromSTEB(
//                                         12, 0, 12, 0),
//                                     child: Row(
//                                       mainAxisSize: MainAxisSize.max,
//                                       mainAxisAlignment:
//                                       MainAxisAlignment.spaceBetween,
//                                       children: [
//                                         Expanded(
//                                           child: Column(
//                                             mainAxisSize: MainAxisSize.min,
//                                             crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                             children: [
//                                               Text(
//                                                 'Customer Name',
//                                                 style:
//                                                 FlutterFlowTheme.of(context)
//                                                     .bodyLarge
//                                                     .override(
//                                                   fontFamily:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .bodyLargeFamily,
//                                                   letterSpacing: 0.0,
//                                                   fontWeight:
//                                                   FontWeight.bold,
//                                                   useGoogleFonts:
//                                                   !FlutterFlowTheme
//                                                       .of(context)
//                                                       .bodyLargeIsCustom,
//                                                 ),
//                                               ),
//                                               Text(
//                                                 'Car Type: xxx',
//                                                 style: FlutterFlowTheme.of(
//                                                     context)
//                                                     .labelMedium
//                                                     .override(
//                                                   fontFamily:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .labelMediumFamily,
//                                                   color:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .secondaryText,
//                                                   fontSize: 14,
//                                                   letterSpacing: 0.0,
//                                                   useGoogleFonts:
//                                                   !FlutterFlowTheme.of(
//                                                       context)
//                                                       .labelMediumIsCustom,
//                                                 ),
//                                               ),
//                                               Text(
//                                                 'Plate: GHI-789',
//                                                 style: FlutterFlowTheme.of(
//                                                     context)
//                                                     .labelMedium
//                                                     .override(
//                                                   fontFamily:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .labelMediumFamily,
//                                                   color:
//                                                   FlutterFlowTheme.of(
//                                                       context)
//                                                       .secondaryText,
//                                                   fontSize: 14,
//                                                   letterSpacing: 0.0,
//                                                   useGoogleFonts:
//                                                   !FlutterFlowTheme.of(
//                                                       context)
//                                                       .labelMediumIsCustom,
//                                                 ),
//                                               ),
//                                             ].divide(SizedBox(height: 4)),
//                                           ),
//                                         ),
//                                         Column(
//                                           mainAxisSize: MainAxisSize.min,
//                                           crossAxisAlignment:
//                                           CrossAxisAlignment.end,
//                                           children: [
//                                             Text(
//                                               'RM 650.25',
//                                               style:
//                                               FlutterFlowTheme.of(context)
//                                                   .titleMedium
//                                                   .override(
//                                                 fontFamily:
//                                                 FlutterFlowTheme.of(
//                                                     context)
//                                                     .titleMediumFamily,
//                                                 letterSpacing: 0.0,
//                                                 useGoogleFonts:
//                                                 !FlutterFlowTheme
//                                                     .of(context)
//                                                     .titleMediumIsCustom,
//                                               ),
//                                             ),
//                                             Text(
//                                               'Dec 5, 2024',
//                                               style: FlutterFlowTheme.of(
//                                                   context)
//                                                   .labelMedium
//                                                   .override(
//                                                 fontFamily:
//                                                 FlutterFlowTheme.of(
//                                                     context)
//                                                     .labelMediumFamily,
//                                                 color: FlutterFlowTheme.of(
//                                                     context)
//                                                     .secondaryText,
//                                                 fontSize: 14,
//                                                 letterSpacing: 0.0,
//                                                 useGoogleFonts:
//                                                 !FlutterFlowTheme.of(
//                                                     context)
//                                                     .labelMediumIsCustom,
//                                               ),
//                                             ),
//                                           ].divide(SizedBox(height: 4)),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ].divide(SizedBox(height: 8)),
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
