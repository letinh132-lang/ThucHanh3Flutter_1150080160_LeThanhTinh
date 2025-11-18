import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../theme/app_theme.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/firestore_service.dart';
import '../../models/transaction.dart';
import 'transactions_tab.dart';
import 'analytics_tab.dart';
import 'profile_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  int _index = 0;
  late AnimationController _animationController;
  late Animation<double> _fabAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fabAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    if (_index == 0) {
      _animationController.forward();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onTabChanged(int index) {
    setState(() => _index = index);
    if (index == 0) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      const TransactionsTab(),
      const AnalyticsTab(),
      const ProfileTab(),
    ];

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: IndexedStack(
        index: _index,
        children: tabs,
      ),
      bottomNavigationBar: _buildAnimatedNavigationBar(),
      floatingActionButton: ScaleTransition(
        scale: _fabAnimation,
        child: FloatingActionButton.extended(
          backgroundColor: AppTheme.primaryColor,
          foregroundColor: Colors.white,
          elevation: 8,
          icon: const Icon(Icons.add, size: 24),
          label: const Text('Thêm chi tiêu',
              style: TextStyle(fontWeight: FontWeight.w600)),
          onPressed: () async {
            await showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => const _AddTransactionSheet(),
            );
          },
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildAnimatedNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _onTabChanged,
          backgroundColor: Colors.white,
          elevation: 0,
          height: 70,
          destinations: [
            NavigationDestination(
              icon: Container(
                padding: const EdgeInsets.all(8),
                child: const Icon(Icons.list_alt_outlined, size: 24),
              ),
              selectedIcon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.list_alt,
                    size: 24, color: AppTheme.primaryColor),
              ),
              label: 'Giao dịch',
            ),
            NavigationDestination(
              icon: Container(
                padding: const EdgeInsets.all(8),
                child: const Icon(Icons.pie_chart_outline, size: 24),
              ),
              selectedIcon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.pie_chart,
                    size: 24, color: AppTheme.primaryColor),
              ),
              label: 'Phân tích',
            ),
            NavigationDestination(
              icon: Container(
                padding: const EdgeInsets.all(8),
                child: const Icon(Icons.person_outline, size: 24),
              ),
              selectedIcon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child:
                    Icon(Icons.person, size: 24, color: AppTheme.primaryColor),
              ),
              label: 'Tài khoản',
            ),
          ],
        ),
      ),
    );
  }
}

class _AddTransactionSheet extends StatelessWidget {
  const _AddTransactionSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 60),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: const Padding(
        padding: EdgeInsets.only(bottom: 16),
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.fromLTRB(24, 24, 24, 32),
            child: AddTransactionForm(),
          ),
        ),
      ),
    );
  }
}

class AddTransactionForm extends StatefulWidget {
  const AddTransactionForm({super.key});

  @override
  State<AddTransactionForm> createState() => _AddTransactionFormState();
}

class _AddTransactionFormState extends State<AddTransactionForm>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _category = 'Ăn uống';
  String _type = 'expense'; // 'expense' or 'income'
  DateTime _date = DateTime.now();
  bool _loading = false;
  final _amountFormat = NumberFormat.decimalPattern('vi_VN');

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
        parent: _animationController, curve: Curves.easeOutCubic));

    _animationController.forward();

    _amountCtrl.addListener(() {
      final raw = _amountCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');
      if (raw.isEmpty) return;
      final formatted = _amountFormat.format(int.parse(raw));
      if (formatted != _amountCtrl.text) {
        _amountCtrl.value = TextEditingValue(
          text: formatted,
          selection: TextSelection.collapsed(offset: formatted.length),
        );
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _amountCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final digits = _amountCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');
      if (digits.isEmpty) throw FormatException('Số tiền không hợp lệ');
      final amount = double.parse(digits);
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('Bạn cần đăng nhập để lưu giao dịch');
      }
      final now = DateTime.now();
      await FirestoreService.instance.addTransaction(
        ExpenseTransaction(
          id: '',
          amount: amount,
          description: _descCtrl.text.trim(),
          type: _type,
          category: _category,
          date: _date,
          createdAt: now,
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi khi lưu giao dịch: ${e.toString()}'),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(DateTime.now().year - 1),
      lastDate: DateTime(DateTime.now().year + 1),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: AppTheme.primaryColor,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Widget _buildAnimatedField(Widget child, int index) {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Padding(
          padding: EdgeInsets.only(bottom: 16, top: index == 0 ? 0 : 8),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Thêm giao dịch',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(),
          const SizedBox(height: 16),
          // type selector (Chi / Thu)
          _buildAnimatedField(
            Row(
              children: [
                ChoiceChip(
                  label: const Text('Chi'),
                  selected: _type == 'expense',
                  onSelected: (s) => setState(() {
                    _type = 'expense';
                    // reset to a default expense category
                    _category = 'Ăn uống';
                  }),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Thu'),
                  selected: _type == 'income',
                  onSelected: (s) => setState(() {
                    _type = 'income';
                    // default income category
                    _category = 'Lương';
                  }),
                ),
              ],
            ),
            0,
          ),

          _buildAnimatedField(
            TextFormField(
              controller: _amountCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Số tiền (VND)',
                prefixIcon: const Icon(Icons.payments_outlined),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (v) {
                if (v == null || v.isEmpty) return 'Nhập số tiền';
                final value = int.tryParse(v.replaceAll(RegExp(r'[^0-9]'), ''));
                if (value == null || value <= 0) return 'Số tiền không hợp lệ';
                return null;
              },
            ),
            0,
          ),
          _buildAnimatedField(
            TextFormField(
              controller: _descCtrl,
              decoration: InputDecoration(
                labelText: 'Mô tả',
                prefixIcon: const Icon(Icons.notes_outlined),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
            ),
            1,
          ),
          _buildAnimatedField(
            DropdownButtonFormField<String>(
              value: _category,
              items: (_type == 'expense')
                  ? const [
                      DropdownMenuItem(
                          value: 'Ăn uống', child: Text('🍔 Ăn uống')),
                      DropdownMenuItem(
                          value: 'Di chuyển', child: Text('🚗 Di chuyển')),
                      DropdownMenuItem(
                          value: 'Mua sắm', child: Text('🛍️ Mua sắm')),
                      DropdownMenuItem(
                          value: 'Hóa đơn', child: Text('📄 Hóa đơn')),
                      DropdownMenuItem(
                          value: 'Giải trí', child: Text('🎬 Giải trí')),
                      DropdownMenuItem(value: 'Khác', child: Text('📦 Khác')),
                    ]
                  : const [
                      DropdownMenuItem(value: 'Lương', child: Text('💼 Lương')),
                      DropdownMenuItem(
                          value: 'Thưởng', child: Text('🏆 Thưởng')),
                      DropdownMenuItem(
                          value: 'Làm thêm', child: Text('🧑‍💻 Làm thêm')),
                      DropdownMenuItem(value: 'Khác', child: Text('📦 Khác')),
                    ],
              onChanged: (v) => setState(() => _category = v ?? 'Khác'),
              decoration: InputDecoration(
                labelText: 'Danh mục',
                prefixIcon: const Icon(Icons.category_outlined),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
            ),
            2,
          ),
          _buildAnimatedField(
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: _pickDate,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Ngày',
                        prefixIcon: const Icon(Icons.calendar_today_outlined),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16)),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                      ),
                      child: Text('${_date.day}/${_date.month}/${_date.year}'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () async {
                      final t = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.fromDateTime(_date),
                        builder: (context, child) {
                          return Theme(
                            data: ThemeData.light().copyWith(
                              colorScheme: ColorScheme.light(
                                primary: AppTheme.primaryColor,
                                onPrimary: Colors.white,
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (t != null) {
                        setState(() {
                          _date = DateTime(_date.year, _date.month, _date.day,
                              t.hour, t.minute);
                        });
                      }
                    },
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Giờ',
                        prefixIcon: const Icon(Icons.access_time_outlined),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16)),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                      ),
                      child: Text(
                        '${_date.hour.toString().padLeft(2, '0')}:${_date.minute.toString().padLeft(2, '0')}',
                      ),
                    ),
                  ),
                ),
              ],
            ),
            3,
          ),
          const SizedBox(height: 24),
          _buildAnimatedField(
            SizedBox(
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  elevation: 4,
                ),
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check, size: 20),
                          SizedBox(width: 8),
                          Text('Lưu giao dịch',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w600)),
                        ],
                      ),
              ),
            ),
            4,
          ),
        ],
      ),
    );
  }
}
