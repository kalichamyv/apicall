// To parse this JSON data, do
//
//     final fetchUserData = fetchUserDataFromJson(jsonString);

import 'dart:convert';
//  FLUTTER CAN'T UNDERSTAND THE JASON FORMATE SO IT CONVERT THE DATA INTO FORM OF MODEL


 // WHICH CONVERT DART OBJECT INTO MAP AND LIST INTO JASON STRING

class FetchUserData { ///MODAL CLASS WHICH JASON CONSISTEST OF FOLLOWING FIELDS
  int userId;
  int id;
  String title;
  String body;

  FetchUserData( /// IT MUST BE SAME AS MODEL THERE SHOULD BE NO CHANGES
     {
    required this.userId,
    required this.id,
    required this.title,
    required this.body,
  });
//
  factory FetchUserData.fromJson(Map<String, dynamic> json) { /// jason to dart
    return FetchUserData(

      /// MAP CONTAINS OF TWO THINGS KEYS AND VALUE
      userId: json["userId"],
      id: json["id"],
      title: json["title"],
      body: json["body"],
    );
  }
//
  Map<String, dynamic> toJson() => { /// dart to jason
    "userId": userId,
    "id": id,
    "title": title,
    "body": body,
  };
}
