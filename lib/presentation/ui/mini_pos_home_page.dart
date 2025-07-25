import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mini_pos_checkout_core/src/catalog/catalog_bloc.dart';
import 'package:mini_pos_checkout_core/src/cart/cart_bloc.dart';
import 'package:mini_pos_checkout_core/src/util/money_extension.dart';
import 'package:mini_pos_checkout_core/src/cart/receipt.dart';
import 'package:mini_pos_checkout_core/src/cart/models.dart';
import 'package:mini_pos_checkout_core/src/catalog/item.dart';

/// The main home page for the Mini-POS demo UI.
class MiniPosHomePage extends StatelessWidget {
  const MiniPosHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text('Mini-POS Demo'),
        backgroundColor: Colors.deepPurple.shade100,
        foregroundColor: Colors.deepPurple.shade900,
        elevation: 0,
      ),
      body: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool isWide = constraints.maxWidth >= 600;
          if (isWide) {
            return const Row(
              children: <Widget>[
                Expanded(child: CatalogSection()),
                Expanded(child: CartSection()),
              ],
            );
          } else {
            return ListView(
              children: const <Widget>[
                CatalogSection(),
                Divider(height: 32, thickness: 2),
                CartSection(),
              ],
            );
          }
        },
      ),
    );
  }
}

/// Catalog section widget.
class CatalogSection extends StatelessWidget {
  const CatalogSection({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: BlocBuilder<CatalogBloc, CatalogState>(
        builder: (BuildContext context, CatalogState state) {
          if (state is CatalogLoaded) {
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              separatorBuilder: (BuildContext context, int index) => const Divider(height: 24),
              itemCount: state.items.length + 1,
              itemBuilder: (BuildContext context, int idx) {
                if (idx == 0) {
                  return const Padding(
                    padding: EdgeInsets.only(bottom: 8.0),
                    child: Text('Catalog', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
                  );
                }
                final Item item = state.items[idx - 1];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                  title: Text(
                    item.name,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text('Price: ${item.price.asMoney}'),
                  trailing: ElevatedButton.icon(
                    icon: const Icon(Icons.add_shopping_cart),
                    label: const Text('Add'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple.shade50,
                      foregroundColor: Colors.deepPurple.shade900,
                      elevation: 0,
                    ),
                    onPressed: () => context.read<CartBloc>().add(AddItem(item)),
                  ),
                );
              },
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}

/// Cart section widget.
class CartSection extends StatelessWidget {
  const CartSection({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF8F5FF),
      child: BlocBuilder<CartBloc, CartState>(
        builder: (BuildContext context, CartState state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text('Cart', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
              ),
              if (state.lines.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(child: Text('Cart is empty', style: TextStyle(color: Colors.grey))),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 10),
                  itemCount: state.lines.length,
                  itemBuilder: (BuildContext context, int idx) {
                    final CartLine line = state.lines[idx];
                    return Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(line.item.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16), overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 4),
                                  Text('Unit: ${line.item.price.asMoney}  |  Qty: ${line.qty}  |  Discount: ${(line.discount * 100).toStringAsFixed(0)}%', style: const TextStyle(fontSize: 13)),
                                  const SizedBox(height: 4),
                                  Text('Line Total: ${(line.lineNet).asMoney}', style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.deepPurple)),
                                ],
                              ),
                            ),
                            Column(
                              children: <Widget>[
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    IconButton(
                                      icon: const Icon(Icons.remove),
                                      onPressed: () => context.read<CartBloc>().add(ChangeQty(line.item.id, line.qty - 1)),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.add),
                                      onPressed: () => context.read<CartBloc>().add(ChangeQty(line.item.id, line.qty + 1)),
                                    ),
                                  ],
                                ),
                                IconButton(
                                  icon: const Icon(Icons.percent),
                                  tooltip: 'Set Discount',
                                  onPressed: () async {
                                    double value = line.discount * 100;
                                    final double? discount = await showDialog<double>(
                                      context: context,
                                      builder: (BuildContext context) {
                                        return AlertDialog(
                                          title: const Text('Set Discount (%)'),
                                          content: TextField(
                                            keyboardType: TextInputType.number,
                                            decoration: const InputDecoration(hintText: 'Discount %'),
                                            onChanged: (String v) => value = double.tryParse(v) ?? 0,
                                            controller: TextEditingController(text: value.toStringAsFixed(0)),
                                          ),
                                          actions: <Widget>[
                                            TextButton(
                                              onPressed: () => Navigator.pop(context, value / 100),
                                              child: const Text('OK'),
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                    if (discount != null) {
                                      context.read<CartBloc>().add(ChangeDiscount(line.item.id, discount.clamp(0, 1)));
                                    }
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete),
                                  tooltip: 'Remove',
                                  onPressed: () => context.read<CartBloc>().add(RemoveItem(line.item.id)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Card(
                  color: Colors.deepPurple.shade50,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            const Expanded(child: Text('Subtotal:', style: TextStyle(fontWeight: FontWeight.w500))),
                            Text(state.totals.subtotal.asMoney, style: const TextStyle(fontWeight: FontWeight.w500)),
                          ],
                        ),
                        Row(
                          children: <Widget>[
                            const Expanded(child: Text('VAT (15%):', style: TextStyle(fontWeight: FontWeight.w500))),
                            Text(state.totals.vat.asMoney, style: const TextStyle(fontWeight: FontWeight.w500)),
                          ],
                        ),
                        const Divider(),
                        Row(
                          children: <Widget>[
                            const Expanded(child: Text('Grand Total:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                            Text(state.totals.grandTotal.asMoney, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.deepPurple)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Clear Cart'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade200,
                          foregroundColor: Colors.deepPurple.shade900,
                          elevation: 0,
                          minimumSize: const Size(0, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                        ),
                        onPressed: () => context.read<CartBloc>().add(const ClearCart()),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.receipt_long),
                        label: const Text('Checkout'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          foregroundColor: Colors.white,
                          elevation: 2,
                          minimumSize: const Size(0, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                        ),
                        onPressed: () {
                          final Receipt receipt = buildReceipt(state, DateTime.now());
                          showDialog<void>(
                            context: context,
                            builder: (BuildContext context) => AlertDialog(
                              title: const Text('Receipt'),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text('Date: ${receipt.header}'),
                                  ...receipt.lines.map((CartLine l) => Text('${l.item.name} x${l.qty} @ ${l.item.price.asMoney} -${(l.discount * 100).toStringAsFixed(0)}%')), 
                                  const Divider(),
                                  Text('Subtotal: ${receipt.totals.subtotal.asMoney}'),
                                  Text('VAT: ${receipt.totals.vat.asMoney}'),
                                  Text('Grand Total: ${receipt.totals.grandTotal.asMoney}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                ],
                              ),
                              actions: const <Widget>[
                                TextButton(
                                  onPressed: null, // Set to null for const, update if needed
                                  child: Text('Close'),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
} 