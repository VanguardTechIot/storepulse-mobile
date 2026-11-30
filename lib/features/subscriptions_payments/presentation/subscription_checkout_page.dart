import 'package:flutter/material.dart';
import '../domain/subscription_plan.dart';
import '../../../core/theme/status_colors.dart';

String _planLabel(String code) => switch (code.toUpperCase()) {
  'BASIC' => 'Basic',
  'COMMERCIAL' => 'Commercial',
  'CORPORATE' => 'Corporate',
  _ => code,
};

class SubscriptionCheckoutResult {
  final int galleryId;
  final int monitoredUnitCount;
  final int planId;
  final String billingCycle;

  const SubscriptionCheckoutResult({
    required this.galleryId,
    required this.monitoredUnitCount,
    required this.planId,
    required this.billingCycle,
  });
}

class SubscriptionCheckoutPage extends StatefulWidget {
  final SubscriptionPlan plan;
  final int initialGalleryId;

  const SubscriptionCheckoutPage({
    super.key,
    required this.plan,
    required this.initialGalleryId,
  });

  @override
  State<SubscriptionCheckoutPage> createState() =>
      _SubscriptionCheckoutPageState();
}

class _SubscriptionCheckoutPageState extends State<SubscriptionCheckoutPage> {
  late final TextEditingController _galleryIdController;
  final _unitCountController = TextEditingController(text: '10');

  String _billingCycle = 'MONTHLY';

  @override
  void initState() {
    super.initState();
    _galleryIdController = TextEditingController(
      text: widget.initialGalleryId.toString(),
    );
  }

  @override
  void dispose() {
    _galleryIdController.dispose();
    _unitCountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final price = _billingCycle == 'ANNUAL'
        ? widget.plan.annualPrice
        : widget.plan.monthlyPrice;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final statusColors = Theme.of(context).extension<StatusColors>()!;
    final sectionTitleStyle = textTheme.titleSmall?.copyWith(
      fontWeight: FontWeight.bold,
    );
    final planName = _planLabel(widget.plan.code);

    return Scaffold(
      appBar: AppBar(title: Text('Contratar Plan $planName')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Plan $planName',
                    style: textTheme.labelLarge?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.plan.currency} ${price.toStringAsFixed(2)} / ${_billingCycle == 'ANNUAL' ? 'año' : 'mes'}',
                    style: textTheme.headlineSmall?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.plan.capacityLabel,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _galleryIdController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'ID de la Galería Comercial',
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _unitCountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Cantidad de Locales Comerciales a Monitorear',
                helperText: widget.plan.capacityLabel,
              ),
            ),
            const SizedBox(height: 16),
            Text('Ciclo de Facturación', style: sectionTitleStyle),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'MONTHLY',
                  label: Text('Mensual'),
                  icon: Icon(Icons.calendar_view_month),
                ),
                ButtonSegment(
                  value: 'ANNUAL',
                  label: Text('Anual (Ahorro)'),
                  icon: Icon(Icons.verified_outlined),
                ),
              ],
              selected: {_billingCycle},
              onSelectionChanged: (selection) {
                setState(() {
                  _billingCycle = selection.first;
                });
              },
            ),
            const SizedBox(height: 16),
            Text('Método de Pago', style: sectionTitleStyle),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.lock_outline, color: colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Ingresarás tu tarjeta en la página de pago segura de Stripe. StorePulse no recibe ni almacena los datos de tu tarjeta.',
                    style: textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 50,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: statusColors.success,
                  foregroundColor: colorScheme.onPrimary,
                ),
                onPressed: () {
                  final galleryId =
                      int.tryParse(_galleryIdController.text.trim()) ?? 1;
                  final unitCount =
                      int.tryParse(_unitCountController.text.trim()) ?? 1;

                  Navigator.pop(
                    context,
                    SubscriptionCheckoutResult(
                      galleryId: galleryId,
                      monitoredUnitCount: unitCount,
                      planId: widget.plan.id,
                      billingCycle: _billingCycle,
                    ),
                  );
                },
                icon: const Icon(Icons.open_in_new),
                label: const Text(
                  'Pagar con Stripe',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
