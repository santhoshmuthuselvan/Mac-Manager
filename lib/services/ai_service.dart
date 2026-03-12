import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/stack_definition.dart';
import 'smart_command_service.dart';

class AiService {
  static const String _baseUrl = 'https://openrouter.ai/api/v1';
  static const String _model = 'meta-llama/llama-3-8b-instruct:free';

  final String? apiKey;

  AiService({required this.apiKey});

  bool get isEnabled => apiKey != null && apiKey!.isNotEmpty;

  Future<List<SmartAction>> resolveIntent(String query) async {
    if (!isEnabled) return [];

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/chat/completions'),
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
          'HTTP-Referer': 'https://github.com/mac-env-manager', // Optional
          'X-Title': 'Mac EnvManager', // Optional
        },
        body: jsonEncode({
          'model': _model,
          'messages': [
            {
              'role': 'system',
              'content': '''You are the AI engine for "Mac EnvManager", a tool for managing Homebrew packages.
Analyze the user's natural language command and map it to a specific action.

Available Stacks:
${StackDefinition.defaultStacks.map((s) => '- ${s.title}: ${s.description} (ID: ${s.id})').join('\n')}

Available Screens: dashboard, installed, discover, maintenance, services, stacks.

Output ONLY a JSON list of identified actions with this schema:
[
  {
    "type": "installStack" | "openScreen" | "searchPackage",
    "title": "String",
    "description": "String explanation of why AI chose this",
    "data": "id for stack, or screen name, or search query"
  }
]
Prioritize accurate mapping to stacks if tool names are mentioned.'''
            },
            {'role': 'user', 'content': query}
          ],
          'response_format': {'type': 'json_object'}
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'];
        final List<dynamic> jsonActions = jsonDecode(content)['actions'] ?? jsonDecode(content);
        
        return jsonActions.map((json) {
          SmartActionType type;
          switch (json['type']) {
            case 'installStack': type = SmartActionType.installStack; break;
            case 'openScreen': type = SmartActionType.openScreen; break;
            case 'searchPackage': type = SmartActionType.searchPackage; break;
            default: type = SmartActionType.unknown;
          }
          
          Object? actionData = json['data'];
          if (type == SmartActionType.installStack) {
            actionData = StackDefinition.defaultStacks.firstWhere(
              (s) => s.id == json['data'],
              orElse: () => StackDefinition.defaultStacks.first,
            );
          }

          return SmartAction(
            type: type,
            title: json['title'],
            description: json['description'],
            data: actionData,
          );
        }).toList();
      } else {
        debugPrint('OpenRouter Error: ${response.statusCode} - ${response.body}');
        return [];
      }
    } catch (e) {
      debugPrint('AI Service Exception: $e');
      return [];
    }
  }
}
