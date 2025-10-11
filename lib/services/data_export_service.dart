import 'dart:io';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';
import '../models/note.dart';
import '../services/cross_platform_database.dart';

class DataExportService {
  static final DataExportService instance = DataExportService._init();
  DataExportService._init();

  final CrossPlatformDatabaseHelper _dbHelper = CrossPlatformDatabaseHelper.instance;

  Future<String> exportAllDataToExcel() async {
    final excel = Excel.createExcel();
    
    // Remove default sheet
    excel.delete('Sheet1');
    
    // Export Notes
    await _exportNotes(excel);
    
    // Export Goals
    await _exportGoals(excel);
    
    // Export Focus Sessions
    await _exportFocusSessions(excel);
    
    // Export Mood Entries
    await _exportMoodEntries(excel);
    
    // Save file
    final directory = await getApplicationDocumentsDirectory();
    final fileName = 'daily_notes_export_${DateTime.now().millisecondsSinceEpoch}.xlsx';
    final filePath = '${directory.path}/$fileName';
    
    final fileBytes = excel.save();
    if (fileBytes != null) {
      final file = File(filePath);
      await file.writeAsBytes(fileBytes);
      return filePath;
    }
    
    throw Exception('Failed to create Excel file');
  }

  Future<void> _exportNotes(Excel excel) async {
    final notes = await _dbHelper.getAllNotes();
    final sheet = excel['Notes'];
    
    // Headers
    sheet.cell(CellIndex.indexByString('A1')).value = TextCellValue('ID');
    sheet.cell(CellIndex.indexByString('B1')).value = TextCellValue('Content');
    sheet.cell(CellIndex.indexByString('C1')).value = TextCellValue('Date');
    sheet.cell(CellIndex.indexByString('D1')).value = TextCellValue('Category');
    sheet.cell(CellIndex.indexByString('E1')).value = TextCellValue('Status');
    sheet.cell(CellIndex.indexByString('F1')).value = TextCellValue('Created At');
    
    // Data
    for (int i = 0; i < notes.length; i++) {
      final note = notes[i];
      final row = i + 2;
      
      sheet.cell(CellIndex.indexByString('A$row')).value = IntCellValue(note.id ?? 0);
      sheet.cell(CellIndex.indexByString('B$row')).value = TextCellValue(note.content);
      sheet.cell(CellIndex.indexByString('C$row')).value = TextCellValue(note.date.toIso8601String());
      sheet.cell(CellIndex.indexByString('D$row')).value = TextCellValue(note.category.name);
      sheet.cell(CellIndex.indexByString('E$row')).value = TextCellValue(note.status.name);
      sheet.cell(CellIndex.indexByString('F$row')).value = TextCellValue(note.createdAt.toIso8601String());
    }
  }

  Future<void> _exportGoals(Excel excel) async {
    final goals = await _dbHelper.getAllGoals();
    final sheet = excel['Goals'];
    
    // Headers
    sheet.cell(CellIndex.indexByString('A1')).value = TextCellValue('ID');
    sheet.cell(CellIndex.indexByString('B1')).value = TextCellValue('Title');
    sheet.cell(CellIndex.indexByString('C1')).value = TextCellValue('Description');
    sheet.cell(CellIndex.indexByString('D1')).value = TextCellValue('Duration');
    sheet.cell(CellIndex.indexByString('E1')).value = TextCellValue('Start Date');
    sheet.cell(CellIndex.indexByString('F1')).value = TextCellValue('End Date');
    sheet.cell(CellIndex.indexByString('G1')).value = TextCellValue('Progress %');
    sheet.cell(CellIndex.indexByString('H1')).value = TextCellValue('Comments');
    
    // Data
    for (int i = 0; i < goals.length; i++) {
      final goal = goals[i];
      final row = i + 2;
      
      sheet.cell(CellIndex.indexByString('A$row')).value = IntCellValue(goal.id);
      sheet.cell(CellIndex.indexByString('B$row')).value = TextCellValue(goal.title);
      sheet.cell(CellIndex.indexByString('C$row')).value = TextCellValue(goal.description);
      sheet.cell(CellIndex.indexByString('D$row')).value = TextCellValue(goal.duration.name);
      sheet.cell(CellIndex.indexByString('E$row')).value = TextCellValue(goal.startDate.toIso8601String());
      sheet.cell(CellIndex.indexByString('F$row')).value = TextCellValue(goal.endDate.toIso8601String());
      sheet.cell(CellIndex.indexByString('G$row')).value = DoubleCellValue(goal.progressPercentage);
      sheet.cell(CellIndex.indexByString('H$row')).value = TextCellValue(goal.comments);
    }
    
    // Export Goal Steps in separate sheet
    final stepsSheet = excel['Goal Steps'];
    stepsSheet.cell(CellIndex.indexByString('A1')).value = TextCellValue('Goal ID');
    stepsSheet.cell(CellIndex.indexByString('B1')).value = TextCellValue('Goal Title');
    stepsSheet.cell(CellIndex.indexByString('C1')).value = TextCellValue('Step Description');
    stepsSheet.cell(CellIndex.indexByString('D1')).value = TextCellValue('Completed');
    stepsSheet.cell(CellIndex.indexByString('E1')).value = TextCellValue('Completed Date');
    
    int stepRow = 2;
    for (final goal in goals) {
      for (final step in goal.steps) {
        stepsSheet.cell(CellIndex.indexByString('A$stepRow')).value = IntCellValue(goal.id);
        stepsSheet.cell(CellIndex.indexByString('B$stepRow')).value = TextCellValue(goal.title);
        stepsSheet.cell(CellIndex.indexByString('C$stepRow')).value = TextCellValue(step.description);
        stepsSheet.cell(CellIndex.indexByString('D$stepRow')).value = TextCellValue(step.isCompleted ? 'Yes' : 'No');
        stepsSheet.cell(CellIndex.indexByString('E$stepRow')).value = TextCellValue(
          step.completedDate?.toIso8601String() ?? ''
        );
        stepRow++;
      }
    }
  }

  Future<void> _exportFocusSessions(Excel excel) async {
    // This is a placeholder - you'll need to implement FocusSessionService.getAllSessions()
    final sheet = excel['Focus Sessions'];
    
    // Headers
    sheet.cell(CellIndex.indexByString('A1')).value = TextCellValue('ID');
    sheet.cell(CellIndex.indexByString('B1')).value = TextCellValue('Type');
    sheet.cell(CellIndex.indexByString('C1')).value = TextCellValue('Duration (min)');
    sheet.cell(CellIndex.indexByString('D1')).value = TextCellValue('Start Time');
    sheet.cell(CellIndex.indexByString('E1')).value = TextCellValue('End Time');
    sheet.cell(CellIndex.indexByString('F1')).value = TextCellValue('Status');
    sheet.cell(CellIndex.indexByString('G1')).value = TextCellValue('Task Description');
    sheet.cell(CellIndex.indexByString('H1')).value = TextCellValue('Pause Count');
    
    // Add sample data or implement actual data fetching
    sheet.cell(CellIndex.indexByString('A2')).value = TextCellValue('Focus sessions data will be available soon');
  }

  Future<void> _exportMoodEntries(Excel excel) async {
    // This is a placeholder - you'll need to implement MoodService.getAllEntries()
    final sheet = excel['Mood Entries'];
    
    // Headers
    sheet.cell(CellIndex.indexByString('A1')).value = TextCellValue('ID');
    sheet.cell(CellIndex.indexByString('B1')).value = TextCellValue('Date');
    sheet.cell(CellIndex.indexByString('C1')).value = TextCellValue('Mood');
    sheet.cell(CellIndex.indexByString('D1')).value = TextCellValue('Note');
    sheet.cell(CellIndex.indexByString('E1')).value = TextCellValue('Created At');
    
    // Add sample data or implement actual data fetching
    sheet.cell(CellIndex.indexByString('A2')).value = TextCellValue('Mood entries data will be available soon');
  }

  Future<bool> importDataFromExcel() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
      );
      
      if (result != null && result.files.single.path != null) {
        final filePath = result.files.single.path!;
        final bytes = await File(filePath).readAsBytes();
        final excel = Excel.decodeBytes(bytes);
        
        // Import Notes
        if (excel.tables.containsKey('Notes')) {
          await _importNotes(excel.tables['Notes']!);
        }
        
        // Import Goals
        if (excel.tables.containsKey('Goals')) {
          await _importGoals(excel.tables['Goals']!);
        }
        
        return true;
      }
      
      return false;
    } catch (e) {
      print('Import error: $e');
      return false;
    }
  }

  Future<void> _importNotes(Sheet sheet) async {
    // Skip header row
    for (int row = 1; row < sheet.maxRows; row++) {
      try {
        final contentCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row));
        final dateCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: row));
        final categoryCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: row));
        final statusCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: row));
        
        if (contentCell.value != null && dateCell.value != null) {
          // Create categories if they don't exist
          final categories = await _dbHelper.getCategories();
          final categoryName = categoryCell.value?.toString() ?? 'General';
          
          var category = categories.firstWhere(
            (cat) => cat.name == categoryName,
            orElse: () => categories.first, // Use first category as fallback
          );
          
          // Parse status
          NoteStatus status = NoteStatus.newNote;
          try {
            final statusStr = statusCell.value?.toString();
            if (statusStr != null) {
              status = NoteStatus.values.firstWhere(
                (s) => s.name == statusStr,
                orElse: () => NoteStatus.newNote,
              );
            }
          } catch (e) {
            // Use default status if parsing fails
          }
          
          final note = Note(
            content: contentCell.value.toString(),
            date: DateTime.parse(dateCell.value.toString()),
            category: category,
            status: status,
            createdAt: DateTime.now(),
          );
          
          await _dbHelper.createNote(note);
        }
      } catch (e) {
        print('Error importing note at row $row: $e');
        // Continue with next row
      }
    }
  }

  Future<void> _importGoals(Sheet sheet) async {
    // Implementation for importing goals
    print('Goal import functionality to be implemented');
  }

  Future<String?> showSaveDialog() async {
    if (kIsWeb) {
      // For web, we can't save to arbitrary locations
      return null;
    }
    
    final result = await FilePicker.platform.saveFile(
      dialogTitle: 'Save Excel Export',
      fileName: 'daily_notes_export_${DateTime.now().millisecondsSinceEpoch}.xlsx',
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
    );
    
    return result;
  }
}