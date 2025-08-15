import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  FirebaseFirestore? firestore;
  TextEditingController titleController = TextEditingController();
  TextEditingController descController = TextEditingController();

  @override
  void initState() {
    super.initState();
    firestore = FirebaseFirestore.instance;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Home'),
      ),
      body: StreamBuilder(stream: firestore!.collection("notes").snapshots(), builder: (_, snap){

        if(snap.connectionState==ConnectionState.waiting){
          return Center(
            child: CircularProgressIndicator(),
          );
        }

        if(snap.hasError){
          return Center(
            child: Text('Error : ${snap.error}'),
          );
        }


        if(snap.hasData){
          return snap.data!.docs.isNotEmpty ? ListView.builder(
            itemCount: snap.data!.docs.length,
            itemBuilder: (_, index){
              Map<String, dynamic> eachDoc = snap.data!.docs[index].data();
              return Card(
                child: ListTile(
                  title: Text(eachDoc['title']),
                  subtitle: Text(eachDoc['desc']),
                ),
              );
            },
          ) : Center(
            child: Text('No Notes Yet!!'),
          );
        }

        return Container();
      }),
      floatingActionButton: FloatingActionButton(onPressed: (){
        ///add note using FIRESTORE
        showModalBottomSheet(context: context, builder: (_){
          return Container(
            padding: EdgeInsets.all(10),
            width: double.infinity,
            height: 300,
            child: Column(
              children: [
                Text("Add Note", style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold),
                ),
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    hintText: 'Title',
                    labelText: 'Title',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10)
                    ),
                  ),
                ),
                SizedBox(height: 10,),
                TextField(
                  controller: descController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Description',
                    labelText: 'Description',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)
                    ),
                  ),
                ),
                SizedBox(
                  height: 10,
                ),
                ElevatedButton(onPressed: (){
                  firestore!.collection("notes").add({
                    "title" : titleController.text,
                    "desc" : descController.text,
                    "created_at" : DateTime.now().millisecondsSinceEpoch
                  });
                  Navigator.pop(context);
                }, child: Text('Save'))
              ],
            ),
          );
        });
      }, child: Icon(Icons.add),),
    );
  }
}
