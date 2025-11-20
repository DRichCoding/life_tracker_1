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
    const Color neonGreen = Color(0xFF39FF14);
    const Color myBlack = Color(0xFF474747);

    return MaterialApp(
      title: 'Life Tracker',
      theme: ThemeData(
        scaffoldBackgroundColor: myBlack,

        colorScheme: ColorScheme.dark(
          primary: neonGreen,
          secondary: neonGreen,
          background: myBlack,
          surface: myBlack,
        ),

        appBarTheme: AppBarTheme(
          backgroundColor: myBlack,
          foregroundColor: neonGreen,
          elevation: 0,
        ),

        textTheme: TextTheme(
          bodyLarge: TextStyle(color: neonGreen),
          bodyMedium: TextStyle(color: neonGreen),
          bodySmall: TextStyle(color: neonGreen),
          headlineMedium: TextStyle(color: neonGreen),
        ),

        iconTheme: IconThemeData(
          color: neonGreen,
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: myBlack,
          hintStyle: const TextStyle(color: Colors.white54),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: neonGreen),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: neonGreen, width: 2),
          ),
        ),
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

  final TextEditingController _controller = TextEditingController();
  final db = FirebaseFirestore.instance;

  final TextEditingController _KMRanController = TextEditingController();
  final TextEditingController _TimeRanController = TextEditingController();
  //Variables for weekly log

  DateTime startDate = DateTime.now();
  
  int weekslogged = 0;
  int weekNo = 0;
  int sessionsMissed = 0;
  double kmRan = 0.0;
  double timeRan = 0.0;
  double avPace = 0.0;
  double tempKmRan = 1.0;

  Future<void> loadInitialValues() async {
    _counter = await loadInt('counter');
    kmRan = await loadDouble('kmRan');
    timeRan = await loadDouble('timeRan');

    setState(() {}); // refresh UI
  }

  @override
  void initState() {
    super.initState();
    loadInitialValues(); 
  }

  Future<void> saveInt(int value, String varName) async {
    await db.collection('variables').doc(varName).set({
      'value': value,
    });
  }

  Future<int> loadInt(String varName) async {
    final doc = await db.collection('variables').doc(varName).get();
    if (!doc.exists) return 0;
    return (doc['value'] as num).toInt();
  }

  Future<void> saveDouble(double value, String varName) async {
    await db.collection('variables').doc(varName).set({
      'value': value,
    });
  }

  Future<double> loadDouble(String varName) async {
    final doc = await db.collection('variables').doc(varName).get();
    if (!doc.exists) return 0.0;
    return (doc['value'] as num).toDouble();
  }


  Future<void> weeklyUpdateAdd() async {
    await db.collection('weeklyUpdates').add({
      'weekNo': weekNo,
      'sessionsMissed': sessionsMissed,
      'kmRan': kmRan,
      'avPace': avPace,
    });
  }
  
  Future<void> weeklyLogLogic() async {
    startDate = DateTime.parse("2025-11-17T00:00:00Z");

    weekslogged = await loadInt('weekslogged');

    final totalDays = DateTime.now().difference(startDate).inDays;
    final currentWeek = totalDays ~/ 7; // integer division

    if (currentWeek > weekslogged) {
      // New week reached
      weekslogged += 1;
      await saveInt(weekslogged, 'weekslogged');

      kmRan = await loadDouble('kmRan');
      timeRan = await loadDouble('timeRan');
      sessionsMissed = await loadInt('counter');

      await saveInt(0, 'counter'); // reset weekly counter
      await saveDouble(0.0, 'kmRan');
      await saveDouble(0.0, 'timeRan');

      weeklyUpdateAdd();
    }
  }


  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
    saveInt(_counter, 'counter');
  }

  //Create a new note
  Future<void>  addNote() async {
    if (_controller.text.isEmpty) return;
    // Create a new note with a title and content
    await db.collection('notes').add({
      'text': _controller.text,
      'createdAt': DateTime.now(),
    });
    _controller.clear();
  }

  
  Future<void> updateNote(String noteId, String text) async {
    await db
      .collection('notes')
      .doc(noteId)
      .update({'text': text});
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
        title: Text(widget.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),//Centres content in the parent widget
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(
                "Weekly Session Missed Counter",
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            Row(
              children: [
                const Text('You have missed this many sessions this week:  '),
                FutureBuilder(
                  future: loadInt('counter'),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Text("Loading...");
                    }
                    return Text(
                      snapshot.data.toString(),
                      style: Theme.of(context).textTheme.headlineSmall,
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: _incrementCounter,
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(
                "Run Input",
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  const Text("KM Ran "),
                  Expanded(
                    child: TextField(
                      controller: _KMRanController,
                      decoration: const InputDecoration(
                        hintText: "Enter KM Ran",
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                      ),
                    ),
                  ),
                  const Text("Time Ran"),
                  Expanded(
                    child: TextField(
                      controller: _TimeRanController,
                      decoration: const InputDecoration(
                        hintText: "Enter Time Ran",
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () {
                      setState(() {
                        kmRan += double.parse(_KMRanController.text);
                        _KMRanController.clear();
                        timeRan += double.parse(_TimeRanController.text);
                        _TimeRanController.clear();
                        saveDouble(kmRan, 'kmRan');
                        saveDouble(timeRan, 'timeRan');
                      });
                    },
                  ),
                ]
              ),
            ),
            // Display av pace, Total distance
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(
                "Weekly Run Stats",
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            Row(
              children: [
                FutureBuilder(
                  future: loadDouble('kmRan'),
                  builder: (context, snapshot) {
                    tempKmRan = snapshot.data ?? 0.0;
                    if (!snapshot.hasData) return const Text("Loading...");
                    return Text("Total KM: ${snapshot.data}");
                  },
                ),
                const SizedBox(width: 20),
                FutureBuilder(
                  future: loadDouble('timeRan'),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const Text("Loading...");
                    return Row(
                      children: [
                        Text("Total Time: ${snapshot.data}"),
                        Text(" | Avg Pace: ${tempKmRan > 0 ? ((snapshot.data as double) / tempKmRan).toStringAsFixed(3) : "0"} min/km"),
                      ],
                    );
                  },
                ),
              ],
            ),
            
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(
                "Quote Book",
                style: Theme.of(context).textTheme.headlineMedium,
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
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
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
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: db.collection('notes').orderBy('createdAt', descending: true).snapshots(),
                builder: (context, snapshot) {
                if(!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                };

                final docs = snapshot.data!.docs;

                return ListView(
                  children: docs.map((doc){
                    final noteId = doc.id;
                    final text = doc['text'];
                    return ListTile(
                      title: Text(text),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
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
                                        updateNote(noteId, editController.text);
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
                            onPressed: () => deleteNote(noteId),
                          ),
                        ],
                      )
                    );
                  }).toList(),
                );
              },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
