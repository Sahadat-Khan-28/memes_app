import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class MemeCard extends StatefulWidget {
  final String title;
  final String imageUrl;
  final int ups;
  final String postLink;

  const MemeCard({
    super.key,
    required this.title,
    required this.imageUrl,
    required this.ups,
    required this.postLink,
  });

  @override
  State<MemeCard> createState() => _MemeCardState();
}

class _MemeCardState extends State<MemeCard> {
  final dbRef = FirebaseFirestore.instance.collection("favorites");
  final user = FirebaseAuth.instance.currentUser!;
  bool saved_control = false;
  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.deepPurple,
      margin: EdgeInsets.symmetric(vertical: 15, horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
        child: Column(
          spacing: 30,
          crossAxisAlignment: .start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: CachedNetworkImage(
                imageUrl: widget.imageUrl,
                placeholder: (context, url) =>
                    Center(child: CircularProgressIndicator()),
                errorWidget: (context, url, error) => Icon(Icons.error),
                width: double.infinity,
                height: 300,
                fit: BoxFit.cover,
              ),
            ),

            Row(
              children: [
                Expanded(
                  child: Text(
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    widget.title,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: .bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () async {
                    if (saved_control == false) {
                      await dbRef.doc().set({
                        "user": user.uid,
                        "image": widget.imageUrl,
                        "title": widget.title,
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Meme added in Favorites"),
                        ),
                      );
                      setState(() {
                        saved_control = true;
                      });
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Meme already saved in Favorites"),
                        ),
                      );
                    }
                  },

                  color: saved_control ? Colors.red : Colors.white,
                  icon: const Icon(CupertinoIcons.heart_fill, size: 30),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
