import 'package:flutter/material.dart'; // PUT METHOD EDITING AN EXISTING LIST WHICH THE USER CREATED
import '../model/post_model.dart';

class MyPutMethod extends StatefulWidget {
  final PostModel post;

  const MyPutMethod({super.key, required this.post});

  @override
  State<MyPutMethod> createState() => _MyPutMethodState();
}

class _MyPutMethodState extends State<MyPutMethod> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController titleController;
  late TextEditingController bodyController;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.post.title);
    bodyController = TextEditingController(text: widget.post.body);
  }

  @override
  void dispose() {
    titleController.dispose();
    bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Post')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              /// TITLE TEXT FIELD
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Title cannot be empty';
                  }
                  if (value.trim().length < 3) {
                    return 'Title must be at least 3 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              /// BODY TEXT FIELD
              TextFormField(
                controller: bodyController,
                // maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Body',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Body cannot be empty';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),

              /// UPDATE BUTTON
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    final updatedPost = PostModel(
                      id: widget.post.id,
                      title: titleController.text.trim(),
                      body: bodyController.text.trim(),
                    );
                    Navigator.pop(context, updatedPost);
                  }
                },
                child: const Text('Rename'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
