class ChatRoomModel {
  String? id;
  List<String>? users;
  String? lastMessage;
  DateTime? lastMessageTime;
  Map<String, int>? unreadCount;
  String? targetUserId;
  String? name;
  String? thumb;
  bool? isLocked;

  ChatRoomModel({
    this.id,
    this.users,
    this.lastMessage,
    this.lastMessageTime,
    this.unreadCount,
    this.targetUserId,
    this.name,
    this.thumb,
    this.isLocked,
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
    targetUserId = json['targetUserId'];
    name = json['name'];
    thumb = json['thumb'];
    isLocked = json['isLocked'];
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
    data['targetUserId'] = targetUserId;
    data['name'] = name;
    data['thumb'] = thumb;
    data['isLocked'] = isLocked;
    return data;
  }
}
