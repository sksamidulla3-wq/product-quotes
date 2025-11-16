import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// --- Data Models ---
// Represents a single line item in the quote.
class LineItem {
  String description;
  int quantity;
  double rate;
  double discount; // A fixed value, not a percentage
  double taxPercent; // Tax as a percentage (e.g., 5.0 for 5%)

  LineItem({
    this.description = '',
    this.quantity = 1,
    this.rate = 0.0,
    this.discount = 0.0,
    this.taxPercent = 0.0,
  });

  // Calculation for a single line item's total
  double get total {
    final discountedRate = rate - discount;
    final itemTotal = discountedRate * quantity;
    final taxAmount = itemTotal * (taxPercent / 100);
    return itemTotal + taxAmount;
  }
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Product Quote Builder',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const QuoteBuilderPage(),
    );
  }
}

class QuoteBuilderPage extends StatefulWidget {
  const QuoteBuilderPage({super.key});

  @override
  State<QuoteBuilderPage> createState() => _QuoteBuilderPageState();
}

class _QuoteBuilderPageState extends State<QuoteBuilderPage> {
  // --- State Variables ---
  final _clientNameController = TextEditingController();
  final _clientAddressController = TextEditingController();
  final _referenceController = TextEditingController();

  final List<LineItem> _items = [LineItem()]; // Start with one empty item
  final _currencyFormat =
  NumberFormat.currency(locale: 'en_US', symbol: '\$');

  // --- Business Logic ---
  void _addItem() {
    setState(() {
      _items.add(LineItem());
    });
  }

  void _removeItem(int index) {
    setState(() {
      if (_items.length > 1) {
        _items.removeAt(index);
      }
    });
  }

  void _updateItem(int index, LineItem item) {
    setState(() {
      _items[index] = item;
    });
  }

  double get _subtotal {
    return _items.fold(0.0, (sum, item) => sum + item.total);
    // In a real scenario, you might want to separate subtotal (pre-tax) and total tax
  }

  double get _grandTotal => _subtotal; // For this setup, grand total is the subtotal

  @override
  void dispose() {
    // Clean up controllers
    _clientNameController.dispose();
    _clientAddressController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  // --- UI ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Quote Builder'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildClientInfoSection(),
            const SizedBox(height: 24),
            _buildLineItemsSection(),
            const SizedBox(height: 24),
            _buildTotalsSection(),
            const SizedBox(height: 32),
            Center(
              child: ElevatedButton.icon(
                onPressed: _addItem,
                icon: const Icon(Icons.add),
                label: const Text('Add Item'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClientInfoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Client Information', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              controller: _clientNameController,
              decoration: const InputDecoration(labelText: 'Client Name', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _clientAddressController,
              decoration: const InputDecoration(labelText: 'Address', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _referenceController,
              decoration: const InputDecoration(labelText: 'Reference #', border: OutlineInputBorder()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLineItemsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Products / Services', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _items.length,
          itemBuilder: (context, index) {
            return LineItemWidget(
              key: ValueKey(_items[index]), // Important for stateful updates
              item: _items[index],
              onChanged: (updatedItem) => _updateItem(index, updatedItem),
              onRemove: () => _removeItem(index),
              isRemoveEnabled: _items.length > 1,
            );
          },
        ),
      ],
    );
  }

  Widget _buildTotalsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Quote Summary', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            _buildTotalRow('Subtotal (inc. Tax)', _subtotal),
            const Divider(),
            _buildTotalRow('Grand Total', _grandTotal, isGrandTotal: true),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalRow(String label, double value, {bool isGrandTotal = false}) {
    final style = isGrandTotal
        ? Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)
        : Theme.of(context).textTheme.titleMedium;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(_currencyFormat.format(value), style: style),
        ],
      ),
    );
  }
}

// A dedicated widget for a single line item row
class LineItemWidget extends StatefulWidget {
  final LineItem item;
  final ValueChanged<LineItem> onChanged;
  final VoidCallback onRemove;
  final bool isRemoveEnabled;

  const LineItemWidget({
    super.key,
    required this.item,
    required this.onChanged,
    required this.onRemove,
    this.isRemoveEnabled = false,
  });

  @override
  _LineItemWidgetState createState() => _LineItemWidgetState();
}

class _LineItemWidgetState extends State<LineItemWidget> {
  late final TextEditingController _descriptionController;
  late final TextEditingController _quantityController;
  late final TextEditingController _rateController;
  late final TextEditingController _discountController;
  late final TextEditingController _taxController;

  @override
  void initState() {
    super.initState();
    _descriptionController = TextEditingController(text: widget.item.description);
    _quantityController = TextEditingController(text: widget.item.quantity.toString());
    _rateController = TextEditingController(text: widget.item.rate.toString());
    _discountController = TextEditingController(text: widget.item.discount.toString());
    _taxController = TextEditingController(text: widget.item.taxPercent.toString());
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _quantityController.dispose();
    _rateController.dispose();
    _discountController.dispose();
    _taxController.dispose();
    super.dispose();
  }

  void _triggerChanged() {
    widget.onChanged(
      LineItem(
        description: _descriptionController.text,
        quantity: int.tryParse(_quantityController.text) ?? 1,
        rate: double.tryParse(_rateController.text) ?? 0.0,
        discount: double.tryParse(_discountController.text) ?? 0.0,
        taxPercent: double.tryParse(_taxController.text) ?? 0.0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Product/Service Name'),
              onChanged: (_) => _triggerChanged(),
            ),
            const SizedBox(height: 8),
            // Used LayoutBuilder for responsive row layout
            LayoutBuilder(builder: (context, constraints) {
              if (constraints.maxWidth > 500) { // Wider screen layout
                return Row(
                  children: [
                    _buildTextField('Qty', _quantityController, isExpanded: true),
                    const SizedBox(width: 8),
                    _buildTextField('Rate', _rateController, isExpanded: true),
                    const SizedBox(width: 8),
                    _buildTextField('Discount', _discountController, isExpanded: true),
                    const SizedBox(width: 8),
                    _buildTextField('Tax %', _taxController, isExpanded: true),
                  ],
                );
              } else { // Narrower screen layout
                return Column(
                  children: [
                    Row(
                      children: [
                        _buildTextField('Qty', _quantityController, isExpanded: true),
                        const SizedBox(width: 8),
                        _buildTextField('Rate', _rateController, isExpanded: true),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildTextField('Discount', _discountController, isExpanded: true),
                        const SizedBox(width: 8),
                        _buildTextField('Tax %', _taxController, isExpanded: true),
                      ],
                    )
                  ],
                );
              }
            }),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                icon: Icon(Icons.delete_outline, color: widget.isRemoveEnabled ? Colors.redAccent : Colors.grey),
                onPressed: widget.isRemoveEnabled ? widget.onRemove : null,
                tooltip: 'Remove Item',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, {bool isExpanded = false}) {
    final field = TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label),
      onChanged: (_) => _triggerChanged(),
    );
    return isExpanded ? Expanded(child: field) : field;
  }
}
