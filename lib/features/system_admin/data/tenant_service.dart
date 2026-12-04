// lib/services/tenant_service.dart

import 'dart:convert';
import 'package:amde_haymanot_abalat_guday/core/network/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:developer' as developer;

class TenantSummary {
  final String id;
  final String name;
  TenantSummary({required this.id, required this.name});
}

class TenantService {
  static const String _cachedTenantsKey = 'cached_tenants_list';

  static final List<TenantSummary> _fallbackTenants = [
    TenantSummary(
      id: '4871fe3c-d948-4c6a-8bf0-42d56026be21',
      name: 'ዓምደ ሃይማኖት (Amde Haymanot)',
    ),
    TenantSummary(
      id: '2b52028d-4d93-4858-bcc9-e46e7d87dcb6',
      name: 'ፈለገ ያሬድ (Felege Yared)',
    ),
  ];

  /// Fetches the public list of all registered schools from your Node.js backend.
  /// Hardened with local cache and resilient offline fallback.
  static Future<List<TenantSummary>> getTenants() async {
    try {
      final response = await ApiService.get('/tenants');

      if (response.statusCode == 200) {
        final body = response.body.trim();
        // Guard against Cloudflare bot challenge HTML responses
        if (body.startsWith('<')) {
          developer.log('API returned HTML challenge instead of JSON', name: 'TenantService');
          return await _getCachedOrFallbackTenants();
        }

        final dynamic decoded = json.decode(body);
        if (decoded is List && decoded.isNotEmpty) {
          final tenants = decoded
              .map((tenant) => TenantSummary(
                    id: tenant['id'].toString(),
                    name: tenant['name'].toString(),
                  ))
              .toSet()
              .toList();

          // Save to local cache for resilient offline experience
          _cacheTenants(body);
          return tenants;
        }
      }

      return await _getCachedOrFallbackTenants();
    } catch (e, stackTrace) {
      developer.log(
        'Warning: Network fetch failed in TenantService.getTenants(), using resilient fallback',
        name: 'TenantService',
        error: e,
        stackTrace: stackTrace,
      );
      return await _getCachedOrFallbackTenants();
    }
  }

  static Future<List<TenantSummary>> _getCachedOrFallbackTenants() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedJson = prefs.getString(_cachedTenantsKey);
      if (cachedJson != null && cachedJson.isNotEmpty) {
        final dynamic decoded = json.decode(cachedJson);
        if (decoded is List && decoded.isNotEmpty) {
          return decoded
              .map((tenant) => TenantSummary(
                    id: tenant['id'].toString(),
                    name: tenant['name'].toString(),
                  ))
              .toList();
        }
      }
    } catch (_) {
      // Fall through to default tenants
    }
    return _fallbackTenants;
  }

  static Future<void> _cacheTenants(String rawJson) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cachedTenantsKey, rawJson);
    } catch (_) {}
  }

  /// Creates a new school. Requires admin privileges on the backend.
  static Future<Map<String, dynamic>> createTenant({
    required String name,
    String? logoUrl,
    String? primaryColor,
    String? accentColor,
  }) async {
    try {
      final response = await ApiService.post('/tenants', {
        'name': name,
        'logoUrl': logoUrl,
        'primaryColor': primaryColor,
        'accentColor': accentColor,
      });

      if (response.statusCode == 201) {
        return {
          'success': true,
          'data': json.decode(response.body),
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to create tenant: ${response.body}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }
}
