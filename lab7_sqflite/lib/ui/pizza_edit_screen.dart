import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/pizza_entity.dart';

class PizzaEditScreen extends StatefulWidget {
  final PizzaEntity? pizza;

  PizzaEditScreen({this.pizza});

  @override
  _PizzaEditScreenState createState() => _PizzaEditScreenState();
}

class _PizzaEditScreenState extends State<PizzaEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late String name, flavor, restaurant;
  late double price;

  @override
  void initState() {
    super.initState();
    name = widget.pizza?.name ?? '';
    flavor = widget.pizza?.flavor ?? '';
    restaurant = widget.pizza?.restaurant ?? '';
    price = widget.pizza?.price ?? 0.0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.pizza == null ? 'Добавить пиццу' : 'Редактировать')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                initialValue: name,
                decoration: InputDecoration(labelText: 'Имя'),
                validator: (v) => v == null || v.isEmpty ? 'Введите имя' : null,
                onSaved: (v) => name = v!,
              ),
              TextFormField(
                initialValue: flavor,
                decoration: InputDecoration(labelText: 'Вкус'),
                validator: (v) => v == null || v.isEmpty ? 'Введите вкус' : null,
                onSaved: (v) => flavor = v!,
              ),
              TextFormField(
                initialValue: restaurant,
                decoration: InputDecoration(labelText: 'Ресторан'),
                validator: (v) => v == null || v.isEmpty ? 'Введите ресторан' : null,
                onSaved: (v) => restaurant = v!,
              ),
              TextFormField(
                initialValue: price.toString(),
                decoration: InputDecoration(labelText: 'Цена'),
                keyboardType: TextInputType.number,
                validator: (v) => v == null || double.tryParse(v) == null ? 'Введите цену' : null,
                onSaved: (v) => price = double.parse(v!),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                child: Text('Сохранить'),
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;
                  _formKey.currentState!.save();
                  final pizza = PizzaEntity(
                    id: widget.pizza?.id,
                    name: name,
                    flavor: flavor,
                    price: price,
                    restaurant: restaurant,
                  );
                  final db = DBHelper();
                  if (widget.pizza == null)
                    await db.insertPizza(pizza);
                  else
                    await db.updatePizza(pizza);
                  Navigator.pop(context, pizza);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
