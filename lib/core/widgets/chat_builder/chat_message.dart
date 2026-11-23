enum MessageState { pending, sent, delivered, read }

class Message {
  final Object id;
  final String body;
  final String type;

  Message({required this.id, required this.type, required this.body});
}

class Sender {
  final String id;
  final String name;
  final String image;
  final bool isFromMe;

  Sender({
    required this.id,
    required this.name,
    required this.image,
    required this.isFromMe,
  });
}

class ChatMessages {
  final Message message;
  final Sender sender;
  final DateTime? createdAt;
  String? time;
  MessageState? messageState;

  factory ChatMessages.fromJson(Map<String, dynamic> json) {
    final message = Map<String, dynamic>.from(json['message'] as Map);
    final sender = Map<String, dynamic>.from(json['sender'] as Map);
    return ChatMessages(
      message: Message(
        id: message['id'] as Object,
        type: message['type'] as String,
        body: message['body'] as String,
      ),
      sender: Sender(
        id: sender['id'] as String,
        name: sender['name'] as String,
        image: sender['image'] as String,
        isFromMe: sender['is_from_me'] as bool,
      ),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      time: json['time'] as String?,
      messageState: MessageState.values.byName(json['state'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'message': {'id': message.id, 'type': message.type, 'body': message.body},
    'sender': {
      'id': sender.id,
      'name': sender.name,
      'image': sender.image,
      'is_from_me': sender.isFromMe,
    },
    'created_at': createdAt?.toIso8601String(),
    'time': time,
    'state': (messageState ?? MessageState.read).name,
  };

  ChatMessages({
    required this.message,
    required this.sender,
    this.time,
    this.createdAt,
    this.messageState,
  });
}
