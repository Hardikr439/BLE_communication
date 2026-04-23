class CloudMessage {
  final String messageId;
  final String senderId;
  final String senderNickname;
  final String content;
  final DateTime timestamp;
  final double? latitude;
  final double? longitude;
  final int hopCount;
  final DateTime receivedAt;
  final bool syncedToCloud;

  const CloudMessage({
    required this.messageId,
    required this.senderId,
    required this.senderNickname,
    required this.content,
    required this.timestamp,
    required this.latitude,
    required this.longitude,
    required this.hopCount,
    required this.receivedAt,
    required this.syncedToCloud,
  });

  CloudMessage copyWith({
    bool? syncedToCloud,
    DateTime? receivedAt,
  }) {
    return CloudMessage(
      messageId: messageId,
      senderId: senderId,
      senderNickname: senderNickname,
      content: content,
      timestamp: timestamp,
      latitude: latitude,
      longitude: longitude,
      hopCount: hopCount,
      receivedAt: receivedAt ?? this.receivedAt,
      syncedToCloud: syncedToCloud ?? this.syncedToCloud,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'messageId': messageId,
      'senderId': senderId,
      'senderNickname': senderNickname,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'hopCount': hopCount,
      'receivedAt': receivedAt.toIso8601String(),
      'syncedToCloud': syncedToCloud,
    };
  }

  factory CloudMessage.fromMap(Map<dynamic, dynamic> map) {
    return CloudMessage(
      messageId: map['messageId'] as String,
      senderId: map['senderId'] as String,
      senderNickname: map['senderNickname'] as String,
      content: map['content'] as String,
      timestamp: DateTime.parse(map['timestamp'] as String),
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      hopCount: (map['hopCount'] as num?)?.toInt() ?? 0,
      receivedAt: DateTime.parse(map['receivedAt'] as String),
      syncedToCloud: map['syncedToCloud'] == true,
    );
  }

  Map<String, dynamic> toApiPayload() {
    return {
      'messageId': messageId,
      'senderId': senderId,
      'senderNickname': senderNickname,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'hopCount': hopCount,
    };
  }
}
