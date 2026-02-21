import 'message_model.dart';

class WorldChatMessageModel {
  String? id;
  String? senderId;
  String? senderName;
  String? senderAvatar;
  String? content;
  MessageType? type;
  DateTime? createdAt;

  String? fileName;
  int? fileSize;

  WorldChatMessageModel({
    this.id,
    this.senderId,
    this.senderName,
    this.senderAvatar,
    this.content,
    this.type,
    this.createdAt,
    this.fileName,
    this.fileSize,
  });

  WorldChatMessageModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    senderId = json['senderId'];
    senderName = json['senderName'];
    senderAvatar = json['senderAvatar'];
    content = json['content'];
    type = _stringToType(json['type']);
    createdAt = json['createdAt'] != null
        ? DateTime.fromMillisecondsSinceEpoch(json['createdAt'])
        : null;
    fileName = json['fileName'];
    fileSize = json['fileSize'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['senderId'] = senderId;
    data['senderName'] = senderName;
    data['senderAvatar'] = senderAvatar;
    data['content'] = content;
    data['type'] = _typeToString(type);
    if (createdAt != null) {
      data['createdAt'] = createdAt!.millisecondsSinceEpoch;
    }
    data['fileName'] = fileName;
    data['fileSize'] = fileSize;
    return data;
  }

  MessageType _stringToType(String? type) {
    switch (type) {
      case 'image':
        return MessageType.image;
      case 'audio':
        return MessageType.audio;
      case 'video':
        return MessageType.video;
      case 'file':
        return MessageType.file;
      case 'text':
      default:
        return MessageType.text;
    }
  }

  String _typeToString(MessageType? type) {
    switch (type) {
      case MessageType.image:
        return 'image';
      case MessageType.audio:
        return 'audio';
      case MessageType.video:
        return 'video';
      case MessageType.file:
        return 'file';
      case MessageType.text:
      default:
        return 'text';
    }
  }
}
