import 'package:bank_task/services/sqlite_data.dart';
import 'package:bank_task/theme.dart';
import 'package:flutter/material.dart';

class TransferMoney extends StatefulWidget {
  final int fromId;
  final String fromName;
  final double fromBalance;

  const TransferMoney({
    super.key,
    required this.fromId,
    required this.fromName,
    required this.fromBalance,
  });

  @override
  State<TransferMoney> createState() => _TransferMoneyState();
}

class _TransferMoneyState extends State<TransferMoney> {
  final _formKey = GlobalKey<FormState>();
  int? selectedReceiverId;
  String? selectedReceiverName;
  final TextEditingController _amountController = TextEditingController();
  SqliteData data = SqliteData();
  late Future<List<Map>> _receiversFuture;

  @override
  void initState() {
    super.initState();
    _receiversFuture = data.getData("SELECT * FROM users WHERE id != ${widget.fromId}");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Transfer Money'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Available Balance',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '\$${widget.fromBalance}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Select Recipient',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              FutureBuilder<List<Map>>(
                future: _receiversFuture,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  return DropdownButtonFormField<int>(
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.person),
                      labelText: 'Recipient',
                    ),
                    initialValue: selectedReceiverId,
                    items: snapshot.data!.map((user) {
                      return DropdownMenuItem<int>(
                        value: user['id'],
                        child: Text(user['name']),
                        onTap: () {
                          selectedReceiverName = user['name'];
                        },
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedReceiverId = value;
                      });
                    },
                    validator: (value) =>
                        value == null ? 'Please select a recipient' : null,
                  );
                },
              ),
              const SizedBox(height: 24),
              Text(
                'Amount',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.attach_money),
                  labelText: 'Enter Amount',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an amount';
                  }
                  final amount = double.tryParse(value);
                  if (amount == null) {
                    return 'Please enter a valid number';
                  }
                  if (amount <= 0) {
                    return 'Amount must be greater than 0';
                  }
                  if (amount > widget.fromBalance) {
                    return 'Insufficient balance';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 40),
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _handleTransfer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.secondaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child:  Text(
                    'Confirm Transfer',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleTransfer() async {
    if (_formKey.currentState!.validate()) {
      final amount = double.parse(_amountController.text);
      
      try {
        await data.transferMoney(
          widget.fromId,
          selectedReceiverId!,
          amount,
          widget.fromName,
          selectedReceiverName!,
        );

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Transfer Successful!'),
            backgroundColor: Colors.green,
          ),
        );
        
        Navigator.pop(context); 
        Navigator.pop(context); 
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Transfer Failed! Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}