class UserModel {
  int? id;
  String username;
  String password;
  String name;

  UserModel({
    this.id,
    required this.username,
    required this.password,
    required this.name,
  });

  Map<String, dynamic> toMap() {
    return {'id': id, 'username': username, 'password': password, 'name': name};
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      username: map['username'],
      password: map['password'],
      name: map['name'],
    );
  }
}
