import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(

        colorScheme: .fromSeed(seedColor: Colors.green),
      ),
      home: const MyHomePage(title: 'Life Tracker'),
    );
  }
}





class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // Home page

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  //Create a new note
  Future<void>  addNote() async {
    // Create a new note with a title and content
    await FirebaseFirestore.instance.collection('notes').add({
      'text': 'This is a note',
      'createdAt': DateTime.now(),
    });
  }

  
  Future<void> updateNote(String noteID, String text) async {
    await FirebaseFirestore.instance
    .collection('notes')
    .doc(noteId)
    .update({'text': 'New Value'});
  }

  //Delete a note
  Future<void> deleteNote(String noteId) async {
    await FirebaseFirestore.instance
      .collection('notes')
      .doc(noteId)
      .delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.gray,
        title: Text(widget.title),
      ),
      body: Center( //Centres content in the parent widget
        children: Column(// Arranges vertially
          mainAxisAlignment: .center,
          children: [
            body: Center(
              child: Column(
                const Text('You have pushed the button this many times:'),
                Text(
                  '$_counter',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: "Write a quote...",
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: addNote,
                  )
                ],
              )
            ),
          ],
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('notes').orderBy('createdAt', descending: true)snapshots(),
            builder: (context, snapshot) {
              if(!snapshot.hasData) {
                return const Center(
                  children: [
                    CircularProgressIndicator(),
                    text('Loading notes...');
                  ],
                );
              },

              final docs = snapshot.data!.docs;

              return ListView(
                children: notes.map((doc){
                  return ListTile(
                    title: Text(text),
                    trailing: Row(
                      mainAxisSize: MianAxisSize.min,
                      children: [
                        //Update button
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () {
                            TextEditingController editController =
                              TextEditingController(text: text);

                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text("Edit Note"),
                                content: TextField(
                                  controller: editController,
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                    },
                                    child: const Text("Cancel"),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      updateNote(id, editController.text);
                                      Navigator.of(context).pop();
                                    },
                                    child: const Text("Save"),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => deleteNote(id),
                        ),
                      ],
                    )
                  );
                }).toList(),
              );
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
