import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/calculator_cubit.dart';
import '../bloc/calculator_state.dart';
import 'history_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<CalculatorCubit, CalculatorState>(
      listener: (context, state) {
        if (state.error != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Error: ${state.error}")));
        }
      },
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          title: const Text(
            "Kalkulator BLoC",
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.blue[600],
          actions: [
            IconButton(
              icon: const Icon(Icons.history, color: Colors.white),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HistoryPage()),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            _buildDisplay(),
            Expanded(flex: 2, child: _buildButtons(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildDisplay() {
    return Expanded(
      child: BlocBuilder<CalculatorCubit, CalculatorState>(
        builder: (context, state) {
          return Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  state.expression.isEmpty ? "0" : state.expression,
                  style: TextStyle(fontSize: 24, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  state.result.isEmpty ? "0" : state.result,
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildButtons(BuildContext context) {
    final cubit = context.read<CalculatorCubit>();
    final List<String> buttons = [
      "C", "÷", "x", "⌫",
      "7", "8", "9", "-",
      "4", "5", "6", "+",
      "1", "2", "3", "=",
      "0", ".", // Sederhana
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: buttons.length,
        itemBuilder: (context, index) {
          final btn = buttons[index];
          return _buildButton(
            btn,
            onTap: () {
              HapticFeedback.lightImpact();
              if (btn == "=")
                cubit.calculate();
              else if (btn == "C")
                cubit.clear();
              else if (btn == "⌫")
                cubit.backspace();
              else
                cubit.input(btn);
            },
          );
        },
      ),
    );
  }

  Widget _buildButton(String text, {required VoidCallback onTap}) {
    Color getColor() {
      if (text == "=") return Colors.blue[600]!;
      if (["C", "⌫"].contains(text)) return Colors.red[400]!;
      if (["+", "-", "x", "÷"].contains(text)) return Colors.orange[400]!;
      return Colors.white;
    }

    return Material(
      color: getColor(),
      borderRadius: BorderRadius.circular(16),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: ["C", "⌫", "=", "+", "-", "x", "÷"].contains(text)
                  ? Colors.white
                  : Colors.black,
            ),
          ),
        ),
      ),
    );
  }
}
