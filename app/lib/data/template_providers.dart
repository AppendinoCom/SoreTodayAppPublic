import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/templates/plan_templates.dart';

/// Where the starter routines and programs are bundled.
const planTemplatesAsset = 'assets/templates/plans.json';

/// The starter routines and programs that come with the app. The provider
/// keeps what it read, so the bundle does not have to keep the text too.
final planTemplatesProvider = FutureProvider<PlanTemplates>(
  (ref) async => PlanTemplates.fromJson(
    jsonDecode(await rootBundle.loadString(planTemplatesAsset, cache: false))
        as Map<String, Object?>,
  ),
);
