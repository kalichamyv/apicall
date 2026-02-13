import 'package:flutter/material.dart';
import '../model/post_model.dart';
import 'put_method.dart';



//POST HISTORY WHICH IS USE TO CREATE NEW LIST ITEMS
class PostHistory {
  static ValueNotifier<List<PostModel>> posts =
  ValueNotifier<List<PostModel>>([]);

  static ValueNotifier<List<PostModel>> updatedPosts =
  ValueNotifier<List<PostModel>>([]);
}
//UPDATE POST WHICH IS USED TO EDIT AN EXISTING LIST ITEM

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Post History')),
      body: ValueListenableBuilder<List<PostModel>>(
        valueListenable: PostHistory.posts,
        builder: (context, posts, _) {
          if (posts.isEmpty) {
            return const Center(child: Text('No Posts Yet'));
          }

          return ListView.builder(
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];

              return Card(
                child: ListTile(
                  title: Text(post.title),
                  subtitle: Text(post.body),

                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ///
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () async {
                          final updatedPost = await Navigator.push<PostModel>(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MyPutMethod(post: post),
                            ),
                          );

                          if (updatedPost != null) {
                            PostHistory.posts.value[index] = updatedPost;
                            PostHistory.posts.notifyListeners();
                          }
                        },
                      ),

                      ///
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          PostHistory.posts.value.removeAt(index);
                          PostHistory.posts.notifyListeners();
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
