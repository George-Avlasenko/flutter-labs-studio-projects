import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:async';
import '../../models/product_model.dart';
import '../../repositories/product_repository.dart';
import 'product_event.dart';
import 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductRepositoryBase _productRepository;
  StreamSubscription<List<ProductModel>>? _productsSubscription;

  ProductBloc({ProductRepositoryBase? productRepository})
      : _productRepository = productRepository ?? FirebaseProductRepository(),
        super(const ProductInitial()) {
    on<LoadProductsEvent>(_onLoadProducts);
    on<AddProductEvent>(_onAddProduct);
    on<UpdateProductEvent>(_onUpdateProduct);
    on<DeleteProductEvent>(_onDeleteProduct);

    // Подписываемся на изменения в Firestore
    _productsSubscription = _productRepository.watchProducts().listen(
      (products) {
        emit(ProductLoaded(products));
      },
      onError: (error) {
        emit(ProductError(error.toString()));
      },
    );
  }

  Future<void> _onLoadProducts(
    LoadProductsEvent event,
    Emitter<ProductState> emit,
  ) async {
    try {
      emit(const ProductLoading());
      final products = await _productRepository.getAllProducts();
      emit(ProductLoaded(products));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  Future<void> _onAddProduct(
    AddProductEvent event,
    Emitter<ProductState> emit,
  ) async {
    try {
      await _productRepository.addProduct(event.product);
      // State обновится автоматически через Stream
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  Future<void> _onUpdateProduct(
    UpdateProductEvent event,
    Emitter<ProductState> emit,
  ) async {
    try {
      await _productRepository.updateProduct(event.product);
      // State обновится автоматически через Stream
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  Future<void> _onDeleteProduct(
    DeleteProductEvent event,
    Emitter<ProductState> emit,
  ) async {
    try {
      await _productRepository.deleteProduct(event.productId);
      // State обновится автоматически через Stream
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  Future<ProductModel?> getProduct(String id) async {
    return await _productRepository.getProduct(id);
  }

  @override
  Future<void> close() {
    _productsSubscription?.cancel();
    return super.close();
  }
}
