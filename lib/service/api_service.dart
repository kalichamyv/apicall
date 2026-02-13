import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:vktodotest1/model/user_data_model.dart';
import 'package:vktodotest1/model/post_model.dart';

import '../screens/history_screen.dart';

class ApiService {
 final String apiUrl = "https://jsonplaceholder.typicode.com/posts?";

  int get id => 0;

 List<FetchUserData> fetchUserDataFromJson(String str) => ///GETTING A RAW DATA FROM JASON WHICH IS IN THE FORM OF STRING AND THAT IS STORED IN THE LIST
 List<FetchUserData>.from(     // IN THE NEW LIST
   json.decode(str).map((x) => FetchUserData.fromJson(x)),   //"HAI HELLO" TO HAI HELLO
 );

  // GET METHOD FOR SERVER
  Future<List<FetchUserData>> getDataFromAPI({required int page,required int limit}) async {
    final response = await http.get(
      Uri.parse("https://jsonplaceholder.typicode.com/posts?_page=$page&_limit=$limit'"),
      headers: {
        "Accept": "application/json",
        "Content-Type": "application/json",
      },
    );

    if (response.statusCode == 200) {
      return fetchUserDataFromJson(response.body);
    } else {
      throw Exception("Failed to load: ${response.statusCode}");
    }
  }

  // POST METHOD CREATING DATA BY USER
  Future<void> createPost({required String title, required String body}) async {
    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"title": title, "body": body, "userId": 1}),
    );
    // print(response.body);
    // print(response.headers);
    // print(response.statusCode);
    // print(response.request);
    if (response.statusCode == 201) {
      final List<PostModel> updatedList = List<PostModel>.from(
        PostHistory.posts.value,);
      updatedList.insert(0, PostModel(title: title, body: body, id: id));
      PostHistory.posts.value = updatedList;
      return;
    }
    throw Exception('Post failed');
  }
}

//UPDATE METHOD TO EDIT THE POST LIST ITEM
Future<void> updatePost(PostModel post) async {
  final int safeId = post.id == 0 ? 1 : post.id;

  final response = await http.put(
    Uri.parse('https://jsonplaceholder.typicode.com/posts/$safeId'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'id': safeId,
      'title': post.title,
      'body': post.body,
      'userId': 1,
    }),
  );
  // print(response.statusCode);
  // print(response.body);
  if (response.statusCode != 200) {
    throw Exception('PUT failed: ${response.statusCode}');
  }

  // SAVE LOCALLY (JSON PLACEHOLDER DOES NOT PERSIST)
  PostHistory.updatedPosts.value = [
    post.copyWith(id: safeId),
    ...PostHistory.updatedPosts.value,
  ];
}

// DELETE METHOD WHICH WE CREATED THE LIST BY MANUALLY
Future<void> deletePost(PostModel post) async {
  //IF ID = 0 USE 1 ELSE USE POST ID
  final safeId = post.id == 0 ? 1 : post.id;
  // LOCAL VARIABLE
  var apiUrl = "https://jsonplaceholder.typicode.com/posts";
  final response = await http.delete(
    Uri.parse('$apiUrl="https://jsonplaceholder.typicode.com/posts"/$safeId'),
    headers: {'Content-Type': 'application/json'},
  );

  if (response.statusCode == 200 || response.statusCode == 204) {
    PostHistory.posts.value = PostHistory.posts.value
        .where((p) => p.id != post.id)
        .toList();

    PostHistory.updatedPosts.value = PostHistory.updatedPosts.value
        .where((p) => p.id != post.id)
        .toList();

    print('Deleted post with id: $safeId');
    return;
  }

  throw Exception('DELETE failed: ${response.statusCode}');
}
