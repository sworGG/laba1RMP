import 'package:flutter/material.dart';
import 'dart:math' as math;

void main() {
  runApp(CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String display = '0';
  String prevExpression = '';
  double num1 = 0;
  String op = '';
  bool needReset = false;
  String? lastPressed;

  static const Color btnDigit = Color(0xFF2D2D2D);
  static const Color btnDigitPress = Color(0xFF505050);
  static const Color btnOp = Color(0xFF00897B);
  static const Color btnOpPress = Color(0xFF4DB6AC);
  static const Color btnSpec = Color(0xFF424242);
  static const Color btnSpecPress = Color(0xFF616161);
  static const Color btnEq = Color(0xFFFF7043);
  static const Color btnEqPress = Color(0xFFFFAB91);

  void _onDigitPressed(String digit) {
    setState(() {
      if (needReset || display == '0') {
        display = digit;
        needReset = false;
      } else {
        if (display.length < 15) {
          display += digit;
        }
      }
    });
  }

  void _onDecimalPressed() {
    setState(() {
      if (needReset) {
        display = '0.';
        needReset = false;
      } else if (!display.contains('.')) {
        display += '.';
      }
    });
  }

  void _onOperationPressed(String operation) {
    setState(() {
      if (op.isNotEmpty && !needReset) {
        _calculate();
      }
      num1 = double.tryParse(display) ?? 0;
      op = operation;
      prevExpression = '$display $operation';
      needReset = true;
    });
  }

  void _calculate() {
    if (op.isEmpty) return;

    double num2 = double.tryParse(display) ?? 0;
    double result = 0;
    String errMsg = '';

    switch (op) {
      case '+':
        result = num1 + num2;
        break;
      case '-':
        result = num1 - num2;
        break;
      case '×':
        result = num1 * num2;
        break;
      case '÷':
        if (num2 == 0) {
          errMsg = 'Ошибка: на ноль';
        } else {
          result = num1 / num2;
        }
        break;
      case '^':
        if (num1 == 0 && num2 < 0) {
          errMsg = 'Ошибка: ноль в степени';
        } else if (num1 < 0 && num2 != num2.roundToDouble()) {
          errMsg = 'Ошибка: отриц. основание';
        } else {
          result = math.pow(num1, num2).toDouble();
          if (result.isInfinite) {
            errMsg = 'Ошибка: большое число';
          } else if (result.isNaN) {
            errMsg = 'Ошибка: неправильная операция';
          }
        }
        break;
    }

    setState(() {
      if (errMsg.isNotEmpty) {
        display = errMsg;
      } else {
        if (result == result.roundToDouble() && result.abs() < 1e15) {
          display = result.toInt().toString();
        } else {
          display = result.toStringAsPrecision(10)
              .replaceAll(RegExp(r'0+$'), '')
              .replaceAll(RegExp(r'\.$'), '');
        }
      }
      prevExpression = '';
      op = '';
      needReset = true;
    });
  }

  void _onEqualsPressed() {
    _calculate();
  }

  void _onClearPressed() {
    setState(() {
      display = '0';
      prevExpression = '';
      num1 = 0;
      op = '';
      needReset = false;
    });
  }

  void _onClearEntryPressed() {
    setState(() {
      display = '0';
    });
  }

  void _onBackspacePressed() {
    setState(() {
      if (display.length > 1 && !display.startsWith('Ошибка')) {
        display = display.substring(0, display.length - 1);
      } else {
        display = '0';
      }
    });
  }

  void _onPercentPressed() {
    setState(() {
      double value = double.tryParse(display) ?? 0;
      if (op.isNotEmpty) {
        value = num1 * value / 100;
      } else {
        value = value / 100;
      }
      display = _formatRes(value);
    });
  }

  void _onNegatePressed() {
    setState(() {
      if (display != '0' && !display.startsWith('Ошибка')) {
        if (display.startsWith('-')) {
          display = display.substring(1);
        } else {
          display = '-$display';
        }
      }
    });
  }

  String _formatRes(double val) {
    if (val == val.roundToDouble() && val.abs() < 1e15) {
      return val.toInt().toString();
    }
    return val.toStringAsPrecision(10)
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
  }

  Widget _buildButton({
    required String txt,
    required VoidCallback onPressed,
    required Color bgColor,
    required Color pressColor,
    Color textColor = Colors.white,
    int flex = 1,
  }) {
    bool pressed = lastPressed == txt;

    return Expanded(
      flex: flex,
      child: Padding(
        padding: EdgeInsets.all(4.0),
        child: GestureDetector(
          onTapDown: (_) {
            setState(() {
              lastPressed = txt;
            });
          },
          onTapUp: (_) {
            setState(() {
              lastPressed = null;
            });
            onPressed();
          },
          onTapCancel: () {
            setState(() {
              lastPressed = null;
            });
          },
          child: AnimatedContainer(
            duration: Duration(milliseconds: 100),
            decoration: BoxDecoration(
              color: pressed ? pressColor : bgColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: pressed
                  ? []
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
            ),
            child: Center(
              child: Text(
                txt,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF1A1A1A),
      appBar: AppBar(
        backgroundColor: Color(0xFF1A1A1A),
        title: Text(
          'Calculator',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w300,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 2,
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (prevExpression.isNotEmpty)
                      Text(
                        prevExpression,
                        style: TextStyle(
                          fontSize: 24,
                          color: Colors.grey[500],
                        ),
                      ),
                    SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        display,
                        style: TextStyle(
                          fontSize: display.startsWith('Ошибка') ? 28 : 56,
                          fontWeight: FontWeight.w300,
                          color: display.startsWith('Ошибка')
                              ? Colors.redAccent
                              : Colors.white,
                        ),
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Container(
              height: 1,
              margin: EdgeInsets.symmetric(horizontal: 16),
              color: Colors.grey[800],
            ),

            Expanded(
              flex: 5,
              child: Padding(
                padding: EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          _buildButton(
                            txt: 'C',
                            onPressed: _onClearPressed,
                            bgColor: btnSpec,
                            pressColor: btnSpecPress,
                            textColor: Colors.redAccent,
                          ),
                          _buildButton(
                            txt: 'CE',
                            onPressed: _onClearEntryPressed,
                            bgColor: btnSpec,
                            pressColor: btnSpecPress,
                            textColor: Colors.orangeAccent,
                          ),
                          _buildButton(
                            txt: '⌫',
                            onPressed: _onBackspacePressed,
                            bgColor: btnSpec,
                            pressColor: btnSpecPress,
                          ),
                          _buildButton(
                            txt: '÷',
                            onPressed: () => _onOperationPressed('÷'),
                            bgColor: btnOp,
                            pressColor: btnOpPress,
                          ),
                        ],
                      ),
                    ),

                    Expanded(
                      child: Row(
                        children: [
                          _buildButton(
                            txt: '7',
                            onPressed: () => _onDigitPressed('7'),
                            bgColor: btnDigit,
                            pressColor: btnDigitPress,
                          ),
                          _buildButton(
                            txt: '8',
                            onPressed: () => _onDigitPressed('8'),
                            bgColor: btnDigit,
                            pressColor: btnDigitPress,
                          ),
                          _buildButton(
                            txt: '9',
                            onPressed: () => _onDigitPressed('9'),
                            bgColor: btnDigit,
                            pressColor: btnDigitPress,
                          ),
                          _buildButton(
                            txt: '×',
                            onPressed: () => _onOperationPressed('×'),
                            bgColor: btnOp,
                            pressColor: btnOpPress,
                          ),
                        ],
                      ),
                    ),

                    Expanded(
                      child: Row(
                        children: [
                          _buildButton(
                            txt: '4',
                            onPressed: () => _onDigitPressed('4'),
                            bgColor: btnDigit,
                            pressColor: btnDigitPress,
                          ),
                          _buildButton(
                            txt: '5',
                            onPressed: () => _onDigitPressed('5'),
                            bgColor: btnDigit,
                            pressColor: btnDigitPress,
                          ),
                          _buildButton(
                            txt: '6',
                            onPressed: () => _onDigitPressed('6'),
                            bgColor: btnDigit,
                            pressColor: btnDigitPress,
                          ),
                          _buildButton(
                            txt: '-',
                            onPressed: () => _onOperationPressed('-'),
                            bgColor: btnOp,
                            pressColor: btnOpPress,
                          ),
                        ],
                      ),
                    ),

                    Expanded(
                      child: Row(
                        children: [
                          _buildButton(
                            txt: '1',
                            onPressed: () => _onDigitPressed('1'),
                            bgColor: btnDigit,
                            pressColor: btnDigitPress,
                          ),
                          _buildButton(
                            txt: '2',
                            onPressed: () => _onDigitPressed('2'),
                            bgColor: btnDigit,
                            pressColor: btnDigitPress,
                          ),
                          _buildButton(
                            txt: '3',
                            onPressed: () => _onDigitPressed('3'),
                            bgColor: btnDigit,
                            pressColor: btnDigitPress,
                          ),
                          _buildButton(
                            txt: '+',
                            onPressed: () => _onOperationPressed('+'),
                            bgColor: btnOp,
                            pressColor: btnOpPress,
                          ),
                        ],
                      ),
                    ),

                    Expanded(
                      child: Row(
                        children: [
                          _buildButton(
                            txt: '±',
                            onPressed: _onNegatePressed,
                            bgColor: btnSpec,
                            pressColor: btnSpecPress,
                          ),
                          _buildButton(
                            txt: '0',
                            onPressed: () => _onDigitPressed('0'),
                            bgColor: btnDigit,
                            pressColor: btnDigitPress,
                          ),
                          _buildButton(
                            txt: '.',
                            onPressed: _onDecimalPressed,
                            bgColor: btnDigit,
                            pressColor: btnDigitPress,
                          ),
                          _buildButton(
                            txt: '^',
                            onPressed: () => _onOperationPressed('^'),
                            bgColor: btnOp,
                            pressColor: btnOpPress,
                          ),
                        ],
                      ),
                    ),

                    Expanded(
                      child: Row(
                        children: [
                          _buildButton(
                            txt: '%',
                            onPressed: _onPercentPressed,
                            bgColor: btnSpec,
                            pressColor: btnSpecPress,
                          ),
                          _buildButton(
                            txt: '=',
                            onPressed: _onEqualsPressed,
                            bgColor: btnEq,
                            pressColor: btnEqPress,
                            flex: 3,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


