import 'dart:convert';
import 'package:amde_haymanot_abalat_guday/core/network/api_service.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Service for Wusite Denib Custom Governance, 2-Level Delegated Promotions,
/// Unified Approvals/Voting, Soft-Delete Trash (መጣያ), and In-App/FCM Notifications.
class GovernanceService {
  static Future<Map<String, dynamic>> _handle(
      Future<http.Response> future) async {
    try {
      final res = await future;
      final decoded = json.decode(res.body);
      if (decoded is Map<String, dynamic>) return decoded;
      return {'success': res.statusCode >= 200 && res.statusCode < 300, 'data': decoded};
    } catch (e) {
      debugPrint('[GovernanceService] Error: $e');
      return {'success': false, 'message': 'ከሰርቨር ጋር መገናኘት አልተቻለም።'};
    }
  }

  // --- Governance Structure & 2-Level Promotions ---
  static Future<Map<String, dynamic>> getStructure() =>
      _handle(ApiService.get('/governance/structure'));

  static Future<Map<String, dynamic>> applyWusiteDenibPreset() =>
      _handle(ApiService.post('/governance/preset/apply', {}));

  static Future<Map<String, dynamic>> createDepartment({
    required String nameAm,
    String? articleRef,
    List<String>? defaultModules,
  }) =>
      _handle(ApiService.post('/governance/departments', {
        'name_am': nameAm,
        if (articleRef != null) 'article_ref': articleRef,
        if (defaultModules != null) 'default_modules': defaultModules,
      }));

  static Future<Map<String, dynamic>> createSubDepartment({
    required int departmentId,
    required String nameAm,
  }) =>
      _handle(ApiService.post('/governance/departments/$departmentId/sub-departments', {
        'name_am': nameAm,
      }));

  static Future<Map<String, dynamic>> promoteMember({
    required String userId,
    required String officeRole,
    int? departmentId,
    int? subDepartmentId,
    String? assignedStageGroup,
    List<String>? grantedModules,
  }) =>
      _handle(ApiService.post('/governance/promote', {
        'user_id': userId,
        'office_role': officeRole,
        if (departmentId != null) 'department_id': departmentId,
        if (subDepartmentId != null) 'sub_department_id': subDepartmentId,
        if (assignedStageGroup != null) 'assigned_stage_group': assignedStageGroup,
        if (grantedModules != null) 'granted_modules': grantedModules,
      }));

  static Future<Map<String, dynamic>> revokeAssignment(int assignmentId) =>
      _handle(ApiService.delete('/governance/assignments/$assignmentId'));

  // --- Unified Approvals & Majority Voting ---
  static Future<Map<String, dynamic>> listApprovals({
    String? status,
    String? requestType,
  }) {
    final params = <String>[];
    if (status != null && status.isNotEmpty) params.add('status=$status');
    if (requestType != null && requestType.isNotEmpty) {
      params.add('request_type=$requestType');
    }
    final query = params.isEmpty ? '' : '?${params.join('&')}';
    return _handle(ApiService.get('/approvals$query'));
  }

  static Future<Map<String, dynamic>> createApprovalRequest({
    required String requestType,
    required String title,
    String? description,
    String? targetEntityType,
    String? targetEntityId,
    Map<String, dynamic>? payload,
  }) =>
      _handle(ApiService.post('/approvals', {
        'request_type': requestType,
        'title': title,
        if (description != null) 'description': description,
        if (targetEntityType != null) 'target_entity_type': targetEntityType,
        if (targetEntityId != null) 'target_entity_id': targetEntityId,
        'payload': payload ?? {},
      }));

  static Future<Map<String, dynamic>> voteOnApproval({
    required int requestId,
    required String decision, // APPROVE, REJECT, RETURN
    String? comment,
  }) =>
      _handle(ApiService.post('/approvals/$requestId/vote', {
        'decision': decision,
        if (comment != null && comment.trim().isNotEmpty) 'comment': comment.trim(),
      }));

  static Future<Map<String, dynamic>> cancelDelegation(int delegationId) =>
      _handle(ApiService.post('/approvals/delegations/$delegationId/cancel', {}));

  // --- Soft-Delete Trash (መጣያ) ---
  static Future<Map<String, dynamic>> listTrash() =>
      _handle(ApiService.get('/trash'));

  static Future<Map<String, dynamic>> restoreTrashItem({
    required String entityType,
    required String id,
  }) =>
      _handle(ApiService.post('/trash/restore', {
        'entity_type': entityType,
        'id': id,
      }));

  // --- Notifications & FCM Device Token ---
  static Future<Map<String, dynamic>> getNotifications() =>
      _handle(ApiService.get('/notifications'));

  static Future<Map<String, dynamic>> markNotificationRead(int id) =>
      _handle(ApiService.put('/notifications/$id/read', {}));

  static Future<Map<String, dynamic>> markAllNotificationsRead() =>
      _handle(ApiService.put('/notifications/read-all', {}));

  static Future<Map<String, dynamic>> registerFcmToken({
    required String fcmToken,
    String platform = 'android',
  }) =>
      _handle(ApiService.post('/notifications/device-token', {
        'fcm_token': fcmToken,
        'platform': platform,
      }));
}
