import 'package:flutter/material.dart';
import 'package:marble_and_granite/Constant/constants.dart';
import 'package:marble_and_granite/Widgets/custom_container_item.dart';
import 'package:marble_and_granite/pages/item_code_search_page.dart';
import 'package:marble_and_granite/pages/scanner_page.dart';
import 'package:marble_and_granite/pages/block_search_page.dart';
import 'package:marble_and_granite/pages/barcode_result_page.dart';
import 'package:marble_and_granite/pages/login_page.dart';
import 'package:marble_and_granite/services/login_storage_service.dart';

class HomePage extends StatefulWidget {
  final String username;

  const HomePage({
    super.key,
    this.username = '',
  });

  static String id = 'HomePage';

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController barcodeController = TextEditingController();
  final LoginStorageService _storageService = LoginStorageService();

  bool isSearching = false;

  // Search for an item using its barcode.
  Future<void> searchStockByBarcode(String barcode) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BarcodeResultPage(
          barcode: barcode,
        ),
      ),
    );
  }

  // Open the barcode scanner.
  Future<void> scanBarcode() async {
    final String? barcode = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => const ScannerPage()),
    );

    if (barcode == null || barcode.trim().isEmpty || !mounted) {
      return;
    }

    await searchStockByBarcode(barcode.trim());
  }

  // Open the manual barcode entry dialog.
  Future<void> manualBarcode() async {
    barcodeController.clear();

    final barcode = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: const Text('Enter Barcode'),
        content: TextField(
          controller: barcodeController,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            hintText: 'Enter product barcode',
            prefixIcon: Icon(Icons.qr_code),
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(
                dialogContext,
                barcodeController.text.trim(),
              );
            },
            child: const Text('Search'),
          ),
        ],
      ),
    );

    if (barcode == null || barcode.isEmpty || !mounted) {
      return;
    }

    await searchStockByBarcode(barcode);
  }

  // Confirm logout, clear saved credentials, and return to Login.
  Future<void> _logout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text(
          'Are you sure you want to log out?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (shouldLogout != true || !mounted) {
      return;
    }

    try {
      await _storageService.clearCredentials();

      if (!mounted) return;

      Navigator.of(context).pushNamedAndRemoveUntil(
        LoginPage.id,
        (route) => false,
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Logout failed: $error'),
        ),
      );
    }
  }

  @override
  void dispose() {
    barcodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 10,
        scrolledUnderElevation: 10,
        shadowColor: Colors.black.withValues(alpha: .5),
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(30),
          ),
        ),
        title: const Text(
          'Marble And Granite',
          style: TextStyle(
            fontFamily: 'Tuffy',
            fontWeight: FontWeight.bold,
            fontSize: 30,
            color: Color(0xffC5A46D),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(
              Icons.logout,
              color: Color(0xffC5A46D),
            ),
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: kImage,
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 10),

                const Text(
                  'Welcome To Our Company',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Geist_Pixel',
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  widget.username.isNotEmpty
                      ? 'Welcome, ${widget.username}'
                      : 'Welcome',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Tuffy',
                    color: Color(0xffC5A46D),
                  ),
                ),

                const SizedBox(height: 12),

                const Padding(
                  padding: EdgeInsets.only(left: 25),
                  child: Text(
                    'Please select the way you want to search',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Geist_Pixel',
                    ),
                  ),
                ),

                const SizedBox(height: 50),

                CustomContainerItem(
                  containerName: 'Scan Barcode',
                  onTap: isSearching ? null : scanBarcode,
                  icon: Icons.qr_code_scanner,
                ),

                if (isSearching) ...[
                  const SizedBox(height: 12),
                  const CircularProgressIndicator(),
                  const SizedBox(height: 8),
                  const Text('Searching product...'),
                ],

                const SizedBox(height: 20),

                CustomContainerItem(
                  containerName: 'Search Block',
                  icon: Icons.numbers,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const BlockSearchPage(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 20),

                CustomContainerItem(
                  containerName: 'Search Item Code',
                  icon: Icons.qr_code_2,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ItemCodeSearchPage(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}