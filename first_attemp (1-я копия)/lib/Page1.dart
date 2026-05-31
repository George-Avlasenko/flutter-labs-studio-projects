import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:io';
import 'Page2.dart';
import 'detail_page.dart';
import 'wifi_page.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'models/product_model.dart';
import 'widgets/user_selector.dart';
import 'pages/product_detail_page.dart';
import 'pages/product_edit_page.dart';
import 'pages/favorites_page.dart';
import 'pages/admin_page.dart';
import 'pages/profile_page.dart';
import 'bloc/product/product_bloc.dart';
import 'bloc/product/product_state.dart';
import 'bloc/favorite/favorite_bloc.dart';
import 'bloc/favorite/favorite_event.dart';
import 'bloc/favorite/favorite_state.dart';
import 'bloc/user/user_bloc.dart';
import 'bloc/user/user_state.dart';
import 'services/remote_config_service.dart';
import 'widgets/animated_favorite_button.dart';

class Page1 extends StatefulWidget {
  const Page1({super.key});

  @override
  State<Page1> createState() => _Page1State();
}

class _Page1State extends State<Page1> with SingleTickerProviderStateMixin {
  late final AnimationController _searchAnimationController;
  late final Animation<double> _searchAnimation;
  bool _introAnimationsEnabled = false;

  @override
  void initState() {
    super.initState();
     WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadFavorites();
    });

    _searchAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
     _searchAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _searchAnimationController,
        curve: Curves.easeInOut,
      ),
    );
    _searchAnimationController.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _introAnimationsEnabled = true);
      }
    });
  }

  @override
  void dispose() {
    _searchAnimationController.dispose();
    super.dispose();
  }
  
  void _loadFavorites() {
    final userState = context.read<UserBloc>().state;
    if (userState is UserLoaded && 
        userState.currentUser != null && 
        userState.currentUser!.id.isNotEmpty) {
      context.read<FavoriteBloc>().add(LoadFavoritesEvent(userState.currentUser!.id));
    }
  }
  
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadFavorites();
    });
  }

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
                      BlocBuilder<UserBloc, UserState>(
                        builder: (context, userState) {
                          final isManager = userState is UserLoaded && userState.isManager;
                          if (isManager) {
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
                                key: const Key('test_add_product_btn'),
                                padding: EdgeInsets.zero,
                                iconSize: 18,
                                icon: const Icon(Icons.add, color: Colors.red),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const ProductEditPage(),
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
                      BlocBuilder<UserBloc, UserState>(
                        builder: (context, userState) {
                          final currentUser = userState is UserLoaded ? userState.currentUser : null;
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const ProfilePage(),
                                ),
                              );
                            },
                            child: CircleAvatar(
                        radius: 18,
                              backgroundColor: Colors.red[300],
                              child: Text(
                                currentUser?.name[0].toUpperCase() ?? 'U',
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
              FadeTransition(
                opacity: _searchAnimation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, -0.3),
                    end: Offset.zero,
                  ).animate(_searchAnimation),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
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
                          margin: const EdgeInsets.only(left: 5),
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
                ),
              ),

              const SizedBox(height: 16),

              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.0, end: _introAnimationsEnabled ? 1.0 : 0.0),
                duration: const Duration(milliseconds: 1400),
                curve: Curves.easeInOut,
                builder: (context, opacity, child) {
                  return Opacity(
                    opacity: opacity,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 1400),
                      curve: Curves.easeInOut,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: const EdgeInsets.all(0),
                      child: child,
                    ),
                  );
                },
                child: const _BannerCarousel(),
              ),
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
                    _CategoryItem(
                      icon: Icons.directions_run,
                      label: 'Footwear',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const Page2()),
                        );
                      },
                    ),
                    _CategoryItem(icon: Icons.watch, label: 'Watch'),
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



              BlocBuilder<ProductBloc, ProductState>(
                builder: (context, productState) {
                  if (productState is ProductLoaded) {
                    final products = productState.products;
                  
                  if (products.isEmpty) {
                    return const Center(child: Text('Нет товаров'));
                  }

                  return _StaggeredProductGrid(
                    products: products,
                    buildCard: (context, product) {
                      return _ProductCard(
                        title: product.name,
                        price: '\$${product.price.toStringAsFixed(2)}',
                        color: const Color(0xFFDFF7D9),
                        image: product.imagePath,
                        product: product,
                        isNew: product.badge != null,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ProductDetailPage(
                                productId: product.id,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                  }
                  return const Center(child: Text('Нет товаров'));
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
    return BlocBuilder<UserBloc, UserState>(
      builder: (context, userState) {
        final isAdmin = userState is UserLoaded && userState.isAdmin;
        final likesEnabled = RemoteConfigService().isLikeButtonEnabled;
    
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
            key: switch (index) {
              0 => const Key('nav_home'),
              1 => const Key('nav_favorites'),
              4 => const Key('nav_profile'),
              _ => Key('nav_$index'),
            },
            onTap: () {
              // Навигация
              if (index == 0) {
                // Домашняя страница - сбрасываем на первый элемент
                setState(() => _selectedIndex = 0);
              } else if (index == 1) {
                // Избранное
                if (!likesEnabled) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Лайки отключены (Remote Config)')),
                  );
                  if (mounted) {
                    setState(() => _selectedIndex = 0);
                  }
                  return;
                }
                setState(() => _selectedIndex = index);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FavoritesPage(),
                  ),
                ).then((_) {
                  // При возврате сбрасываем на первый элемент
                  if (mounted) {
                    setState(() => _selectedIndex = 0);
                  }
                });
              } else if (index == 4) {
                setState(() => _selectedIndex = index);
                if (isAdmin) {
                // Админ панель
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AdminPage(),
                  ),
                ).then((_) {
                  // При возврате сбрасываем на первый элемент
                  if (mounted) {
                    setState(() => _selectedIndex = 0);
                  }
                });
                } else {
                  // Профиль пользователя
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProfilePage(),
                    ),
                  ).then((_) {
                    // При возврате сбрасываем на первый элемент
                    if (mounted) {
                      setState(() => _selectedIndex = 0);
                    }
                  });
                }
              } else {
                setState(() => _selectedIndex = index);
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
                            ),
                          ),
                        )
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
      },
    );
  }
}

// Категория
class _CategoryItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const _CategoryItem({
    super.key,
    required this.icon,
    required this.label,
    this.selected = false,
    this.onTap,
  });

  @override
  State<_CategoryItem> createState() => _CategoryItemState();
}

class _CategoryItemState extends State<_CategoryItem> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.9 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeInOut,
        child: Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(widget.icon, color: widget.selected ? Colors.red[300] : Colors.black),
              const SizedBox(width: 4),
              Text(
                widget.label,
                style: TextStyle(
                  color: widget.selected ? Colors.red[300] : Colors.black,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Карточка товара
class _ProductCard extends StatefulWidget {
  final String title;
  final String price;
  final Color color;
  final String image;
  final bool isNew;
  final ProductModel product;
  final VoidCallback? onTap;

  const _ProductCard({
    super.key,
    required this.title,
    required this.price,
    required this.color,
    required this.image,
    required this.product,
    this.isNew = false,
    this.onTap,
  });

  @override
  State<_ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<_ProductCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: Stack(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            transform: Matrix4.identity()..scale(_isPressed ? 0.95 : 1.0),
            decoration: BoxDecoration(
              color: widget.color,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(_isPressed ? 0.04 : 0.08),
                  blurRadius: _isPressed ? 3 : 6,
                  offset: Offset(0, _isPressed ? 2 : 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Center(
                    child: widget.image.startsWith('assets/')
                        ? Image.asset(
                            widget.image,
                            fit: BoxFit.contain,
                            height: 80,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(Icons.image_not_supported, size: 40);
                            },
                          )
                        : Image.file(
                            File(widget.image),
                            fit: BoxFit.contain,
                            height: 80,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(Icons.image_not_supported, size: 40);
                            },
                          ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(widget.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(widget.price, style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: BlocBuilder<UserBloc, UserState>(
              builder: (context, userState) {
                final remoteConfig = RemoteConfigService();
                if (!remoteConfig.isLikeButtonEnabled) {
                  return const SizedBox.shrink();
                }
                final currentUser = userState is UserLoaded ? userState.currentUser : null;
                if (currentUser == null) {
                  return const SizedBox.shrink();
                }
                return BlocBuilder<FavoriteBloc, FavoriteState>(
                  builder: (context, favoriteState) {
                    bool isFavorite = false;
                    if (favoriteState is FavoriteLoaded) {
                      isFavorite = favoriteState.favoriteProducts
                          .any((p) => p.id == widget.product.id);
                    }
                    return AnimatedFavoriteButton(
                      key: Key('favorite_btn_${widget.product.id}'),
                      isFavorite: isFavorite,
                      onTap: () {
                        context.read<FavoriteBloc>().add(
                              ToggleFavoriteEvent(currentUser.id, widget.product.id),
                            );
                      },
                    );
                  },
                );
              },
            ),
          ),
          if (widget.isNew)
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

class _StaggeredProductGrid extends StatefulWidget {
  final List<ProductModel> products;
  final Widget Function(BuildContext context, ProductModel product) buildCard;

  const _StaggeredProductGrid({
    required this.products,
    required this.buildCard,
  });

  @override
  State<_StaggeredProductGrid> createState() => _StaggeredProductGridState();
}

class _StaggeredProductGridState extends State<_StaggeredProductGrid>
    with SingleTickerProviderStateMixin {
  late final AnimationController _staggerController;

  @override
  void initState() {
    super.initState();
    _staggerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );
    _staggerController.forward();
  }

  @override
  void dispose() {
    _staggerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: widget.products.length,
      itemBuilder: (context, index) {
        final product = widget.products[index];

        final delay = index * 0.14;
        final animation = Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(
            parent: _staggerController,
            curve: Interval(
              delay.clamp(0.0, 0.85),
              (delay + 0.14).clamp(0.0, 1.0),
              curve: Curves.easeOut,
            ),
          ),
        );

        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.3),
              end: Offset.zero,
            ).animate(animation),
            child: ScaleTransition(
              scale: animation,
              child: widget.buildCard(context, product),
            ),
          ),
        );
      },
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