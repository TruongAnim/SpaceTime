class UserModel {
  String? uid;
  String? email;
  String? name;
  String? photoUrl;
  bool? isOnline;
  DateTime? lastActive;

  UserModel({
    this.uid,
    this.email,
    this.name,
    this.photoUrl,
    this.isOnline,
    this.lastActive,
  });

  UserModel.fromJson(Map<String, dynamic> json) {
    uid = json['uid'];
    email = json['email'];
    name = json['name'];
    photoUrl = json['photoUrl'];
    isOnline = json['isOnline'];
    lastActive = json['lastActive'] != null
        ? DateTime.fromMillisecondsSinceEpoch(json['lastActive'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['uid'] = uid;
    data['email'] = email;
    data['name'] = name;
    data['photoUrl'] = photoUrl;
    data['isOnline'] = isOnline;
    if (lastActive != null) {
      data['lastActive'] = lastActive!.millisecondsSinceEpoch;
    }
    return data;
  }
}
