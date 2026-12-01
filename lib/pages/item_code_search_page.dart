import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:marble_and_granite/Widgets/legacy/item_information_card.dart';
import 'package:marble_and_granite/Widgets/legacy/raw_material_balance_section.dart';
import 'package:marble_and_granite/Widgets/legacy/warehouse_balances_section.dart';

import '../cubit/item_code_search_cubit/item_code_search_cubit.dart';
import '../cubit/item_code_search_cubit/item_code_search_state.dart';
import '../repositories/block_repository.dart';

class ItemCodeSearchPage extends StatefulWidget {
  final String? initialBarcode;

  const ItemCodeSearchPage({super.key, this.initialBarcode});

  @override
  State<ItemCodeSearchPage> createState() => _ItemCodeSearchPageState();
}

class _ItemCodeSearchPageState extends State<ItemCodeSearchPage> {
  static const goldColor = Color(0xffC5A46D);

  late final ItemCodeSearchCubit cubit;

  final TextEditingController itemCodeController = TextEditingController();

  @override
  void initState() {
    super.initState();

    final repository = context.read<BlockRepository>();
    cubit = ItemCodeSearchCubit(repository);

    final barcode = widget.initialBarcode?.trim();

    if (barcode != null && barcode.isNotEmpty) {
      cubit.searchBarcode(barcode);
    }
  }

  @override
  void dispose() {
    itemCodeController.dispose();
    cubit.close();
    super.dispose();
  }

  void _searchItemCode() {
    cubit.searchItemCode(itemCodeController.text);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: cubit,
      child: BlocBuilder<ItemCodeSearchCubit, ItemCodeSearchState>(
        builder: (context, state) {
          final isLoading = state is ItemCodeSearchLoading;

          final errorMessage = state is ItemCodeSearchError
              ? state.message
              : null;

          final item = state is ItemCodeSearchSuccess ? state.item : null;

          return Scaffold(
            appBar: AppBar(
              title: const Text('Search Item Code'),
              backgroundColor: Colors.black,
              foregroundColor: goldColor,
            ),
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.inventory_2, color: goldColor),
                    title: Text('Item Search'),
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Enter Item Code',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: itemCodeController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _searchItemCode(),
                        decoration: const InputDecoration(
                          labelText: 'Item Code',
                          hintText: 'Enter item code',
                          prefixIcon: Icon(Icons.numbers),
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    SizedBox(
                      height: 56,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _searchItemCode,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: goldColor,
                          foregroundColor: Colors.black,
                        ),
                        child: const Text('Search'),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                if (isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(30),
                      child: CircularProgressIndicator(color: goldColor),
                    ),
                  ),

                if (!isLoading && errorMessage != null)
                  Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.error_outline,
                        color: Colors.orange,
                      ),
                      title: Text(errorMessage),
                    ),
                  ),

                if (!isLoading && item != null) ItemInformationCard(item: item),

                if (!isLoading && item != null) ...[
                  const SizedBox(height: 16),

                  WarehouseBalancesSection(balances: item.warehouseBalances),

                  const SizedBox(height: 16),

                  RawMaterialBalanceSection(balance: item.totalOverCompany),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
