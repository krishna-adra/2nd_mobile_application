import 'dart:convert';

import 'package:flutter/services.dart';

/// One agent card on the Agents tab.
class AgentInfo {
  const AgentInfo({
    required this.image,
    required this.heading,
    required this.description,
    required this.buttonLabel,
    required this.isLive,
  });

  factory AgentInfo.fromJson(Map<String, dynamic> json) => AgentInfo(
    image: json['image'] as String,
    heading: json['heading'] as String,
    description: json['desc'] as String,
    buttonLabel: json['btn_name'] as String,
    isLive: json['live'] as bool,
  );

  /// Key of the illustration (`agent_one`, `agent_two`), mapped to an asset by the card.
  final String image;
  final String heading;
  final String description;
  final String buttonLabel;
  final bool isLive;
}

/// Static agents data, loaded from `assets/json/agents.json` (the Flutter side
/// of `professional_json.agents` and the thumbs-down options).
class AgentsJson {
  const AgentsJson._(this._data);

  static Future<AgentsJson>? _cached;

  static Future<AgentsJson> load() => _cached ??= _read();

  static Future<AgentsJson> _read() async {
    final raw = await rootBundle.loadString('assets/json/agents.json');
    return AgentsJson._(jsonDecode(raw) as Map<String, dynamic>);
  }

  final Map<String, dynamic> _data;

  List<AgentInfo> get agents => (_data['agents'] as List)
      .map((e) => AgentInfo.fromJson(e as Map<String, dynamic>))
      .toList();

  List<String> get thumbsDownReasons =>
      List<String>.from(_data['thumbs_down_reasons'] as List);
}
