import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: const BkashSandBox(),
    );
  }
}

class BkashSandBox extends StatefulWidget {
  const BkashSandBox({super.key});

  @override
  State<BkashSandBox> createState() => _BkashSandBoxState();
}

class _BkashSandBoxState extends State<BkashSandBox> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Theme.of(context).colorScheme.inversePrimary, title: const Text('Bkash SandBox')),
      body: Center(child: Text("Implement")),
    );
  }
}
