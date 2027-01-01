import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/reading_plans_data.dart';
import '../models/reading_plan.dart';
import 'app_data.dart';

class ReadingPlanService {
  static const String _activePlanKey = 'active_reading_plan_id';
  static const String _customPlansKey = 'custom_reading_plans_json';
  static String _activePlanId = 'nt_90_days';
  static List<ReadingPlan> _customPlans = [];

  static final ValueNotifier<String> activePlanNotifier =
      ValueNotifier<String>(_activePlanId);

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _loadCustomPlans(prefs);
    _activePlanId = prefs.getString(_activePlanKey) ?? 'nt_90_days';
    activePlanNotifier.value = _activePlanId;
  }

  static void _loadCustomPlans(SharedPreferences prefs) {
    final raw = prefs.getString(_customPlansKey);
    if (raw == null || raw.isEmpty) {
      _customPlans = [];
      return;
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      _customPlans = decoded
          .map((e) =>
              ReadingPlan.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      _customPlans = [];
    }
  }

  static Future<void> _saveCustomPlans(SharedPreferences prefs) async {
    final encoded = jsonEncode(_customPlans.map((p) => p.toJson()).toList());
    await prefs.setString(_customPlansKey, encoded);
  }

  static List<ReadingPlan> getCustomPlans() =>
      List<ReadingPlan>.unmodifiable(_customPlans);

  static List<ReadingPlan> getAllPlans() =>
      [..._customPlans, ...ReadingPlansData.allPlans];

  static ReadingPlan? getPlanById(String id) {
    for (final plan in _customPlans) {
      if (plan.id == id) return plan;
    }
    return ReadingPlansData.getPlanById(id);
  }

  static ReadingPlan getActivePlan() {
    return getPlanById(_activePlanId) ?? ReadingPlansData.defaultPlan;
  }

  static Future<void> setActivePlan(String planId) async {
    _activePlanId = planId;
    activePlanNotifier.value = planId;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activePlanKey, planId);
  }

  static Future<void> addCustomPlan(ReadingPlan plan) async {
    _customPlans.insert(0, plan);
    final prefs = await SharedPreferences.getInstance();
    await _saveCustomPlans(prefs);
    await setActivePlan(plan.id);
  }

  static Future<void> deleteCustomPlan(String planId) async {
    _customPlans.removeWhere((p) => p.id == planId);
    final prefs = await SharedPreferences.getInstance();
    await _saveCustomPlans(prefs);
    if (_activePlanId == planId) {
      final fallbackId = _customPlans.isNotEmpty
          ? _customPlans.first.id
          : ReadingPlansData.defaultPlan.id;
      await setActivePlan(fallbackId);
    }
  }

  static bool isReadingCompleted(PlanReading reading) {
    return AppData.isCompleted(reading.book, reading.chapter);
  }

  static bool isDayCompleted(ReadingPlan plan, PlanDay day) {
    if (day.readings.isEmpty) return true;
    for (final r in day.readings) {
      if (!isReadingCompleted(r)) return false;
    }
    return true;
  }

  static int getCompletedDaysCount(ReadingPlan plan) {
    int count = 0;
    for (final day in plan.days) {
      if (isDayCompleted(plan, day)) {
        count++;
      }
    }
    return count;
  }

  static double getProgressFraction(ReadingPlan plan) {
    if (plan.totalDays == 0) return 0;
    return (getCompletedDaysCount(plan) / plan.totalDays).clamp(0.0, 1.0);
  }

  static PlanDay getCurrentDay(ReadingPlan plan) {
    for (final day in plan.days) {
      if (!isDayCompleted(plan, day)) {
        return day;
      }
    }
    return plan.days.last;
  }

  static PlanReading? getNextUnreadReading(PlanDay day) {
    for (final r in day.readings) {
      if (!isReadingCompleted(r)) {
        return r;
      }
    }
    return day.readings.isNotEmpty ? day.readings.first : null;
  }
}

