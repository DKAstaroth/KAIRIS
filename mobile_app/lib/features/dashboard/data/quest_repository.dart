import 'package:dio/dio.dart';

import 'package:mobile_app/config/api_config.dart';
import 'package:mobile_app/features/dashboard/domain/quest_model.dart';
import 'package:mobile_app/features/dashboard/domain/user_model.dart';
import 'package:mobile_app/features/dashboard/domain/inventory_item_model.dart';

// NUEVO: Modelo para los artículos del mercado
class ShopItem {
  final String id;
  final String name;
  final String description;
  final int cost;
  final String type;

  ShopItem({required this.id, required this.name, required this.description, required this.cost, required this.type});

  factory ShopItem.fromJson(Map<String, dynamic> json) {
    return ShopItem(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      cost: json['cost'],
      type: json['type'],
    );
  }
}

class QuestRepository {
  final Dio _dio = Dio();

  // 1. OBTENER ESTADÍSTICAS DEL USUARIO
  Future<UserStats> fetchUserStats() async {
    try {
      final response = await _dio.get('${ApiConfig.baseUrl}/user');
      if (response.statusCode == 200) {
        return UserStats.fromJson(response.data);
      } else {
        throw Exception('Error del servidor al cargar mi usuario');
      }
    } catch (e) {
      print("ERROR FETCHING USER: $e");
      rethrow;
    }
  }

  // 2. OBTENER MISIONES
  Future<List<Quest>> fetchQuests() async {
    try {
      final response = await _dio.get('${ApiConfig.baseUrl}/quests');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) {
          return Quest(
            id: json['id'].toString(),
            title: json['title'],
            difficulty: _parseDifficulty(json['difficulty']),
            isCompleted: json['completed'] ?? false,
            type: json['quest_type'] == 'HABIT' ? QuestType.habit : QuestType.quest,
            isArchived: json['is_archived'] ?? false,
          );
        }).toList();
      } else {
        throw Exception('Error del servidor: ${response.statusCode}');
      }
    } catch (e) {
      print("ERROR FETCHING QUESTS: $e");
      return []; 
    }
  }

  // 3. MARCAR/DESMARCAR MISIÓN
  Future<void> toggleQuest(String id) async {
    try {
      final response = await _dio.put('${ApiConfig.baseUrl}/quests/$id/toggle');
      if (response.statusCode != 200) {
        throw Exception('Error al actualizar: ${response.statusCode}');
      }
    } catch (e) {
      print("ERROR TOGGLING QUEST: $e");
      rethrow;
    }
  }

  // 4. CREAR MISIÓN
  Future<void> createQuest(String title, QuestDifficulty difficulty, int xp, QuestType type) async {
    try {
      String diffText = 'EASY';
      if (difficulty == QuestDifficulty.medium) diffText = 'MEDIUM';
      if (difficulty == QuestDifficulty.hard) diffText = 'HARD';
      String typeText = type == QuestType.habit ? 'HABIT' : 'QUEST';

      final response = await _dio.post(
        '${ApiConfig.baseUrl}/quests',
        data: {
          "title": title,
          "difficulty": diffText,
          "xp": xp,
          "quest_type": typeText
        },
      );
      if (response.statusCode != 200) {
        throw Exception('Error al forjar mi misión: ${response.statusCode}');
      }
    } catch (e) {
      print("ERROR CREATING QUEST: $e");
      rethrow;
    }
  }

  // 5. ELIMINAR MISIÓN
  Future<void> deleteQuest(String id) async {
    try {
      final response = await _dio.delete('${ApiConfig.baseUrl}/quests/$id');
      if (response.statusCode != 200) throw Exception('Error al eliminar');
    } catch (e) {
      print("ERROR DELETING QUEST: $e");
      rethrow;
    }
  }

  // 6. OBTENER INVENTARIO
  Future<List<InventoryItem>> fetchInventory() async {
    try {
      final response = await _dio.get('${ApiConfig.baseUrl}/inventory');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => InventoryItem.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print("ERROR FETCHING INVENTORY: $e");
      return [];
    }
  }

  // 7. ABRIR COFRE
  Future<InventoryItem> openChest() async {
    try {
      final response = await _dio.post('${ApiConfig.baseUrl}/chests/open');
      if (response.statusCode == 200) return InventoryItem.fromJson(response.data['item']);
      throw Exception('Error al intentar abrir mi cofre');
    } catch (e) {
      print("ERROR OPENING CHEST: $e");
      rethrow;
    }
  }

  // 8. RECIBIR DAÑO
  Future<void> takeDamage() async {
    try {
      final response = await _dio.post('${ApiConfig.baseUrl}/user/damage?amount=15');
      if (response.statusCode != 200) throw Exception('Error al aplicar castigo');
    } catch (e) {
      print("ERROR TAKING DAMAGE: $e");
      rethrow;
    }
  }

  // 9. OBTENER LEADERBOARD (CLAN)
  Future<List<LeaderboardEntry>> fetchLeaderboard() async {
    try {
      final response = await _dio.get('${ApiConfig.baseUrl}/clan/leaderboard');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => LeaderboardEntry.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print("ERROR FETCHING LEADERBOARD: $e");
      return [];
    }
  }

  // 10. NUEVO: OBTENER CATÁLOGO DE LA TIENDA
  Future<List<ShopItem>> fetchShopItems() async {
    try {
      final response = await _dio.get('${ApiConfig.baseUrl}/shop');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => ShopItem.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print("ERROR FETCHING SHOP: $e");
      return [];
    }
  }

  // 11. NUEVO: COMPRAR UN ARTÍCULO
  Future<String> buyItem(String itemId) async {
    try {
      final response = await _dio.post('${ApiConfig.baseUrl}/shop/buy/$itemId');
      if (response.statusCode == 200) {
        return response.data['message'];
      }
      throw Exception('Error al procesar compra');
    } on DioException catch (e) {
      if (e.response != null && e.response?.data != null) {
        throw Exception(e.response?.data['detail'] ?? 'Oro insuficiente');
      }
      throw Exception('Error de conexión');
    } catch (e) {
      print("ERROR BUYING ITEM: $e");
      rethrow;
    }
  }
// 12. NUEVO: CAMBIAR ARQUETIPO
  Future<void> changeArchetype(String archetype) async {
    try {
      final response = await _dio.put(
        '${ApiConfig.baseUrl}/user/archetype',
        data: {"archetype": archetype} // Envío WARRIOR o MAGE
      );
      if (response.statusCode != 200) {
        throw Exception('Error al forjar clase');
      }
    } catch (e) {
      print("ERROR CHANGING ARCHETYPE: $e");
      rethrow;
    }
  }
  // Ayudante interno
  QuestDifficulty _parseDifficulty(String difficulty) {
    switch (difficulty.toUpperCase()) {
      case 'HARD': return QuestDifficulty.hard;
      case 'MEDIUM': return QuestDifficulty.medium;
      case 'EASY':
      default: return QuestDifficulty.easy;
    }
  }
}