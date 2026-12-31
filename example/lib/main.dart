import 'package:flutter/material.dart';
import 'package:iraqi_kit/iraqi_kit.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'iraqi_kit',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF00695C)),
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const ExamplePage(),
    );
  }
}

class ExamplePage extends StatefulWidget {
  const ExamplePage({super.key});

  @override
  State<ExamplePage> createState() => _ExamplePageState();
}

class _ExamplePageState extends State<ExamplePage> {
  final _amount = TextEditingController(text: '1,250,300');
  final _mobile = TextEditingController(text: '٠٧٧٠١٢٣٤٥٦٧');

  @override
  void dispose() {
    _amount.dispose();
    _mobile.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final amount = parseDinar(_amount.text);
    final mobile = IraqiMobile.tryParse(_mobile.text);
    return Scaffold(
      appBar: AppBar(title: const Text('iraqi_kit')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              TextField(
                controller: _amount,
                keyboardType: TextInputType.number,
                inputFormatters: [DinarInputFormatter()],
                decoration: const InputDecoration(
                  labelText: 'المبلغ',
                  suffixText: 'د.ع',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
              if (amount != null) ..._amountResults(amount),
              const SizedBox(height: 32),
              TextField(
                controller: _mobile,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'رقم الموبايل',
                  errorText: mobile == null ? 'رقم غير صحيح' : null,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
              if (mobile != null) ...[
                _Result('للحفظ', mobile.international, ltr: true),
                _Result('للعرض', mobile.formatted, ltr: true),
                _Result('الشركة', mobile.operator?.name ?? 'غير معروفة'),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _amountResults(int amount) {
    final cash = roundToCash(amount);
    final notes = splitIntoNotes(cash)
        .entries
        .map((e) => '${e.value} من فئة ${formatDinar(e.key, symbol: '')}')
        .join('، ');
    return [
      _Result('بالأرقام العربية', formatDinar(amount, arabicDigits: true)),
      _Result('كتابةً', dinarInWords(amount, invoice: true)),
      _Result('نقدًا', formatDinar(cash)),
      if (notes.isNotEmpty) _Result('الأوراق', notes),
    ];
  }
}

class _Result extends StatelessWidget {
  const _Result(this.label, this.value, {this.ltr = false});

  final String label;
  final String value;
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label, style: Theme.of(context).textTheme.labelLarge),
      subtitle: Text(
        value,
        textDirection: ltr ? TextDirection.ltr : null,
        textAlign: TextAlign.right,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }
}
