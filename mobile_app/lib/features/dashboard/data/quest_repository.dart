import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mobile_app/config/api_config.dart';
import 'package:mobile_app/features/dashboard/domain/quest_model.dart';
import 'package:mobile_app/features/dashboard/domain/user_model.dart';
import 'package:mobile_app/features/dashboard/domain/inventory_item_model.dart';

final questRepositoryProvider = Provider<QuestRepository>((ref) {
  return QuestRepository();
});

// --- MODELO DEL RANKING (El que ya teníamos) ---
// --- REEMPLACE LA CLASE ClanAlly POR ESTA ---
class ClanAlly {
  final int id; // NUEVO CAMPO
  final int rank; final String name; final int level; final int currentXp; final String archetype; final bool isMe; final String role;
  
  ClanAlly({required this.id, required this.rank, required this.name, required this.level, required this.currentXp, required this.archetype, required this.isMe, required this.role});
  
  factory ClanAlly.fromJson(Map<String, dynamic> json) {
    return ClanAlly(
      id: json['id'] ?? 0,
      rank: json['rank'] ?? 0, 
      name: json['name'] ?? 'Desconocido', 
      level: json['level'] ?? 1,
      currentXp: json['current_xp'] ?? 0, 
      archetype: json['archetype'] ?? 'WARRIOR', 
      isMe: json['is_me'] ?? false,
      role: json['role'] ?? 'VASALLO', // Extraemos el rol
    );
  }
}

// --- NUEVO: MODELO DE INFORMACIÓN DE CLANES ---// --- NUEVO: MODELO DE INFORMACIÓN DE CLANES ---
class ClanInfo {
  final int id; final String name; final String description; final int level; final int goldPool; final int bossHp; final int bossMaxHp; final int memberCount;
  final bool buffXpActive;   // NUEVO
  final bool buffGoldActive; // NUEVO

  ClanInfo({required this.id, required this.name, required this.description, required this.level, required this.goldPool, required this.bossHp, required this.bossMaxHp, required this.memberCount, this.buffXpActive = false, this.buffGoldActive = false});
  
  factory ClanInfo.fromJson(Map<String, dynamic> json) {
    return ClanInfo(
      id: json['id'], name: json['name'], description: json['description'], level: json['level'],
      goldPool: json['gold_pool'], bossHp: json['boss_hp'], bossMaxHp: json['boss_max_hp'], memberCount: json['member_count'],
      buffXpActive: json['buff_xp_active'] ?? false,     // <-- Conectado al backend
      buffGoldActive: json['buff_gold_active'] ?? false, // <-- Conectado al backend
    );
  }
}

class QuestRepository {
  final Dio _dio = Dio();

  Future<UserStats> fetchUserStats() async {
    try {
      final response = await _dio.get('${ApiConfig.baseUrl}/user');
      return UserStats.fromJson(response.data);
    } catch (e) { rethrow; }
  }

  Future<List<Quest>> fetchQuests() async {
    try {
      final response = await _dio.get('${ApiConfig.baseUrl}/quests');
      final List<dynamic> data = response.data;
      return data.map((json) => Quest(
        id: json['id'].toString(), title: json['title'], difficulty: _parseDifficulty(json['difficulty']),
        isCompleted: json['completed'] ?? false, type: json['quest_type'] == 'HABIT' ? QuestType.habit : QuestType.quest,
        isArchived: json['is_archived'] ?? false, streak: json['streak'] ?? 0, attributeTarget: json['attribute_target'] ?? 'INT', 
      )).toList();
    } catch (e) { return []; }
  }

  Future<void> toggleQuest(String id) async {
    try { await _dio.put('${ApiConfig.baseUrl}/quests/$id/toggle'); } catch (e) { rethrow; }
  }

  Future<void> createQuest(String title, QuestDifficulty difficulty, int xp, QuestType type, String attributeTarget) async {
    try {
      String diffText = difficulty == QuestDifficulty.hard ? 'HARD' : (difficulty == QuestDifficulty.medium ? 'MEDIUM' : 'EASY');
      String typeText = type == QuestType.habit ? 'HABIT' : 'QUEST';
      await _dio.post('${ApiConfig.baseUrl}/quests', data: {"title": title, "difficulty": diffText, "xp": xp, "quest_type": typeText, "attribute_target": attributeTarget});
    } catch (e) { rethrow; }
  }

  Future<void> deleteQuest(String id) async {
    try { await _dio.delete('${ApiConfig.baseUrl}/quests/$id'); } catch (e) { rethrow; }
  }

  Future<List<InventoryItem>> fetchInventory() async {
    try {
      final response = await _dio.get('${ApiConfig.baseUrl}/inventory');
      final List<dynamic> data = response.data;
      return data.map((json) => InventoryItem.fromJson(json)).toList();
    } catch (e) { return []; }
  }

  Future<InventoryItem> openChest() async {
    try {
      final response = await _dio.post('${ApiConfig.baseUrl}/chests/open');
      return InventoryItem.fromJson(response.data['item']);
    } catch (e) { rethrow; }
  }

  Future<void> takeDamage() async {
    try { await _dio.post('${ApiConfig.baseUrl}/user/damage?amount=15'); } catch (e) { rethrow; }
  }

  Future<List<ClanAlly>> fetchLeaderboard() async {
    try {
      final response = await _dio.get('${ApiConfig.baseUrl}/clan/leaderboard');
      final List<dynamic> data = response.data;
      return data.map((json) => ClanAlly.fromJson(json)).toList();
    } catch (e) { return []; }
  }

  Future<List<ShopItem>> fetchShopItems() async {
    try {
      final response = await _dio.get('${ApiConfig.baseUrl}/shop');
      final List<dynamic> data = response.data;
      return data.map((json) => ShopItem.fromJson(json)).toList();
    } catch (e) { return []; }
  }

  Future<String> buyItem(String itemId) async {
    try {
      final response = await _dio.post('${ApiConfig.baseUrl}/shop/buy/$itemId');
      return response.data['message'];
    } on DioException catch (e) { throw Exception(e.response?.data['detail'] ?? 'Error de conexión'); }
  }

  Future<void> changeArchetype(String archetype) async {
    try { await _dio.put('${ApiConfig.baseUrl}/user/archetype', data: {"archetype": archetype}); } catch (e) { rethrow; }
  }

  Future<void> toggleEquipItem(int itemId) async {
    try {
      await _dio.put('${ApiConfig.baseUrl}/inventory/$itemId/equip');
    } on DioException catch (e) { throw Exception(e.response?.data['detail'] ?? 'Error de compatibilidad'); }
  }

  // ==========================================
  // --- NUEVOS ENDPOINTS DE GREMIOS ---
  // ==========================================

  // 14. VER TODOS LOS CLANES DISPONIBLES
  Future<List<ClanInfo>> fetchAllClans() async {
    try {
      final response = await _dio.get('${ApiConfig.baseUrl}/clans');
      final List<dynamic> data = response.data;
      return data.map((json) => ClanInfo.fromJson(json)).toList();
    } catch (e) { throw Exception('Error al cargar los gremios'); }
  }

  // 15. FUNDAR UN NUEVO CLAN
  Future<String> createClan(String name, String description) async {
    try {
      final response = await _dio.post('${ApiConfig.baseUrl}/clans/create', data: {"name": name, "description": description});
      return response.data['message'];
    } on DioException catch (e) { throw Exception(e.response?.data['detail'] ?? 'Error al fundar clan'); }
  }

  // 16. UNIRSE A UN CLAN
  Future<String> joinClan(int clanId) async {
    try {
      final response = await _dio.post('${ApiConfig.baseUrl}/clans/$clanId/join');
      return response.data['message'];
    } on DioException catch (e) { throw Exception(e.response?.data['detail'] ?? 'Error al unirse'); }
  }

  // 17. ABANDONAR EL CLAN ACTUAL
  Future<String> leaveClan() async {
    try {
      final response = await _dio.post('${ApiConfig.baseUrl}/clans/leave');
      return response.data['message'];
    } on DioException catch (e) { throw Exception(e.response?.data['detail'] ?? 'Error al abandonar'); }
  }

  QuestDifficulty _parseDifficulty(String difficulty) {
    switch (difficulty.toUpperCase()) {
      case 'HARD': return QuestDifficulty.hard;
      case 'MEDIUM': return QuestDifficulty.medium;
      case 'EASY': default: return QuestDifficulty.easy;
    }
  }

// 18. DONAR ORO AL TESORO DEL CLAN
  Future<String> donateToClan(int amount) async {
    try {
      final response = await _dio.post('${ApiConfig.baseUrl}/clans/donate', data: {"amount": amount});
      return response.data['message'];
    } on DioException catch (e) { 
      throw Exception(e.response?.data['detail'] ?? 'Error al donar'); 
    }
  }

// 19. DISOLVER EL CLAN (Poder exclusivo del Monarca)
  Future<String> dissolveClan() async {
    try {
      final response = await _dio.delete('${ApiConfig.baseUrl}/clans/dissolve');
      return response.data['message'];
    } on DioException catch (e) { 
      throw Exception(e.response?.data['detail'] ?? 'Error al disolver el gremio'); 
    }
  }

// 20. CEDER EL TRONO (Abdicación)
  Future<String> abdicateClan() async {
    try {
      // Invoco la orden de abdicación en mi servidor
      final response = await _dio.post('${ApiConfig.baseUrl}/clans/abdicate');
      return response.data['message'];
    } on DioException catch (e) { 
      throw Exception(e.response?.data['detail'] ?? 'Error al abdicar del trono'); 
    }
  }

// 21. MODIFICAR ROL DE UN MIEMBRO
  Future<String> changeMemberRole(int targetId, String newRole) async {
    try {
      final response = await _dio.put('${ApiConfig.baseUrl}/clans/members/$targetId/role', data: {"role": newRole});
      return response.data['message'];
    } on DioException catch (e) { throw Exception(e.response?.data['detail'] ?? 'Error de autoridad'); }
  }

  // 22. EXPULSAR A UN MIEMBRO
  Future<String> kickMember(int targetId) async {
    try {
      final response = await _dio.delete('${ApiConfig.baseUrl}/clans/members/$targetId/kick');
      return response.data['message'];
    } on DioException catch (e) { throw Exception(e.response?.data['detail'] ?? 'Error de autoridad'); }
  }

// 23. OBTENER CHAT DEL CLAN
  Future<List<ChatMessage>> getClanChat() async {
    try {
      final response = await _dio.get('${ApiConfig.baseUrl}/clans/chat');
      return (response.data as List).map((x) => ChatMessage.fromJson(x)).toList();
    } catch (e) {
      return []; 
    }
  }

  // 24. ENVIAR MENSAJE A LA TABERNA
  Future<void> sendClanChat(String content) async {
    try {
      await _dio.post('${ApiConfig.baseUrl}/clans/chat', data: {"content": content});
    } on DioException catch (e) {
      throw Exception(e.response?.data['detail'] ?? 'Error al enviar mensaje');
    }
  }

  // 25. COMPRAR BENDICIÓN/ESTANDARTE EN EL MERCADO REAL
  Future<String> buyClanBuff(String itemId) async {
    try {
      final response = await _dio.post('${ApiConfig.baseUrl}/clans/shop/buy', data: {"item_id": itemId});
      return response.data['message'];
    } on DioException catch (e) {
      throw Exception(e.response?.data['detail'] ?? "El servidor no responde");
    }
  }
}

class ChatMessage {
  final int id;
  final String username;
  final String? role;
  final String content;
  final DateTime timestamp;

  ChatMessage({required this.id, required this.username, this.role, required this.content, required this.timestamp});

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] ?? 0,
      username: json['username'] ?? 'Héroe',
      role: json['role'],
      content: json['content'] ?? '',
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}