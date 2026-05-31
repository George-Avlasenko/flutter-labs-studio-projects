import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import 'package:first_attemp_provider/bloc/product/product_bloc.dart';
import 'package:first_attemp_provider/bloc/product/product_event.dart';
import 'package:first_attemp_provider/bloc/product/product_state.dart';
import 'package:first_attemp_provider/models/product_model.dart';
import 'package:first_attemp_provider/repositories/product_repository.dart';

class MockProductRepository extends Mock implements ProductRepositoryBase {
  @override
  Stream<List<ProductModel>> watchProducts() => (super.noSuchMethod(
        Invocation.method(#watchProducts, []),
        returnValue: const Stream<List<ProductModel>>.empty(),
        returnValueForMissingStub: const Stream<List<ProductModel>>.empty(),
      ) as Stream<List<ProductModel>>);

  @override
  Future<List<ProductModel>> getAllProducts() => (super.noSuchMethod(
        Invocation.method(#getAllProducts, []),
        returnValue: Future.value(<ProductModel>[]),
        returnValueForMissingStub: Future.value(<ProductModel>[]),
      ) as Future<List<ProductModel>>);

  @override
  Future<ProductModel?> getProduct(String id) => (super.noSuchMethod(
        Invocation.method(#getProduct, [id]),
        returnValue: Future<ProductModel?>.value(null),
        returnValueForMissingStub: Future<ProductModel?>.value(null),
      ) as Future<ProductModel?>);

  @override
  Future<void> addProduct(ProductModel? product) => (super.noSuchMethod(
        Invocation.method(#addProduct, [product]),
        returnValue: Future.value(),
        returnValueForMissingStub: Future.value(),
      ) as Future<void>);

  @override
  Future<void> updateProduct(ProductModel? product) => (super.noSuchMethod(
        Invocation.method(#updateProduct, [product]),
        returnValue: Future.value(),
        returnValueForMissingStub: Future.value(),
      ) as Future<void>);

  @override
  Future<void> deleteProduct(String id) => (super.noSuchMethod(
        Invocation.method(#deleteProduct, [id]),
        returnValue: Future.value(),
        returnValueForMissingStub: Future.value(),
      ) as Future<void>);
}

void main() {
  group('UNIT TESTS: ProductBloc (Mockito + bloc_test) — по аналогии с FlutterLabs', () {
    late MockProductRepository repo;
    late StreamController<List<ProductModel>> controller;

    setUp(() {
      repo = MockProductRepository();
    });

    test('UNIT TEST #1: initial state is ProductInitial', () {
      when(repo.watchProducts()).thenAnswer((_) => const Stream.empty());
      final bloc = ProductBloc(productRepository: repo);
      expect(bloc.state, equals(const ProductInitial()));
      bloc.close();
    });

    blocTest<ProductBloc, ProductState>(
      'UNIT TEST #2: LoadProductsEvent emits Loading then Loaded',
      build: () {
        when(repo.watchProducts()).thenAnswer((_) => const Stream.empty());
        when(repo.getAllProducts()).thenAnswer((_) async => [
              ProductModel(
                id: 'p1',
                name: 'Test',
                price: 1.0,
                imagePath: 'assets/images/1.png',
                location: 'Test',
              ),
            ]);
        return ProductBloc(productRepository: repo);
      },
      act: (bloc) => bloc.add(const LoadProductsEvent()),
      expect: () => [
        const ProductLoading(),
        isA<ProductLoaded>().having((s) => s.products.length, 'products', 1),
      ],
      verify: (_) {
        verify(repo.getAllProducts()).called(1);
      },
    );

    blocTest<ProductBloc, ProductState>(
      'UNIT TEST #3: LoadProductsEvent emits Loading then Error when repo throws',
      build: () {
        when(repo.watchProducts()).thenAnswer((_) => const Stream.empty());
        when(repo.getAllProducts()).thenThrow(Exception('boom'));
        return ProductBloc(productRepository: repo);
      },
      act: (bloc) => bloc.add(const LoadProductsEvent()),
      expect: () => [
        const ProductLoading(),
        isA<ProductError>().having((s) => s.message, 'message', contains('boom')),
      ],
    );

    blocTest<ProductBloc, ProductState>(
      'UNIT TEST #4: AddProductEvent calls repository.addProduct',
      build: () {
        when(repo.watchProducts()).thenAnswer((_) => const Stream.empty());
        when(repo.addProduct(any)).thenAnswer((_) async {});
        return ProductBloc(productRepository: repo);
      },
      act: (bloc) {
        bloc.add(
          AddProductEvent(
            ProductModel(
              id: 'p2',
              name: 'Added',
              price: 2.0,
              imagePath: 'assets/images/1.png',
              location: 'Test',
            ),
          ),
        );
      },
      expect: () => <ProductState>[],
      verify: (_) {
        verify(repo.addProduct(any)).called(1);
      },
    );

    blocTest<ProductBloc, ProductState>(
      'UNIT TEST #5: watchProducts stream emits ProductLoaded when new data arrives',
      build: () {
        controller = StreamController<List<ProductModel>>.broadcast();
        when(repo.watchProducts()).thenAnswer((_) => controller.stream);
        addTearDown(() async {
          await controller.close();
        });
        return ProductBloc(productRepository: repo);
      },
      act: (bloc) async {
        controller.add([
          ProductModel(
            id: 'p3',
            name: 'Streamed',
            price: 3.0,
            imagePath: 'assets/images/1.png',
            location: 'Test',
          ),
        ]);
      },
      wait: const Duration(milliseconds: 50),
      expect: () => [
        isA<ProductLoaded>()
            .having((s) => s.products.first.name, 'firstName', 'Streamed'),
      ],
    );
  });
}
