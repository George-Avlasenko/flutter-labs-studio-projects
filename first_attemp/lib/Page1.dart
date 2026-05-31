import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hive/hive.dart';
import 'dart:io';
import 'Page2.dart';
import 'detail_page.dart';
import 'wifi_page.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'services/user_service.dart';
import 'services/hive_service.dart';
import 'models/product_model.dart';
import 'models/favorite_model.dart';
import 'widgets/user_selector.dart';
import 'pages/product_detail_page.dart';
import 'pages/product_edit_page.dart';
import 'pages/favorites_page.dart';
import 'pages/admin_page.dart';

class Page1 extends StatelessWidget {
  const Page1({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      bottomNavigationBar: const CustomBottomNavBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),

              // Верхняя панель
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(

                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),

                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const WifiPage()),
                      );
                    },

                    icon: Icon(Icons.grid_view_rounded, color: Colors.red[300]),
                  ),
                  const Text(
                    'Home',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Row(
                    children: [
                      Consumer<UserService>(
                        builder: (context, userService, _) {
                          if (userService.isManager) {
                            return Container(
                              width: 30,
                              height: 30,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 3,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                iconSize: 18,
                                icon: const Icon(Icons.add, color: Colors.red),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ProductEditPage(
                                        userService: userService,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                          }
                          return Container(
                        width: 30,
                        height: 30,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 3,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          iconSize: 15,
                          icon: const Icon(Icons.shopping_cart_outlined, color: Colors.grey),
                          onPressed: () {},
                        ),
                          );
                        },
                      ),
                      Consumer<UserService>(
                        builder: (context, userService, _) {
                          return GestureDetector(
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (context) => Dialog(
                                  child: UserSelector(userService: userService),
                                ),
                              );
                            },
                            child: CircleAvatar(
                        radius: 18,
                              backgroundColor: Colors.red[300],
                              child: Text(
                                userService.currentUser?.name[0].toUpperCase() ?? 'U',
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Поиск и фильтр
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0), // вертикальные отступы сверху и снизу
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: '   Search...',
                          hintStyle: const TextStyle(color: Colors.grey),
                          suffixIcon: const Icon(
                            Icons.search,
                            color: Colors.grey,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(vertical: 0),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      margin: const EdgeInsets.only(left: 5), // отступ только слева
                      decoration: BoxDecoration(
                        color: Colors.red[300],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.tune, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              const _BannerCarousel(),
              const SizedBox(height: 16),

              SizedBox(
                height: 50,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    const _CategoryItem(
                      icon: Icons.grid_view_rounded,
                      label: 'All',
                      selected: true,
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const Page2()),
                        );
                      },
                      child: const _CategoryItem( icon: Icons.directions_run, label: 'Footwear', ),

                    ),
                    const _CategoryItem(icon: Icons.watch, label: 'Watch'),
                    _CategoryItem(icon: FontAwesomeIcons.shirt, label: ' Shirt'),
                  ],
                ),
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 15.0), // отступ сверху и снизу
                    child: Text(
                      'Popular',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Text(
                    'View All',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),



              ValueListenableBuilder(
                valueListenable: HiveService.productsBox.listenable(),
                builder: (context, box, _) {
                  final productsBox = box as Box<ProductModel>;
                  final products = productsBox.values.take(4).toList();
                  
                  if (products.isEmpty) {
                    return const Center(child: Text('Нет товаров'));
                  }

                  return GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 0.75,
                    children: products.map((product) {
                      final userService = Provider.of<UserService>(context, listen: false);
                      return _ProductCard(
                        title: product.name,
                        price: '\$${product.price.toStringAsFixed(2)}',
                    color: Color(0xFFDFF7D9),
                        image: product.imagePath,
                        product: product,
                        userService: userService,
                        isNew: product.badge != null,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                              builder: (context) => ProductDetailPage(
                                product: product,
                                userService: userService,
                          ),
                        ),
                      );
                    },
                      );
                    }).toList(),
                      );
                    },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// === Нижняя панель ===
class CustomBottomNavBar extends StatefulWidget {
  const CustomBottomNavBar({super.key});

  @override
  State<CustomBottomNavBar> createState() => _CustomBottomNavBarState();
}

class _CustomBottomNavBarState extends State<CustomBottomNavBar> {
  int _selectedIndex = 0;

  final List<IconData> _icons = [
    Icons.home_rounded,
    Icons.favorite_rounded,
    Icons.shopping_bag_rounded,
    Icons.all_inbox_rounded,
    Icons.person_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final userService = Provider.of<UserService>(context);
    
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(_icons.length, (index) {
          final bool isSelected = index == _selectedIndex;

          return GestureDetector(
            onTap: () {
              setState(() => _selectedIndex = index);
              
              // Навигация
              if (index == 1) {
                // Избранное
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => FavoritesPage(userService: userService),
                  ),
                );
              } else if (index == 4 && userService.isAdmin) {
                // Админ панель
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AdminPage(userService: userService),
                  ),
                );
              }
            },
            child: SizedBox(
              width: 50,
              height: 70,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  if (isSelected)
                    Positioned(
                      top: -25,
                      child: Container(
                        height: 58,
                        width: 58,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Container(
                            height: 50,
                            width: 50,
                            decoration: BoxDecoration(
                              color: Colors.red[300],
                              shape: BoxShape.circle,
                            ),

                        child: Icon(
                          _icons[index],
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    )))
                  else
                    Icon(
                      _icons[index],
                      color: Colors.grey,
                      size: 30,
                    ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

// Категория
class _CategoryItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;

  const _CategoryItem({
    required this.icon,
    required this.label,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: selected ? Colors.white : Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: selected ? Colors.red[300] : Colors.black),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: selected ? Colors.red[300] : Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}

// Карточка товара
class _ProductCard extends StatelessWidget {
  final String title;
  final String price;
  final Color color;
  final String image;
  final bool isNew;
  final ProductModel product;
  final UserService userService;
  final VoidCallback? onTap;

  const _ProductCard({
    required this.title,
    required this.price,
    required this.color,
    required this.image,
    required this.product,
    required this.userService,
    this.isNew = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // === Обернули Stack в GestureDetector ===
    return GestureDetector(
      onTap: onTap, // новое: вызывает переданную функцию при нажатии
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Center(
                    child: image.startsWith('assets/')
                        ? Image.asset(
                            image,
                            fit: BoxFit.contain,
                            height: 80,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(Icons.image_not_supported, size: 40);
                            },
                          )
                        : Image.file(
                            File(image),
                            fit: BoxFit.contain,
                            height: 80,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(Icons.image_not_supported, size: 40);
                            },
                          ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(price, style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: ValueListenableBuilder(
              valueListenable: HiveService.favoritesBox.listenable(),
              builder: (context, favoritesBox, _) {
                final isFavorite = userService.currentUser != null &&
                    HiveService.isFavorite(userService.currentUser!.id, product.id);
                return IconButton(
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? Colors.red : Colors.grey,
                    size: 20,
                  ),
                  onPressed: () {
                    if (userService.currentUser != null) {
                      HiveService.toggleFavorite(
                        userService.currentUser!.id,
                        product.id,
                      );
                    }
                  },
                );
              },
            ),
          ),
          if (isNew)
            Positioned(
              top: 15,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 1),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'New',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}


// Баннер
class _BannerCarousel extends StatefulWidget {
  const _BannerCarousel({Key? key}) : super(key: key);

  @override
  State<_BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<_BannerCarousel> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _banners = [
    {
      'title': 'Get the special discount',
      'subtitle': '50% OFF',
      'image': 'assets/images/29.jpg',
    },
    {
      'title': 'Summer Collection',
      'subtitle': 'New Top',
      'image': 'assets/images/7.jpg',
    },
    {
      'title': 'Exclusive Deals',
      'subtitle': 'Limit Time',
      'image': 'assets/images/14.jpg',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 160,
          width: double.infinity,
          child: PageView.builder(
            controller: _controller,
            itemCount: _banners.length,
            onPageChanged: (index) {
              setState(() => _currentPage = index);
            },
            itemBuilder: (context, index) {
              final banner = _banners[index];
              final imageProvider = banner['image']!.startsWith('http')
                  ? NetworkImage(banner['image']!) as ImageProvider
                  : AssetImage(banner['image']!);

              return Container(
                margin: const EdgeInsets.only(right: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  image: DecorationImage(
                    image: imageProvider,
                    fit: BoxFit.cover, // картинка на весь фон
                  ),
                ),
                child: Stack(
                  children: [

                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withOpacity(0.25),
                            Colors.transparent,
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                      ),
                    ),

                    // серый блок с текстом
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        width: MediaQuery.of(context).size.width * 0.35,
                        margin: const EdgeInsets.all(12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.withOpacity(0.85),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              banner['title']!,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 8,
                                fontWeight: FontWeight.w400,

                              ),

                            ),
                            const SizedBox(height: 10
                            ),
                            if (banner['subtitle']!.contains(' '))
                              Text(
                                banner['subtitle']!.split(' ')[0],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 45,
                                  fontWeight: FontWeight.bold,
                                  height: 1,
                                  shadows: [
                                    Shadow(
                                      offset: Offset(1, 2),
                                      blurRadius: 6,
                                      color: Colors.black,
                                    ),
                                  ],
                                ),
                              ),
                            if (banner['subtitle']!.contains(' '))
                              Text(
                                banner['subtitle']!.split(' ')[1],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 45,
                                  fontWeight: FontWeight.bold,
                                  height: 1,
                                  shadows: [
                                    Shadow(
                                      offset: Offset(1, 2),
                                      blurRadius: 6,
                                      color: Colors.black,
                                    ),
                                  ],
                                ),
                              ),
                            if (!banner['subtitle']!.contains(' '))
                              Text(
                                banner['subtitle']!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  height: 1,
                                  shadows: [
                                    Shadow(
                                      offset: Offset(1, 2),
                                      blurRadius: 6,
                                      color: Colors.black,
                                    ),
                                  ],
                                ),
                              ),


                          ],
                        ),
                      ),
                    ),
                    // кнопка-звезда
                    Positioned(
                      top: 12,
                      right: 12,
                      child: GestureDetector(
                        onTap: () {
                          // логика избранного
                        },
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.5),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.star,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    ),

                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_banners.length, (index) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: _currentPage == index ? 12 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: _currentPage == index
                    ? Colors.black
                    : Colors.grey.shade400,
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        ),
      ],
    );
  }
}
