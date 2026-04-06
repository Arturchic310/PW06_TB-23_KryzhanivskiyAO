import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() {
  runApp(const ElectricLoadApp());
}

class ElectricLoadApp extends StatelessWidget {
  const ElectricLoadApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Electric Load Calculator',
      debugShowCheckedModeBanner: false,
      home: const ElectricLoadScreen(),
    );
  }
}

class ElectricLoadScreen extends StatefulWidget {
  const ElectricLoadScreen({super.key});

  @override
  State<ElectricLoadScreen> createState() => _ElectricLoadScreenState();
}

class _ElectricLoadScreenState extends State<ElectricLoadScreen> {
  final TextEditingController _pnGrinderController =
      TextEditingController(text: '26');
  final TextEditingController _kvPolishController =
      TextEditingController(text: '0.27');
  final TextEditingController _tgSawController =
      TextEditingController(text: '1.62');

  String _resultText = '';

  @override
  void dispose() {
    _pnGrinderController.dispose();
    _kvPolishController.dispose();
    _tgSawController.dispose();
    super.dispose();
  }

  void _calculate() {
    final double? pnGrinder = double.tryParse(
      _pnGrinderController.text.replaceAll(',', '.'),
    );
    final double? kvPolish = double.tryParse(
      _kvPolishController.text.replaceAll(',', '.'),
    );
    final double? tgSaw = double.tryParse(
      _tgSawController.text.replaceAll(',', '.'),
    );

    if (pnGrinder == null || kvPolish == null || tgSaw == null) {
      setState(() {
        _resultText = 'Помилка: введіть коректні числові значення.';
      });
      return;
    }

    final result = calc(pnGrinder, kvPolish, tgSaw);

    setState(() {
      _resultText = '''
Результати розрахунку:
Активне навантаження Pp: ${result.pp.toStringAsFixed(2)} кВт
Реактивне навантаження Qp: ${result.qp.toStringAsFixed(2)} квар
Повна потужність Sp: ${result.sp.toStringAsFixed(2)} кВА
Струм Ip: ${result.ip.toStringAsFixed(2)} А
''';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: AppBar(
        title: const Text('Electric Load Calculator'),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),

            TextField(
              controller: _pnGrinderController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Введіть Pn для шліфувального верстата',
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _kvPolishController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Введіть kv для полірувального верстата',
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _tgSawController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Введіть tg φ для пилки',
              ),
            ),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _calculate,
              child: const Text('Розрахувати'),
            ),
            const SizedBox(height: 24),

            if (_resultText.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                child: Text(
                  _resultText,
                  style: const TextStyle(fontSize: 18),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class EP {
  final int n;
  final double pn;
  final double kv;
  final double tg;

  const EP({
    required this.n,
    required this.pn,
    required this.kv,
    required this.tg,
  });
}

class CalcResult {
  final double pp;
  final double qp;
  final double sp;
  final double ip;

  const CalcResult({
    required this.pp,
    required this.qp,
    required this.sp,
    required this.ip,
  });
}

CalcResult calc(double pnGrinder, double kvPolish, double tgSaw) {
  final List<EP> epList = [
    EP(n: 4, pn: pnGrinder, kv: 0.15, tg: 1.33),
    const EP(n: 2, pn: 14.0, kv: 0.12, tg: 1.00),
    const EP(n: 4, pn: 42.0, kv: 0.15, tg: 1.33),
    EP(n: 1, pn: 36.0, kv: 0.30, tg: tgSaw),
    const EP(n: 1, pn: 20.0, kv: 0.50, tg: 0.75),
    EP(n: 1, pn: 40.0, kv: kvPolish, tg: 1.00),
    const EP(n: 2, pn: 32.0, kv: 0.20, tg: 1.00),
    const EP(n: 1, pn: 20.0, kv: 0.65, tg: 0.75),
  ];

  const double u = 0.38;
  const double kp = 1.25;

  double sumNP = 0;
  double sumNPk = 0;
  double sumNPkTg = 0;
  double sumNP2 = 0;

  for (final ep in epList) {
    final double nPn = ep.n * ep.pn;

    sumNP += nPn;
    sumNPk += nPn * ep.kv;
    sumNPkTg += nPn * ep.kv * ep.tg;
    sumNP2 += math.pow(nPn, 2).toDouble();
  }

  final double kv = sumNPk / sumNP;
  final double ne = (sumNP * sumNP) / sumNP2;

  final double pp = kp * kv * sumNP;
  final double qp = kp * kv * sumNP * (sumNPkTg / sumNPk);
  final double sp = math.sqrt(pp * pp + qp * qp);
  final double ip = sp / (math.sqrt(3) * u);

  debugPrint('Ефективна кількість електроприймачів ne = ${ne.toStringAsFixed(4)}');

  return CalcResult(pp: pp, qp: qp, sp: sp, ip: ip);
}