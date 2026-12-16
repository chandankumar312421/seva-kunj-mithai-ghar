import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

final ValueNotifier<bool> isHindiNotifier = ValueNotifier<bool>(true);

String tr(bool hi, String hindi, String english) => hi ? hindi : english;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const SevaKunjApp());
}

class SevaKunjApp extends StatelessWidget {
  const SevaKunjApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isHindiNotifier,
      builder: (context, isHindi, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Seva Kunj Mithai Ghar',
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFFD84315),
              brightness: Brightness.light,
            ),
            scaffoldBackgroundColor: const Color(0xFFFFF8F2),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFFD84315),
              foregroundColor: Colors.white,
              elevation: 2,
            ),
            cardTheme: CardThemeData(
              elevation: 1.5,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          home: StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasData && snapshot.data != null) {
                return HomeShell(user: snapshot.data!);
              }
              return const LoginScreen();
            },
          ),
        );
      },
    );
  }
}

class LanguageToggleButton extends StatelessWidget {
  const LanguageToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isHindiNotifier,
      builder: (context, isHindi, _) {
        return TextButton.icon(
          onPressed: () => isHindiNotifier.value = !isHindi,
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: Colors.white.withOpacity(0.18),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          icon: const Icon(Icons.translate, size: 16),
          label: Text(
            isHindi ? 'EN' : 'हिन्दी',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
        );
      },
    );
  }
}

// ============================================================================
// LOGIN SCREEN
// ============================================================================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  String? _error;

  Future<void> _login() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text.trim();
    final hi = isHindiNotifier.value;

    if (email.isEmpty || pass.isEmpty) {
      setState(() {
        _error = tr(hi, 'कृपया ईमेल और पासवर्ड दोनों डालें।',
            'Please enter both email and password.');
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: pass,
      );
    } on FirebaseAuthException catch (e) {
      setState(() {
        if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
          _error = tr(hi, 'ईमेल या पासवर्ड गलत है।', 'Invalid email or password.');
        } else if (e.code == 'wrong-password') {
          _error = tr(hi, 'पासवर्ड गलत है।', 'Wrong password.');
        } else if (e.code == 'network-request-failed') {
          _error = tr(hi, 'इंटरनेट कनेक्शन जाँचें।', 'Check your internet connection.');
        } else {
          _error = e.message ?? tr(hi, 'लॉगिन में समस्या आई।', 'Login failed.');
        }
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isHindiNotifier,
      builder: (context, hi, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(tr(hi, 'सेवा कुंज मिठाई घर', 'Seva Kunj Mithai Ghar')),
            actions: const [
              Padding(
                padding: EdgeInsets.only(right: 10),
                child: LanguageToggleButton(),
              ),
            ],
          ),
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: const BoxDecoration(
                          color: Color(0xFFFFE0B2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.storefront_rounded,
                          size: 48,
                          color: Color(0xFFD84315),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        tr(hi, 'सेवा कुंज मिठाई घर', 'Seva Kunj Mithai Ghar'),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFBF360C),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tr(hi, 'बिलिंग, स्टॉक और उधार खाता',
                            'Billing, Stock & Udhar Ledger'),
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                      const SizedBox(height: 22),
                      TextField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: tr(hi, 'ईमेल (Email)', 'Email'),
                          hintText: 'owner@sevakunj.com',
                          prefixIcon: const Icon(Icons.email_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _passCtrl,
                        obscureText: _obscure,
                        decoration: InputDecoration(
                          labelText: tr(hi, 'पासवर्ड (Password)', 'Password'),
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(_obscure
                                ? Icons.visibility_off
                                : Icons.visibility),
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: Text(
                            _error!,
                            style: TextStyle(
                                color: Colors.red.shade800, fontSize: 13),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: FilledButton.icon(
                          onPressed: _loading ? null : _login,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFD84315),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: _loading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.login),
                          label: Text(
                            tr(hi, 'लॉगिन करें', 'Login'),
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ============================================================================
// HOME SHELL (OWNER / STAFF ROLE NAVIGATION)
// ============================================================================
class HomeShell extends StatefulWidget {
  final User user;
  const HomeShell({super.key, required this.user});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  bool get isOwner {
    final email = (widget.user.email ?? '').toLowerCase();
    return email.contains('owner') || !email.contains('staff');
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isHindiNotifier,
      builder: (context, hi, _) {
        final pages = <Widget>[
          BillingTab(userEmail: widget.user.email ?? 'user', isOwner: isOwner),
          StockTab(isOwner: isOwner),
          const UdharTab(),
          if (isOwner) const ReportTab(),
        ];

        final safeIndex = _index >= pages.length ? 0 : _index;

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr(hi, 'सेवा कुंज मिठाई घर', 'Seva Kunj Mithai Ghar'),
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.bold),
                ),
                Text(
                  isOwner
                      ? tr(hi, 'मालिक (Owner) मोड', 'Owner Mode')
                      : tr(hi, 'स्टाफ (Staff) मोड', 'Staff Mode'),
                  style: const TextStyle(fontSize: 11, color: Colors.white70),
                ),
              ],
            ),
            actions: [
              const LanguageToggleButton(),
              IconButton(
                tooltip: tr(hi, 'लॉगआउट', 'Logout'),
                icon: const Icon(Icons.logout),
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();
                },
              ),
            ],
          ),
          body: pages[safeIndex],
          bottomNavigationBar: NavigationBar(
            selectedIndex: safeIndex,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.point_of_sale_outlined),
                selectedIcon: const Icon(Icons.point_of_sale),
                label: tr(hi, 'बिलिंग', 'Billing'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.inventory_2_outlined),
                selectedIcon: const Icon(Icons.inventory_2),
                label: tr(hi, 'स्टॉक', 'Stock'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.menu_book_outlined),
                selectedIcon: const Icon(Icons.menu_book),
                label: tr(hi, 'उधार खाता', 'Udhar'),
              ),
              if (isOwner)
                NavigationDestination(
                  icon: const Icon(Icons.bar_chart_outlined),
                  selectedIcon: const Icon(Icons.bar_chart),
                  label: tr(hi, 'रिपोर्ट', 'Report'),
                ),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================================
// CART ITEM MODEL
// ============================================================================
class CartEntry {
  final String itemId;
  final String name;
  final String unit;
  final double rate;
  final double costRate;
  final double quantity;
  final double amount;

  CartEntry({
    required this.itemId,
    required this.name,
    required this.unit,
    required this.rate,
    required this.costRate,
    required this.quantity,
    required this.amount,
  });

  String qtyLabel(bool hi) {
    if (unit == 'kg') {
      if (quantity < 1.0) {
        return '${(quantity * 1000).round()} g';
      }
      return '${quantity.toStringAsFixed(quantity % 1 == 0 ? 0 : 2)} kg';
    }
    return '${quantity.toStringAsFixed(0)} ${tr(hi, 'पीस', 'pcs')}';
  }
}

// ============================================================================
// TAB 1: BILLING TAB (WEIGHT + DIRECT AMOUNT BILLING)
// ============================================================================
class BillingTab extends StatefulWidget {
  final String userEmail;
  final bool isOwner;
  const BillingTab({super.key, required this.userEmail, required this.isOwner});

  @override
  State<BillingTab> createState() => _BillingTabState();
}

class _BillingTabState extends State<BillingTab> {
  String _selectedCat = 'all';
  String _search = '';
  final List<CartEntry> _cart = [];

  double get _cartTotal => _cart.fold(0.0, (sum, e) => sum + e.amount);

  void _openItemSelector(Map<String, dynamic> data, String docId, bool hi) {
    final String name = data['name'] ?? '';
    final String unit = data['unit'] ?? 'kg';
    final double rate = (data['rate'] ?? 0).toDouble();
    final double costRate = (data['costRate'] ?? 0).toDouble();
    final double stock = (data['stock'] ?? 0).toDouble();

    final gramCtrl = TextEditingController(text: unit == 'kg' ? '250' : '1');
    final rupeeCtrl = TextEditingController(
      text: unit == 'kg'
          ? (rate * 0.25).toStringAsFixed(0)
          : rate.toStringAsFixed(0),
    );
    bool updating = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            void setGrams(int g) {
              updating = true;
              gramCtrl.text = g.toString();
              rupeeCtrl.text = ((rate * g) / 1000.0).toStringAsFixed(1);
              updating = false;
              setSheetState(() {});
            }

            void setPieces(int p) {
              updating = true;
              gramCtrl.text = p.toString();
              rupeeCtrl.text = (rate * p).toStringAsFixed(1);
              updating = false;
              setSheetState(() {});
            }

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Chip(
                        label: Text(
                          '₹${rate.toStringAsFixed(0)} / ${unit == 'kg' ? 'kg' : tr(hi, 'पीस', 'pc')}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '${tr(hi, 'उपलब्ध स्टॉक', 'Available Stock')}: ${stock.toStringAsFixed(unit == 'kg' ? 2 : 0)} ${unit == 'kg' ? 'kg' : tr(hi, 'पीस', 'pcs')}',
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                  ),
                  const SizedBox(height: 14),
                  if (unit == 'kg') ...[
                    Text(
                      tr(hi, 'तुरंत वजन चुनें:', 'Quick Weight:'),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [50, 100, 250, 500, 1000].map((g) {
                        return ActionChip(
                          label: Text(g == 1000 ? '1 kg' : '${g}g'),
                          onPressed: () => setGrams(g),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: gramCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: tr(hi, 'वजन (ग्राम में)', 'Weight (grams)'),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onChanged: (val) {
                              if (updating) return;
                              final g = double.tryParse(val) ?? 0;
                              updating = true;
                              rupeeCtrl.text =
                                  ((rate * g) / 1000.0).toStringAsFixed(1);
                              updating = false;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: rupeeCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration: InputDecoration(
                              labelText: tr(hi, 'सीधी कीमत (₹)', 'Amount (₹)'),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onChanged: (val) {
                              if (updating) return;
                              final rs = double.tryParse(val) ?? 0;
                              if (rate > 0) {
                                updating = true;
                                gramCtrl.text =
                                    ((rs / rate) * 1000.0).round().toString();
                                updating = false;
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    Text(
                      tr(hi, 'संख्या चुनें:', 'Quick Quantity:'),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [1, 2, 4, 5, 10].map((p) {
                        return ActionChip(
                          label: Text('$p ${tr(hi, 'पीस', 'pcs')}'),
                          onPressed: () => setPieces(p),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: gramCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: tr(hi, 'मात्रा (पीस)', 'Quantity (pcs)'),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onChanged: (val) {
                              if (updating) return;
                              final p = double.tryParse(val) ?? 0;
                              updating = true;
                              rupeeCtrl.text = (rate * p).toStringAsFixed(1);
                              updating = false;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: rupeeCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration: InputDecoration(
                              labelText: tr(hi, 'कुल रुपये (₹)', 'Total (₹)'),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onChanged: (val) {
                              if (updating) return;
                              final rs = double.tryParse(val) ?? 0;
                              if (rate > 0) {
                                updating = true;
                                gramCtrl.text = (rs / rate).round().toString();
                                updating = false;
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFD84315),
                      ),
                      onPressed: () {
                        final rawQty = double.tryParse(gramCtrl.text) ?? 0;
                        final amt = double.tryParse(rupeeCtrl.text) ?? 0;
                        if (rawQty <= 0 || amt <= 0) return;

                        final finalQty =
                            unit == 'kg' ? (rawQty / 1000.0) : rawQty;

                        setState(() {
                          _cart.add(CartEntry(
                            itemId: docId,
                            name: name,
                            unit: unit,
                            rate: rate,
                            costRate: costRate,
                            quantity: finalQty,
                            amount: amt,
                          ));
                        });
                        Navigator.pop(ctx);
                      },
                      icon: const Icon(Icons.add_shopping_cart),
                      label: Text(
                        tr(hi, 'बिल में जोड़ें', 'Add to Bill'),
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openCheckoutSheet(bool hi) {
    String paymentMode = 'cash';
    final custNameCtrl = TextEditingController();
    final custPhoneCtrl = TextEditingController();
    String? selectedCustomerId;
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 18,
                right: 18,
                top: 18,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 18,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          tr(hi, 'बिल चेकआउट', 'Bill Checkout'),
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '₹${_cartTotal.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFD84315),
                          ),
                        ),
                      ],
                    ),
                    const Divider(),
                    ..._cart.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final item = entry.value;
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(item.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(
                            '${item.qtyLabel(hi)} × ₹${item.rate.toStringAsFixed(0)}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '₹${item.amount.toStringAsFixed(0)}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  color: Colors.red, size: 20),
                              onPressed: () {
                                setState(() => _cart.removeAt(idx));
                                if (_cart.isEmpty) {
                                  Navigator.pop(ctx);
                                } else {
                                  setSheetState(() {});
                                }
                              },
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 10),
                    Text(
                      tr(hi, 'पेमेंट का तरीका चुनें:', 'Payment Mode:'),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<String>(
                      segments: [
                        ButtonSegment(
                          value: 'cash',
                          label: Text(tr(hi, 'नकद', 'Cash')),
                          icon: const Icon(Icons.payments_outlined),
                        ),
                        ButtonSegment(
                          value: 'upi',
                          label: const Text('UPI'),
                          icon: const Icon(Icons.qr_code),
                        ),
                        ButtonSegment(
                          value: 'udhar',
                          label: Text(tr(hi, 'उधार', 'Udhar')),
                          icon: const Icon(Icons.menu_book),
                        ),
                      ],
                      selected: {paymentMode},
                      onSelectionChanged: (s) {
                        setSheetState(() => paymentMode = s.first);
                      },
                    ),
                    const SizedBox(height: 12),
                    if (paymentMode == 'udhar') ...[
                      StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('customers')
                            .orderBy('name')
                            .snapshots(),
                        builder: (context, snap) {
                          final docs = snap.data?.docs ?? [];
                          if (docs.isEmpty) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: DropdownButtonFormField<String>(
                              value: selectedCustomerId,
                              decoration: InputDecoration(
                                labelText: tr(hi, 'पुराना ग्राहक चुनें (या नीचे नया लिखें)',
                                    'Select Existing Customer (or enter new below)'),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              items: [
                                DropdownMenuItem<String>(
                                  value: null,
                                  child: Text(tr(
                                      hi, '+ नया ग्राहक जोड़ें', '+ Add New Customer')),
                                ),
                                ...docs.map((d) {
                                  final m = d.data() as Map<String, dynamic>;
                                  return DropdownMenuItem<String>(
                                    value: d.id,
                                    child: Text(
                                        '${m['name']} (बाकी: ₹${(m['balance'] ?? 0).toStringAsFixed(0)})'),
                                  );
                                }),
                              ],
                              onChanged: (val) {
                                setSheetState(() {
                                  selectedCustomerId = val;
                                  if (val != null) {
                                    final found = docs.firstWhere((e) => e.id == val);
                                    final m = found.data() as Map<String, dynamic>;
                                    custNameCtrl.text = m['name'] ?? '';
                                    custPhoneCtrl.text = m['phone'] ?? '';
                                  } else {
                                    custNameCtrl.clear();
                                    custPhoneCtrl.clear();
                                  }
                                });
                              },
                            ),
                          );
                        },
                      ),
                    ],
                    TextField(
                      controller: custNameCtrl,
                      decoration: InputDecoration(
                        labelText: paymentMode == 'udhar'
                            ? tr(hi, 'ग्राहक का नाम (जरूरी) *',
                                'Customer Name (Required) *')
                            : tr(hi, 'ग्राहक का नाम (वैकल्पिक)',
                                'Customer Name (Optional)'),
                        prefixIcon: const Icon(Icons.person_outline),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: custPhoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: tr(hi, 'मोबाइल नंबर (वैकल्पिक)',
                            'Mobile Number (Optional)'),
                        prefixIcon: const Icon(Icons.phone_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7D32),
                        ),
                        onPressed: saving
                            ? null
                            : () async {
                                final cName = custNameCtrl.text.trim();
                                final cPhone = custPhoneCtrl.text.trim();

                                if (paymentMode == 'udhar' && cName.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(tr(
                                          hi,
                                          'उधार के लिए ग्राहक का नाम लिखना जरूरी है!',
                                          'Customer name is required for Udhar!')),
                                    ),
                                  );
                                  return;
                                }

                                setSheetState(() => saving = true);

                                try {
                                  final db = FirebaseFirestore.instance;
                                  final batch = db.batch();
                                  final now = DateTime.now();
                                  final dateKey =
                                      DateFormat('yyyy-MM-dd').format(now);

                                  double totalCost = 0;
                                  final itemsPayload = _cart.map((e) {
                                    totalCost += e.costRate * e.quantity;
                                    return {
                                      'itemId': e.itemId,
                                      'name': e.name,
                                      'unit': e.unit,
                                      'rate': e.rate,
                                      'quantity': e.quantity,
                                      'amount': e.amount,
                                    };
                                  }).toList();

                                  final totalAmt = _cartTotal;
                                  final profit = totalAmt - totalCost;

                                  final billRef = db.collection('bills').doc();
                                  batch.set(billRef, {
                                    'items': itemsPayload,
                                    'totalAmount': totalAmt,
                                    'totalCost': totalCost,
                                    'profit': profit,
                                    'paymentMode': paymentMode,
                                    'customerName':
                                        cName.isEmpty ? 'Walk-in' : cName,
                                    'customerPhone': cPhone,
                                    'createdBy': widget.userEmail,
                                    'dateKey': dateKey,
                                    'timestamp': FieldValue.serverTimestamp(),
                                  });

                                  for (final item in _cart) {
                                    final itemRef =
                                        db.collection('items').doc(item.itemId);
                                    batch.update(itemRef, {
                                      'stock': FieldValue.increment(
                                          -item.quantity),
                                    });
                                  }

                                  if (paymentMode == 'udhar') {
                                    final custRef = selectedCustomerId != null
                                        ? db
                                            .collection('customers')
                                            .doc(selectedCustomerId)
                                        : db.collection('customers').doc();

                                    if (selectedCustomerId != null) {
                                      batch.update(custRef, {
                                        'balance':
                                            FieldValue.increment(totalAmt),
                                        'updatedAt':
                                            FieldValue.serverTimestamp(),
                                      });
                                    } else {
                                      batch.set(custRef, {
                                        'name': cName,
                                        'phone': cPhone,
                                        'balance': totalAmt,
                                        'updatedAt':
                                            FieldValue.serverTimestamp(),
                                      });
                                    }

                                    final txRef = custRef
                                        .collection('transactions')
                                        .doc();
                                    final summary = _cart
                                        .map((e) =>
                                            '${e.name} (${e.qtyLabel(hi)})')
                                        .join(', ');
                                    batch.set(txRef, {
                                      'type': 'udhar',
                                      'amount': totalAmt,
                                      'note': summary,
                                      'timestamp': FieldValue.serverTimestamp(),
                                    });
                                  }

                                  await batch.commit();

                                  final receiptCopy =
                                      List<CartEntry>.from(_cart);
                                  setState(() => _cart.clear());
                                  if (mounted) {
                                    Navigator.pop(ctx);
                                    _showReceiptDialog(
                                      hi: hi,
                                      items: receiptCopy,
                                      total: totalAmt,
                                      mode: paymentMode,
                                      customerName:
                                          cName.isEmpty ? 'Walk-in' : cName,
                                    );
                                  }
                                } catch (e) {
                                  setSheetState(() => saving = false);
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Error: $e')),
                                    );
                                  }
                                }
                              },
                        icon: saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.check_circle),
                        label: Text(
                          tr(hi, 'बिल सेव करें', 'Save Bill'),
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showReceiptDialog({
    required bool hi,
    required List<CartEntry> items,
    required double total,
    required String mode,
    required String customerName,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.green),
            const SizedBox(width: 8),
            Expanded(
              child: Text(tr(hi, 'बिल सेव हो गया!', 'Bill Saved!')),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr(hi, 'सेवा कुंज मिठाई घर', 'Seva Kunj Mithai Ghar'),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text('${tr(hi, 'ग्राहक', 'Customer')}: $customerName'),
            Text('${tr(hi, 'पेमेंट', 'Payment')}: ${mode.toUpperCase()}'),
            const Divider(),
            ...items.map((e) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text('${e.name} (${e.qtyLabel(hi)})')),
                      Text('₹${e.amount.toStringAsFixed(0)}'),
                    ],
                  ),
                )),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(tr(hi, 'कुल राशि', 'Total Amount'),
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('₹${total.toStringAsFixed(0)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Color(0xFFD84315))),
              ],
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(tr(hi, 'ठीक है', 'Done')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isHindiNotifier,
      builder: (context, hi, _) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
              child: TextField(
                decoration: InputDecoration(
                  hintText: tr(hi, 'मिठाई, पनीर या आइटम खोजें...',
                      'Search mithai, paneer or item...'),
                  prefixIcon: const Icon(Icons.search),
                  isDense: true,
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (v) => setState(() => _search = v.toLowerCase()),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  _catChip('all', tr(hi, 'सभी', 'All')),
                  const SizedBox(width: 8),
                  _catChip('mithai', tr(hi, 'मिठाई', 'Mithai')),
                  const SizedBox(width: 8),
                  _catChip('dairy', tr(hi, 'पनीर / डेयरी', 'Paneer / Dairy')),
                  const SizedBox(width: 8),
                  _catChip('other', tr(hi, 'नमकीन / अन्य', 'Other')),
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('items')
                    .orderBy('name')
                    .snapshots(),
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final allDocs = snap.data?.docs ?? [];
                  final filtered = allDocs.where((doc) {
                    final d = doc.data() as Map<String, dynamic>;
                    final name = (d['name'] ?? '').toString().toLowerCase();
                    final cat = (d['category'] ?? 'mithai').toString();
                    final matchCat =
                        _selectedCat == 'all' || cat == _selectedCat;
                    final matchSearch =
                        _search.isEmpty || name.contains(_search);
                    return matchCat && matchSearch;
                  }).toList();

                  if (filtered.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          tr(
                            hi,
                            'कोई आइटम नहीं मिला। पहले "स्टॉक" टैब में जाकर आइटम जोड़ें।',
                            'No items found. Go to the "Stock" tab to add items first.',
                          ),
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey.shade700),
                        ),
                      ),
                    );
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 1.32,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      final doc = filtered[i];
                      final d = doc.data() as Map<String, dynamic>;
                      final name = d['name'] ?? '';
                      final unit = d['unit'] ?? 'kg';
                      final rate = (d['rate'] ?? 0).toDouble();
                      final stock = (d['stock'] ?? 0).toDouble();
                      final lowStock = stock <= 2.0;

                      return InkWell(
                        onTap: () => _openItemSelector(d, doc.id, hi),
                        borderRadius: BorderRadius.circular(14),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '₹${rate.toStringAsFixed(0)}/${unit == 'kg' ? 'kg' : 'pc'}',
                                      style: const TextStyle(
                                        color: Color(0xFFD84315),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: lowStock
                                            ? Colors.red.shade50
                                            : Colors.green.shade50,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        '${stock.toStringAsFixed(unit == 'kg' ? 1 : 0)}${unit == 'kg' ? 'kg' : 'p'}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: lowStock
                                              ? Colors.red.shade800
                                              : Colors.green.shade800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            if (_cart.isNotEmpty)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                color: const Color(0xFFBF360C),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_cart.length} ${tr(hi, 'आइटम चुने गए', 'items selected')}',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12),
                          ),
                          Text(
                            '₹${_cartTotal.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFFBF360C),
                      ),
                      onPressed: () => _openCheckoutSheet(hi),
                      icon: const Icon(Icons.receipt_long),
                      label: Text(
                        tr(hi, 'बिल देखें', 'Checkout'),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _catChip(String key, String label) {
    final selected = _selectedCat == key;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _selectedCat = key),
    );
  }
}

// ============================================================================
// TAB 2: STOCK MANAGEMENT TAB
// ============================================================================
class StockTab extends StatelessWidget {
  final bool isOwner;
  const StockTab({super.key, required this.isOwner});

  Future<void> _seedSampleItems() async {
    final samples = [
      {
        'name': 'काजू कतली (Kaju Katli)',
        'category': 'mithai',
        'unit': 'kg',
        'rate': 800.0,
        'costRate': 580.0,
        'stock': 10.0,
      },
      {
        'name': 'गुलाब जामुन (Gulab Jamun)',
        'category': 'mithai',
        'unit': 'kg',
        'rate': 320.0,
        'costRate': 210.0,
        'stock': 15.0,
      },
      {
        'name': 'रसगुल्ला (Rasgulla)',
        'category': 'mithai',
        'unit': 'kg',
        'rate': 280.0,
        'costRate': 180.0,
        'stock': 12.0,
      },
      {
        'name': 'देसी घी लड्डू (Besan Laddu)',
        'category': 'mithai',
        'unit': 'kg',
        'rate': 440.0,
        'costRate': 310.0,
        'stock': 10.0,
      },
      {
        'name': 'ताज़ा पनीर (Fresh Paneer)',
        'category': 'dairy',
        'unit': 'kg',
        'rate': 380.0,
        'costRate': 290.0,
        'stock': 8.0,
      },
      {
        'name': 'ताज़ा दूध (Milk)',
        'category': 'dairy',
        'unit': 'kg',
        'rate': 64.0,
        'costRate': 52.0,
        'stock': 25.0,
      },
      {
        'name': 'समोसा (Samosa)',
        'category': 'other',
        'unit': 'piece',
        'rate': 15.0,
        'costRate': 8.0,
        'stock': 60.0,
      },
    ];

    final db = FirebaseFirestore.instance;
    final batch = db.batch();
    for (final s in samples) {
      batch.set(db.collection('items').doc(), s);
    }
    await batch.commit();
  }

  void _openItemForm(BuildContext context, bool hi,
      {String? docId, Map<String, dynamic>? existing}) {
    final nameCtrl = TextEditingController(text: existing?['name'] ?? '');
    final rateCtrl = TextEditingController(
        text: existing != null ? existing['rate'].toString() : '');
    final costCtrl = TextEditingController(
        text: existing != null ? existing['costRate'].toString() : '');
    final stockCtrl = TextEditingController(
        text: existing != null ? existing['stock'].toString() : '');
    String category = existing?['category'] ?? 'mithai';
    String unit = existing?['unit'] ?? 'kg';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 18,
            right: 18,
            top: 18,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 18,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  docId == null
                      ? tr(hi, 'नया आइटम जोड़ें', 'Add New Item')
                      : tr(hi, 'आइटम एडिट करें', 'Edit Item'),
                  style: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: tr(hi, 'आइटम का नाम', 'Item Name'),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: category,
                        decoration: InputDecoration(
                          labelText: tr(hi, 'श्रेणी', 'Category'),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        items: [
                          DropdownMenuItem(
                              value: 'mithai',
                              child: Text(tr(hi, 'मिठाई', 'Mithai'))),
                          DropdownMenuItem(
                              value: 'dairy',
                              child: Text(tr(hi, 'पनीर/डेयरी', 'Dairy'))),
                          DropdownMenuItem(
                              value: 'other',
                              child: Text(tr(hi, 'नमकीन/अन्य', 'Other'))),
                        ],
                        onChanged: (v) =>
                            setSheetState(() => category = v ?? 'mithai'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: unit,
                        decoration: InputDecoration(
                          labelText: tr(hi, 'माप (Unit)', 'Unit'),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        items: [
                          DropdownMenuItem(
                              value: 'kg',
                              child: Text(tr(hi, 'किलो (kg)', 'Kilogram (kg)'))),
                          DropdownMenuItem(
                              value: 'piece',
                              child: Text(tr(hi, 'पीस (Piece)', 'Piece'))),
                        ],
                        onChanged: (v) =>
                            setSheetState(() => unit = v ?? 'kg'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: rateCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: InputDecoration(
                          labelText: tr(hi, 'बिक्री रेट (₹)', 'Selling Rate (₹)'),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    if (isOwner) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: costCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: InputDecoration(
                            labelText:
                                tr(hi, 'लागत रेट (₹)', 'Cost Rate (₹)'),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: stockCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: tr(hi, 'उपलब्ध स्टॉक (kg या पीस)',
                        'Available Stock (kg or pcs)'),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFD84315)),
                    onPressed: () async {
                      final name = nameCtrl.text.trim();
                      final rate = double.tryParse(rateCtrl.text) ?? 0;
                      final cost = double.tryParse(costCtrl.text) ??
                          (existing?['costRate'] ?? 0).toDouble();
                      final stock = double.tryParse(stockCtrl.text) ?? 0;
                      if (name.isEmpty || rate <= 0) return;

                      final payload = {
                        'name': name,
                        'category': category,
                        'unit': unit,
                        'rate': rate,
                        'costRate': cost,
                        'stock': stock,
                      };

                      final col =
                          FirebaseFirestore.instance.collection('items');
                      if (docId == null) {
                        await col.add(payload);
                      } else {
                        await col.doc(docId).update(payload);
                      }
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: Text(tr(hi, 'सेव करें', 'Save'),
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _quickRestock(
      BuildContext context, String docId, String name, String unit, bool hi) {
    final addCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${tr(hi, 'स्टॉक जोड़ें', 'Add Stock')}: $name'),
        content: TextField(
          controller: addCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: unit == 'kg'
                ? tr(hi, 'कितना किलो (kg) और आया?', 'Add quantity in kg')
                : tr(hi, 'कितने पीस और आए?', 'Add quantity in pieces'),
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(tr(hi, 'रद्द करें', 'Cancel'))),
          FilledButton(
            onPressed: () async {
              final addVal = double.tryParse(addCtrl.text) ?? 0;
              if (addVal > 0) {
                await FirebaseFirestore.instance
                    .collection('items')
                    .doc(docId)
                    .update({'stock': FieldValue.increment(addVal)});
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(tr(hi, 'जोड़ें', 'Add')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isHindiNotifier,
      builder: (context, hi, _) {
        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: const Color(0xFFD84315),
            foregroundColor: Colors.white,
            onPressed: () => _openItemForm(context, hi),
            icon: const Icon(Icons.add),
            label: Text(tr(hi, 'नया आइटम', 'New Item')),
          ),
          body: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('items')
                .orderBy('name')
                .snapshots(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final docs = snap.data?.docs ?? [];
              if (docs.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.cake_outlined,
                            size: 64, color: Color(0xFFD84315)),
                        const SizedBox(height: 12),
                        Text(
                          tr(hi, 'अभी स्टॉक में कोई आइटम नहीं है।',
                              'No items in stock yet.'),
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFD84315)),
                          onPressed: _seedSampleItems,
                          icon: const Icon(Icons.auto_awesome),
                          label: Text(tr(
                              hi,
                              'शुरुआती मिठाई लिस्ट डालें (7 आइटम)',
                              'Load Starter Mithai List (7 Items)')),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
                itemCount: docs.length,
                itemBuilder: (context, i) {
                  final doc = docs[i];
                  final d = doc.data() as Map<String, dynamic>;
                  final name = d['name'] ?? '';
                  final unit = d['unit'] ?? 'kg';
                  final rate = (d['rate'] ?? 0).toDouble();
                  final cost = (d['costRate'] ?? 0).toDouble();
                  final stock = (d['stock'] ?? 0).toDouble();
                  final low = stock <= 2.0;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      title: Text(name,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${tr(hi, 'रेट', 'Rate')}: ₹${rate.toStringAsFixed(0)}/${unit == 'kg' ? 'kg' : 'pc'}'
                            '${isOwner ? '  |  ${tr(hi, 'लागत', 'Cost')}: ₹${cost.toStringAsFixed(0)}' : ''}',
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${tr(hi, 'बचा स्टॉक', 'Stock')}: ${stock.toStringAsFixed(unit == 'kg' ? 2 : 0)} ${unit == 'kg' ? 'kg' : tr(hi, 'पीस', 'pcs')}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: low
                                  ? Colors.red.shade700
                                  : Colors.green.shade800,
                            ),
                          ),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: tr(hi, 'स्टॉक जोड़ें', 'Restock'),
                            icon: const Icon(Icons.add_circle_outline,
                                color: Colors.green),
                            onPressed: () =>
                                _quickRestock(context, doc.id, name, unit, hi),
                          ),
                          if (isOwner)
                            IconButton(
                              tooltip: tr(hi, 'एडिट', 'Edit'),
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () => _openItemForm(context, hi,
                                  docId: doc.id, existing: d),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}

// ============================================================================
// TAB 3: CUSTOMER UDHAR KHATA TAB
// ============================================================================
class UdharTab extends StatefulWidget {
  const UdharTab({super.key});

  @override
  State<UdharTab> createState() => _UdharTabState();
}

class _UdharTabState extends State<UdharTab> {
  String _search = '';

  void _openAddCustomerDialog(bool hi) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final balCtrl = TextEditingController(text: '0');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr(hi, 'नया उधार ग्राहक', 'New Udhar Customer')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                labelText: tr(hi, 'ग्राहक का नाम', 'Customer Name'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: tr(hi, 'मोबाइल नंबर', 'Phone Number'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: balCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText:
                    tr(hi, 'पुराना बाकी उधार (₹)', 'Opening Balance (₹)'),
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(tr(hi, 'रद्द करें', 'Cancel'))),
          FilledButton(
            onPressed: () async {
              final name = nameCtrl.text.trim();
              if (name.isEmpty) return;
              final bal = double.tryParse(balCtrl.text) ?? 0;
              final ref =
                  FirebaseFirestore.instance.collection('customers').doc();
              await ref.set({
                'name': name,
                'phone': phoneCtrl.text.trim(),
                'balance': bal,
                'updatedAt': FieldValue.serverTimestamp(),
              });
              if (bal > 0) {
                await ref.collection('transactions').add({
                  'type': 'udhar',
                  'amount': bal,
                  'note': tr(hi, 'पुराना बाकी खाता', 'Opening balance'),
                  'timestamp': FieldValue.serverTimestamp(),
                });
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(tr(hi, 'सेव करें', 'Save')),
          ),
        ],
      ),
    );
  }

  void _openCustomerLedger(
      String custId, Map<String, dynamic> custData, bool hi) {
    final amtCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 18,
          right: 18,
          top: 18,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 18,
        ),
        child: SizedBox(
          height: MediaQuery.of(ctx).size.height * 0.72,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('customers')
                    .doc(custId)
                    .snapshots(),
                builder: (context, snap) {
                  final d =
                      (snap.data?.data() as Map<String, dynamic>?) ?? custData;
                  final bal = (d['balance'] ?? 0).toDouble();
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(d['name'] ?? '',
                                style: const TextStyle(
                                    fontSize: 20, fontWeight: FontWeight.bold)),
                            if ((d['phone'] ?? '').toString().isNotEmpty)
                              Text(d['phone'],
                                  style:
                                      TextStyle(color: Colors.grey.shade700)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: bal > 0
                              ? Colors.red.shade50
                              : Colors.green.shade50,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${tr(hi, 'बाकी', 'Due')}: ₹${bal.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: bal > 0
                                ? Colors.red.shade800
                                : Colors.green.shade800,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: amtCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: tr(hi, 'रकम (₹)', 'Amount (₹)'),
                        isDense: true,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: noteCtrl,
                      decoration: InputDecoration(
                        labelText: tr(hi, 'विवरण / नोट', 'Note'),
                        isDense: true,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                          backgroundColor: Colors.green.shade700),
                      onPressed: () async {
                        final amt = double.tryParse(amtCtrl.text) ?? 0;
                        if (amt <= 0) return;
                        final ref = FirebaseFirestore.instance
                            .collection('customers')
                            .doc(custId);
                        await ref.update({
                          'balance': FieldValue.increment(-amt),
                          'updatedAt': FieldValue.serverTimestamp(),
                        });
                        await ref.collection('transactions').add({
                          'type': 'jama',
                          'amount': amt,
                          'note': noteCtrl.text.trim().isEmpty
                              ? tr(hi, 'नकद जमा', 'Payment received')
                              : noteCtrl.text.trim(),
                          'timestamp': FieldValue.serverTimestamp(),
                        });
                        amtCtrl.clear();
                        noteCtrl.clear();
                      },
                      icon: const Icon(Icons.arrow_downward),
                      label: Text(tr(hi, 'जमा करें (Jama)', 'Receive (Jama)')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                          backgroundColor: Colors.red.shade700),
                      onPressed: () async {
                        final amt = double.tryParse(amtCtrl.text) ?? 0;
                        if (amt <= 0) return;
                        final ref = FirebaseFirestore.instance
                            .collection('customers')
                            .doc(custId);
                        await ref.update({
                          'balance': FieldValue.increment(amt),
                          'updatedAt': FieldValue.serverTimestamp(),
                        });
                        await ref.collection('transactions').add({
                          'type': 'udhar',
                          'amount': amt,
                          'note': noteCtrl.text.trim().isEmpty
                              ? tr(hi, 'उधार दिया', 'Credit given')
                              : noteCtrl.text.trim(),
                          'timestamp': FieldValue.serverTimestamp(),
                        });
                        amtCtrl.clear();
                        noteCtrl.clear();
                      },
                      icon: const Icon(Icons.arrow_upward),
                      label: Text(tr(hi, 'उधार लिखें', 'Add Udhar')),
                    ),
                  ),
                ],
              ),
              const Divider(height: 20),
              Text(
                tr(hi, 'लेन-देन का हिसाब:', 'Transaction History:'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('customers')
                      .doc(custId)
                      .collection('transactions')
                      .orderBy('timestamp', descending: true)
                      .snapshots(),
                  builder: (context, snap) {
                    final txs = snap.data?.docs ?? [];
                    if (txs.isEmpty) {
                      return Center(
                          child: Text(tr(hi, 'कोई लेन-देन नहीं', 'No history')));
                    }
                    return ListView.separated(
                      itemCount: txs.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, i) {
                        final t = txs[i].data() as Map<String, dynamic>;
                        final isJama = t['type'] == 'jama';
                        final amt = (t['amount'] ?? 0).toDouble();
                        final ts = (t['timestamp'] as Timestamp?)?.toDate();
                        final dateStr = ts != null
                            ? DateFormat('dd MMM, hh:mm a').format(ts)
                            : '';
                        return ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(t['note'] ?? ''),
                          subtitle: Text(dateStr),
                          trailing: Text(
                            '${isJama ? '-' : '+'} ₹${amt.toStringAsFixed(0)}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: isJama
                                  ? Colors.green.shade700
                                  : Colors.red.shade700,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isHindiNotifier,
      builder: (context, hi, _) {
        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: const Color(0xFFD84315),
            foregroundColor: Colors.white,
            onPressed: () => _openAddCustomerDialog(hi),
            icon: const Icon(Icons.person_add),
            label: Text(tr(hi, 'नया ग्राहक', 'New Customer')),
          ),
          body: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('customers')
                .orderBy('name')
                .snapshots(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final docs = snap.data?.docs ?? [];
              double totalDue = 0;
              for (final d in docs) {
                final m = d.data() as Map<String, dynamic>;
                totalDue += (m['balance'] ?? 0).toDouble();
              }

              final filtered = docs.where((d) {
                final m = d.data() as Map<String, dynamic>;
                final name = (m['name'] ?? '').toString().toLowerCase();
                final phone = (m['phone'] ?? '').toString().toLowerCase();
                return _search.isEmpty ||
                    name.contains(_search) ||
                    phone.contains(_search);
              }).toList();

              return Column(
                children: [
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(12, 12, 12, 6),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          tr(hi, 'कुल मार्केट बकाया उधार:',
                              'Total Market Udhar Due:'),
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        Text(
                          '₹${totalDue.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.red.shade800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: tr(hi, 'ग्राहक का नाम या नंबर खोजें...',
                            'Search customer name or phone...'),
                        prefixIcon: const Icon(Icons.search),
                        isDense: true,
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onChanged: (v) =>
                          setState(() => _search = v.toLowerCase()),
                    ),
                  ),
                  Expanded(
                    child: filtered.isEmpty
                        ? Center(
                            child: Text(tr(hi, 'कोई ग्राहक नहीं मिला।',
                                'No customers found.')),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(12, 4, 12, 80),
                            itemCount: filtered.length,
                            itemBuilder: (context, i) {
                              final doc = filtered[i];
                              final m = doc.data() as Map<String, dynamic>;
                              final bal = (m['balance'] ?? 0).toDouble();
                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  onTap: () =>
                                      _openCustomerLedger(doc.id, m, hi),
                                  leading: CircleAvatar(
                                    backgroundColor: const Color(0xFFFFE0B2),
                                    child: Text(
                                      (m['name'] ?? '?')
                                          .toString()
                                          .substring(0, 1)
                                          .toUpperCase(),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFFD84315)),
                                    ),
                                  ),
                                  title: Text(m['name'] ?? '',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold)),
                                  subtitle: Text(
                                      (m['phone'] ?? '').toString().isEmpty
                                          ? tr(hi, 'खाता देखने के लिए टैप करें',
                                              'Tap to view ledger')
                                          : m['phone']),
                                  trailing: Text(
                                    '₹${bal.toStringAsFixed(0)}',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                      color: bal > 0
                                          ? Colors.red.shade700
                                          : Colors.green.shade700,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

// ============================================================================
// TAB 4: OWNER DAILY SALES & PROFIT REPORT
// ============================================================================
class ReportTab extends StatefulWidget {
  const ReportTab({super.key});

  @override
  State<ReportTab> createState() => _ReportTabState();
}

class _ReportTabState extends State<ReportTab> {
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final dateKey = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final displayDate = DateFormat('dd MMM yyyy').format(_selectedDate);

    return ValueListenableBuilder<bool>(
      valueListenable: isHindiNotifier,
      builder: (context, hi, _) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${tr(hi, 'तारीख', 'Date')}: $displayDate',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime(2024),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null) {
                        setState(() => _selectedDate = picked);
                      }
                    },
                    icon: const Icon(Icons.calendar_today, size: 16),
                    label: Text(tr(hi, 'तारीख बदलें', 'Change Date')),
                  ),
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('bills')
                    .where('dateKey', isEqualTo: dateKey)
                    .snapshots(),
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final docs = snap.data?.docs ?? [];
                  double totalSale = 0;
                  double totalProfit = 0;
                  double cashUpiTotal = 0;
                  double udharTotal = 0;

                  for (final d in docs) {
                    final m = d.data() as Map<String, dynamic>;
                    final amt = (m['totalAmount'] ?? 0).toDouble();
                    final prof = (m['profit'] ?? 0).toDouble();
                    final mode = (m['paymentMode'] ?? 'cash').toString();
                    totalSale += amt;
                    totalProfit += prof;
                    if (mode == 'udhar') {
                      udharTotal += amt;
                    } else {
                      cashUpiTotal += amt;
                    }
                  }

                  return ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _statCard(
                              tr(hi, 'कुल बिक्री', 'Total Sales'),
                              '₹${totalSale.toStringAsFixed(0)}',
                              Colors.blue.shade800,
                              Colors.blue.shade50,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _statCard(
                              tr(hi, 'शुद्ध मुनाफ़ा', 'Net Profit'),
                              '₹${totalProfit.toStringAsFixed(0)}',
                              Colors.green.shade800,
                              Colors.green.shade50,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _statCard(
                              tr(hi, 'नकद / UPI', 'Cash / UPI'),
                              '₹${cashUpiTotal.toStringAsFixed(0)}',
                              Colors.teal.shade800,
                              Colors.teal.shade50,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _statCard(
                              tr(hi, 'आज का उधार', 'Udhar Sales'),
                              '₹${udharTotal.toStringAsFixed(0)}',
                              Colors.red.shade800,
                              Colors.red.shade50,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '${tr(hi, 'आज के बिल', 'Bills')} (${docs.length})',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      if (docs.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Center(
                            child: Text(tr(hi, 'इस तारीख को कोई बिल नहीं बना।',
                                'No bills recorded on this date.')),
                          ),
                        )
                      else
                        ...docs.map((d) {
                          final m = d.data() as Map<String, dynamic>;
                          final itemsList =
                              (m['items'] as List<dynamic>?) ?? [];
                          final itemNames = itemsList
                              .map((e) => (e as Map)['name'])
                              .join(', ');
                          final mode =
                              (m['paymentMode'] ?? 'cash').toString();
                          final amt = (m['totalAmount'] ?? 0).toDouble();
                          final ts = (m['timestamp'] as Timestamp?)?.toDate();
                          final timeStr = ts != null
                              ? DateFormat('hh:mm a').format(ts)
                              : '';

                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              title: Text(
                                '${m['customerName'] ?? 'Walk-in'}  •  $timeStr',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              subtitle: Text(itemNames,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '₹${amt.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16),
                                  ),
                                  Text(
                                    mode.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: mode == 'udhar'
                                          ? Colors.red
                                          : Colors.green.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                    ],
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _statCard(String title, String value, Color fg, Color bg) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: fg.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(
                  fontSize: 13, color: fg, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(value,
              style: TextStyle(
                  fontSize: 22, color: fg, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
