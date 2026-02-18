enum MessageType { text, image, audio, video, file }

class MessageModel {
  String? id;
  String? senderId;
  String? content;
  MessageType? type;
  DateTime? createdAt;
  bool? isRead;

  String? fileName;
  int? fileSize;

  MessageModel({
    this.id,
    this.senderId,
    this.content,
    this.type,
    this.createdAt,
    this.isRead,
    this.fileName,
    this.fileSize,
  });

  MessageModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    senderId = json['senderId'];
    content = json['content'];
    type = _stringToType(json['type']);
    createdAt = json['createdAt'] != null
        ? DateTime.fromMillisecondsSinceEpoch(json['createdAt'])
        : null;
    isRead = json['isRead'];
    fileName = json['fileName'];
    fileSize = json['fileSize'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['senderId'] = senderId;
    data['content'] = content;
    data['type'] = _typeToString(type);
    if (createdAt != null) {
      data['createdAt'] = createdAt!.millisecondsSinceEpoch;
    }
    data['isRead'] = isRead;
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
