
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:shortzz/common/extensions/common_extension.dart';
import 'package:shortzz/common/extensions/string_extension.dart';
import 'package:shortzz/common/service/api/post_service.dart';
import 'package:shortzz/common/widget/custom_image.dart';
import 'package:shortzz/common/widget/gradient_text.dart';
import 'package:shortzz/common/widget/loader_widget.dart';
import 'package:shortzz/common/widget/my_refresh_indicator.dart';
import 'package:shortzz/common/widget/no_data_widget.dart';
import 'package:shortzz/languages/languages_keys.dart';
import 'package:shortzz/model/post_story/hashtag_model.dart';
import 'package:shortzz/model/post_story/post/explore_page_model.dart';
import 'package:shortzz/model/post_story/post_model.dart';
import 'package:shortzz/screen/explore_screen/explore_screen_controller.dart';
import 'package:shortzz/screen/search_screen/search_screen.dart';
import 'package:shortzz/utilities/asset_res.dart';
import 'package:shortzz/utilities/style_res.dart';
import 'package:shortzz/utilities/text_style_custom.dart';
import 'package:shortzz/utilities/theme_res.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ExploreScreenController());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SearchScreenTopView(controller: controller),
        Expanded(
          child: Obx(() {
            final isLoading = controller.isLoading.value;
            final exploreData = controller.explorePageData.value;
            final hasData = exploreData?.highPostHashtags?.isNotEmpty ?? false;

            return MyRefreshIndicator(
              onRefresh: controller.fetchExplorePageData,
              child: isLoading && exploreData == null
                  ? const LoaderWidget()
                  : NoDataView(
                      showShow: !isLoading && !hasData,
                      title: LKey.searchPageEmptyTitle.tr,
                      description: LKey.searchPageEmptyDescription.tr,
                      child: SearchScreenGridView(
                          postList: exploreData?.highPostHashtags ?? [],
                          controller: controller),
                    ),
            );
          }),
        ),
      ],
    );
  }
}

class SearchScreenTopView extends StatelessWidget {
  final ExploreScreenController controller;

  const SearchScreenTopView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: scaffoldBackgroundColor(context),
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        children: [
          _buildSearchBar(context),
          _buildHashtagList(),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => Get.to(() => const SearchScreen()),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: bgMediumGrey(context),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.black.withValues(alpha: 0.08),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.search,
                          color: textLightGrey(context),
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            LKey.searchHere.tr,
                            style: TextStyleCustom.outFitLight300(
                              fontSize: 15,
                              color: textLightGrey(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: controller.onScanQrCode,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: StyleRes.themeGradient,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF1255b4).withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.qr_code_scanner,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHashtagList() {
    return Obx(
      () => SearchScreenHashTagView(
        hashtags: controller.explorePageData.value?.hashtags ?? [],
        controller: controller,
      ),
    );
  }
}

class SearchScreenHashTagView extends StatelessWidget {
  final List<Hashtag> hashtags;
  final ExploreScreenController controller;

  const SearchScreenHashTagView({
    super.key,
    required this.hashtags,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 35,
      margin: const EdgeInsets.only(top: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemCount: hashtags.length,
        itemBuilder: (context, index) =>
            _buildHashtagItem(context, hashtags[index]),
      ),
    );
  }

  Widget _buildHashtagItem(BuildContext context, Hashtag hashtag) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => controller.onExploreTap(hashtag.hashtag ?? ''),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF1255b4).withValues(alpha: 0.1),
                const Color(0xFF0eb0e7).withValues(alpha: 0.1),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFF1255b4).withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Text(
            '#${hashtag.hashtag}',
            style: TextStyleCustom.outFitRegular400(
              color: const Color(0xFF1255b4),
              fontSize: 14,
            ).copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class SearchScreenGridView extends StatelessWidget {
  final List<HighPostHashtags> postList;
  final ExploreScreenController controller;

  const SearchScreenGridView({
    super.key,
    required this.postList,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: postList.length,
      padding: EdgeInsets.zero,
      itemBuilder: (context, index) {
        final highPostHashtags = postList[index];
        final posts = _preparePostList(highPostHashtags);
        if (postList.isEmpty) {
          return const SizedBox();
        }
        return Column(
          children: [
            _buildHashtagHeader(context, highPostHashtags),
            _buildPostGrid(context, posts),
          ],
        );
      },
    );
  }

  List<Post> _preparePostList(HighPostHashtags highPostHashtags) {
    final posts = List<Post>.from(highPostHashtags.postList ?? []);

    if (posts.length >= 5) {
      final reelPostIndex =
          posts.indexWhere((p) => p.postType == PostType.reel);
      if (reelPostIndex != -1) {
        final reelPost = posts.removeAt(reelPostIndex);
        posts.insert(2, reelPost);
      }
    }
    return posts;
  }

  Widget _buildHashtagHeader(
      BuildContext context, HighPostHashtags highPostHashtags) {
    return Padding(
      padding:
          const EdgeInsets.only(left: 10.0, right: 10, top: 12, bottom: 12),
      child: Row(
        children: [
          _buildHashtagIcon(context),
          const SizedBox(width: 10),
          _buildHashtagInfo(highPostHashtags, context),
          _buildExploreButton(highPostHashtags, context),
        ],
      ),
    );
  }

  Widget _buildHashtagIcon(BuildContext context) {
    return Container(
      height: 38,
      width: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: themeAccentSolid(context).withValues(alpha: .2),
          width: 1.5,
        ),
      ),
      child: GradientText(
        '#',
        gradient: StyleRes.themeGradient,
        style: TextStyleCustom.outFitMedium500(fontSize: 22),
      ),
    );
  }

  Widget _buildHashtagInfo(
      HighPostHashtags highPostHashtags, BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            highPostHashtags.hashtag ?? '',
            style: TextStyleCustom.unboundedSemiBold600(
              color: textDarkGrey(context),
            ),
          ),
          Text(
            '${(highPostHashtags.postCount?.toInt() ?? 0).numberFormat} ${LKey.posts.tr}',
            style: TextStyleCustom.outFitLight300(
              color: textLightGrey(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExploreButton(
      HighPostHashtags highPostHashtags, BuildContext context) {
    return InkWell(
      onTap: () => controller.onExploreTap(highPostHashtags.hashtag),
      child: Row(
        children: [
          Text(
            LKey.explore.tr,
            style: TextStyleCustom.outFitLight300(
              color: textLightGrey(context),
            ),
          ),
          Image.asset(
            AssetRes.icRightArrow,
            color: textLightGrey(context),
            height: 20,
          ),
        ],
      ),
    );
  }

  Widget _buildPostGrid(BuildContext context, List<Post> posts) {
    return GridView.builder(
      primary: false,
      shrinkWrap: true,
      itemCount: posts.length >= 5 ? 5 : posts.length,
      padding: EdgeInsets.zero,
      gridDelegate: SliverQuiltedGridDelegate(
          crossAxisCount: 3,
          mainAxisSpacing: 1.5,
          crossAxisSpacing: 1.5,
          repeatPattern: QuiltedGridRepeatPattern.inverted,
          pattern: _getGridPattern(posts.length)),
      itemBuilder: (context, index) => _buildPostItem(context, posts[index]),
    );
  }

  List<QuiltedGridTile> _getGridPattern(int postCount) {
    return [
      const QuiltedGridTile(1, 1),
      const QuiltedGridTile(1, 1),
      postCount <= 4
          ? const QuiltedGridTile(1, 1)
          : const QuiltedGridTile(2, 1),
      const QuiltedGridTile(1, 1),
      const QuiltedGridTile(1, 1),
    ];
  }

  Widget _buildPostItem(BuildContext context, Post post) {
    final image =
        (post.postType == PostType.image && (post.images?.isNotEmpty ?? false)
                ? post.images!.first.image
                : post.thumbnail)
            ?.addBaseURL();

    return InkWell(
      onTap: () => controller.onPostTap(post),
      child: CustomImage(
        size: const Size(double.infinity, double.infinity),
        radius: 0,
        image: image,
        isShowPlaceHolder: true,
      ),
    );
  }
}
