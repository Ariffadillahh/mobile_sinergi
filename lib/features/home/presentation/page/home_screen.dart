import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  Widget storyItem(Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15),
      width: 70,
      height: 70,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  Widget postItem(Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // header
        ListTile(
          leading: const CircleAvatar(),
          title: const Text("username"),
          trailing: const Icon(Icons.more_vert),
        ),

        // image placeholder
        Container(height: 300, width: double.infinity, color: color),

        // actions
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: const [
              Icon(Icons.favorite_border),
              SizedBox(width: 16),
              Icon(Icons.chat_bubble_outline),
              SizedBox(width: 16),
              Icon(Icons.send),
              Spacer(),
              Icon(Icons.bookmark_border),
            ],
          ),
        ),

        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 15),
          child: Text(
            "Liked by user and others",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Instagram Layout"), centerTitle: true),
      body: ListView(
        children: [
          const SizedBox(height: 10),

          // STORIES (horizontal scroll)
          SizedBox(
            height: 90,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                storyItem(Colors.red),
                storyItem(Colors.blue),
                storyItem(Colors.green),
                storyItem(Colors.orange),
                storyItem(Colors.purple),
                storyItem(Colors.teal),
              ],
            ),
          ),

          const Divider(),

          // POSTS (vertical scroll)
          postItem(Colors.blue.shade200),
          postItem(Colors.pink.shade200),
          postItem(Colors.green.shade200),
          postItem(Colors.orange.shade200),
        ],
      ),
    );
  }
}
