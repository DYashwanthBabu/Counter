import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../models/counter_model.dart';
import '../utils/share_util.dart';
import '../widgets/counter_tile.dart';
import '../utils/storage_util.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<CounterModel> _counters = [];

  @override
  void initState() {
    super.initState();
    _loadCounters();
  }

  void _loadCounters() async {
    final loaded = await StorageUtil.loadCounters();
    setState(() {
      _counters.addAll(loaded);
    });
  }

  void _addCounter(String label) {
    setState(() {
      _counters.add(CounterModel(label: label));
    });
    StorageUtil.saveCounters(_counters); 
  }

  void _showAddCounterDialog() {
    String label = '';
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("New Counter"),
        content: TextField(
          decoration: InputDecoration(hintText: "Enter label"),
          onChanged: (value) => label = value,
        ),
        actions: [
          TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              if (label.trim().isNotEmpty) {
                _addCounter(label.trim());
              }
              Navigator.pop(context);
            },
            child: Text("Add"),
          )
        ],
      ),
    );
  }

  void _shareCounters() {
    String heading = '';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Which side?'),
          content: TextField(
            decoration: InputDecoration(hintText: 'Enter here.'),
            onChanged: (value) {
              heading = value.trim();
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                if (heading.isEmpty) heading = "Counter Summary";

                final text = buildShareText(_counters, heading);
                Share.share(text);
              },
              child: Text('Share'),
            ),
          ],
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("All Counters"),
        actions: [
          IconButton(
            icon: Icon(Icons.share),
            onPressed: _shareCounters,
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: _counters.length,
        itemBuilder: (context, index) {
          final counter = _counters[index];
          return CounterTile(
            counter: counter,
            onIncrement: () {
              setState(() {
                counter.count++;
              });
              StorageUtil.saveCounters(_counters);
            },
            onDecrement: () {
              setState(() {
                if (counter.count > 0) counter.count--;
              });
              StorageUtil.saveCounters(_counters);
            },
            onDelete: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('Delete Counter'),
                  content: Text('Are you sure you want to delete "${counter.label}"?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Cancel'),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      onPressed: () {
                        setState(() {
                          _counters.removeAt(index);
                        });
                        StorageUtil.saveCounters(_counters);
                        Navigator.pop(context);
                      },
                      child: Text('Delete'),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddCounterDialog,
        child: Icon(Icons.add),
      ),
    );
  }
}
