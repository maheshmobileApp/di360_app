class SaveProfileRes {
  String? directoryId;
  bool? directoryCreated;

  SaveProfileRes({this.directoryId, this.directoryCreated});

  SaveProfileRes.fromJson(Map<String, dynamic> json) {
    directoryId = json['directoryId'];
    directoryCreated = json['directoryCreated'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['directoryId'] = this.directoryId;
    data['directoryCreated'] = this.directoryCreated;
    return data;
  }
}
