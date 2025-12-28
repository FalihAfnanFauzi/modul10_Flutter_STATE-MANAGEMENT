import 'package:flutter_bloc/flutter_bloc.dart';
import 'calculator_state.dart';

class CalculatorCubit extends Cubit<CalculatorState> {
  CalculatorCubit() : super(const CalculatorState());

  // Input Angka atau Operator
  void input(String value) {
    // Validasi: Operator tidak boleh berurutan
    if (isOperator(value) && state.expression.isNotEmpty) {
      if (isOperator(state.expression[state.expression.length - 1])) {
        emit(state.copyWith(error: "Operator tidak boleh berurutan"));
        return; // Stop eksekusi
      }
    }
    emit(state.copyWith(expression: state.expression + value, error: null));
  }

  bool isOperator(String v) {
    return v == "+" || v == "-" || v == "x" || v == "÷";
  }

  // Hapus 1 karakter (Backspace)
  void backspace() {
    if (state.expression.isNotEmpty) {
      emit(state.copyWith(
        expression: state.expression.substring(0, state.expression.length - 1),
        error: null,
      ));
    }
  }

  // Bersihkan layar (C)
  void clear() {
    emit(state.copyWith(expression: "", result: "", error: null));
  }

  // Hitung Hasil (=)
  void calculate() {
    String exp = state.expression;
    if (exp.isEmpty) {
      emit(state.copyWith(error: "Ekspresi kosong"));
      return;
    }
    if (isOperator(exp[exp.length - 1])) {
      emit(state.copyWith(error: "Ekspresi tidak lengkap"));
      return;
    }

    // Ubah simbol visual ke simbol matematika program
    String converted = exp.replaceAll("x", "*").replaceAll("÷", "/");

    try {
      double result = _evaluate(converted);
      String hasil = _formatResult(result);
      
      // Tambah ke riwayat
      List<String> newHistory = List.from(state.history)..add("$exp = $hasil");

      emit(state.copyWith(
        result: hasil,
        expression: "", // Reset ekspresi setelah hitung (opsional)
        history: newHistory,
        error: null,
      ));
    } catch (e) {
      emit(state.copyWith(error: "Kesalahan perhitungan"));
    }
  }

  // Logika Matematika Sederhana (Rekursif)
  double _evaluate(String expression) {
    expression = expression.replaceAll(' ', '');
    if (expression.contains('/0')) throw Exception('Division by zero');
    return _parseExpression(expression);
  }

  double _parseExpression(String expression) {
    // 1. Handle Penjumlahan & Pengurangan (Prioritas Rendah)
    for (int i = expression.length - 1; i >= 0; i--) {
      if (expression[i] == '+' && i > 0) {
        double left = _parseExpression(expression.substring(0, i));
        double right = _parseExpression(expression.substring(i + 1));
        return left + right;
      }
      if (expression[i] == '-' && i > 0) {
        double left = _parseExpression(expression.substring(0, i));
        double right = _parseExpression(expression.substring(i + 1));
        return left - right;
      }
    }

    // 2. Handle Perkalian & Pembagian (Prioritas Tinggi)
    for (int i = expression.length - 1; i >= 0; i--) {
      if (expression[i] == '*' && i > 0) {
        double left = _parseExpression(expression.substring(0, i));
        double right = _parseExpression(expression.substring(i + 1));
        return left * right;
      }
      if (expression[i] == '/' && i > 0) {
        double left = _parseExpression(expression.substring(0, i));
        double right = _parseExpression(expression.substring(i + 1));
        return left / right;
      }
    }

    // 3. Handle Angka Negatif & Parsing
    if (expression.startsWith('-')) {
      return -_parseExpression(expression.substring(1));
    }
    return double.parse(expression);
  }

  String _formatResult(double result) {
    if (result == result.toInt()) {
      return result.toInt().toString();
    }
    return result.toStringAsFixed(6).replaceFirst(RegExp(r'\.?0*$'), '');
  }

  void clearHistory() {
    emit(state.copyWith(history: []));
  }
}