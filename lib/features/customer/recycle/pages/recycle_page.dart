import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/components/my_button.dart';
import 'package:recycler_app_mobile/core/components/app_top_bar.dart';
import 'package:provider/provider.dart';
import '../data/models/material_item.dart';
import '../presentation/providers/materials_provider.dart';
import '../presentation/providers/locations_provider.dart';
import 'package:recycler_app_mobile/core/routes/app_routes.dart';

/// Recycle tab: material selection carousel to kick off submissions.
class RecyclePage extends StatefulWidget {
  final VoidCallback? onBack;
  const RecyclePage({super.key, this.onBack});

  @override
  State<RecyclePage> createState() => _RecyclePageState();
}

class _RecyclePageState extends State<RecyclePage> {
  late final PageController _pageController;
  int _currentIndex = 0;

  // Helper to get current material from provider list
  MaterialItem? _currentMaterial(List<MaterialItem> materials) =>
      materials.isNotEmpty ? materials[_currentIndex] : null;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.85);
    // Prefetch locations early so they're ready when user navigates to submission entry
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LocationsProvider>().prefetchLocations();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background wireframe pattern
          SvgPicture.asset(
            'assets/images/general/wireframe.svg',
            fit: BoxFit.cover,
          ),
          Column(
            children: [
              // Top App Bar
              AppTopBar(title: 'Recycle', showBack: true, onBack: widget.onBack),
              // Section title
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Align(
                  alignment: Alignment.center,
                  child: Text(
                    'Select Material Type',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Carousel
              Expanded(
                child: Consumer<MaterialsProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final materials = provider.materials;
                    if (materials.isEmpty) {
                      return const Center(
                        child: Text(
                          'No materials available',
                          style: TextStyle(fontSize: 16, color: AppColors.greyText),
                        ),
                      );
                    }
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: 260,
                          child: PageView.builder(
                            controller: _pageController,
                            itemCount: materials.length,
                            onPageChanged: (idx) => setState(() => _currentIndex = idx),
                            itemBuilder: (context, index) {
                              final material = materials[index];
                              return Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: _buildMaterialSlide(material),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Page indicator
                        _buildPageIndicator(materials.length),
                      ],
                    );
                  },
                ),
              ),

              // Continue button
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                child: Consumer<MaterialsProvider>(
                  builder: (context, provider, _) {
                    final hasData = provider.hasData;
                    return MyButton(
                      fullWidth: true,
                      buttonText: 'Continue',
                      onTap: () {
                        final materials = provider.materials;
                        final current = _currentMaterial(materials);
                        if (current == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please select a material'),
                              duration: Duration(milliseconds: 1200),
                            ),
                          );
                          return;
                        }
                        debugPrint('Selected material: ${current.name}');
                        Navigator.pushNamed(
                          context,
                          AppRoutes.recycleEntry,
                          arguments: current,
                        );
                      },
                      isDisabled: !hasData,
                      backgroundColor: AppColors.accent,
                      foregroundColor: AppColors.black,
                    );
                  },
                ),
              )
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMaterialSlide(MaterialItem material) {
    return Column(
      children: [
        Expanded(
          child: SvgPicture.asset(
            material.asset,
            width: double.infinity,
            height: 140,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          material.name,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
        ),
      ],
    );
  }

  Widget _buildPageIndicator(int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < count; i++) ...[
          SvgPicture.asset(
            i == _currentIndex
                ? 'assets/images/home/indicator-1.svg'
                : 'assets/images/home/indicator-2.svg',
            width: i == _currentIndex ? 20 : 6,
            height: 6,
          ),
          if (i != count - 1) const SizedBox(width: 6),
        ]
      ],
    );
  }
}
