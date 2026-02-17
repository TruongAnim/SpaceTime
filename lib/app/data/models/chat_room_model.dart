class ChatRoomModel {
  String? id;
  List<String>? users;
  String? lastMessage;
  DateTime? lastMessageTime;
  Map<String, int>? unreadCount;

  ChatRoomModel({
    this.id,
    this.users,
    this.lastMessage,
    this.lastMessageTime,
    this.unreadCount,
  });

  ChatRoomModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    users = json['users'].cast<String>();
    lastMessage = json['lastMessage'];
    lastMessageTime = json['lastMessageTime'] != null
        ? DateTime.fromMillisecondsSinceEpoch(json['lastMessageTime'])
        : null;
    unreadCount = json['unreadCount'] != null
        ? Map<String, int>.from(json['unreadCount'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['users'] = users;
    data['lastMessage'] = lastMessage;
    if (lastMessageTime != null) {
      data['lastMessageTime'] = lastMessageTime!.millisecondsSinceEpoch;
    }
    data['unreadCount'] = unreadCount;
    return data;
  }
}
