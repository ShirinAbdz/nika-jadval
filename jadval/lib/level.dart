import 'dart:convert';
import 'package:flutter/services.dart';

class WordEntry {
  final int n;
  final bool across;
  final int r;
  final int c;
  final String answer;
  final String clue;

  WordEntry(this.n, this.across, this.r, this.c, this.answer, this.clue);

  factory WordEntry.fromJson(Map<String, dynamic> j) =>
      WordEntry(j['n'], j['d'] == 'a', j['r'], j['c'], j['w'], j['k']);

  List<int> cells(int cols) => List.generate(answer.length,
      (i) => across ? r * cols + c + i : (r + i) * cols + c);
}

class Level {
  final int id;
  final int rows;
  final int cols;
  final List<WordEntry> words;

  Level(this.id, this.rows, this.cols, this.words);

  factory Level.fromJson(Map<String, dynamic> j) => Level(
        j['id'],
        j['rows'],
        j['cols'],
        (j['words'] as List)
            .map((e) => WordEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

Future<List<Level>> loadLevels() async {
  final raw = await rootBundle.loadString('assets/levels.json');
  final data = jsonDecode(raw) as List;
  return data.map((e) => Level.fromJson(e as Map<String, dynamic>)).toList();
}
