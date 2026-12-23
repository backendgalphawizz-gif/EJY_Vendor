import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/data/model/response/notification_model.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/notification_provider.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/custom_app_bar.dart';
import 'package:sixvalley_vendor_app/view/base/custom_image.dart';
import 'package:sixvalley_vendor_app/view/base/app_loading.dart';
import 'package:sixvalley_vendor_app/view/base/no_data_screen.dart';
import 'package:sixvalley_vendor_app/view/base/paginated_list_view.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({Key? key}) : super(key: key);

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<NotificationProvider>(context, listen: false)
          .refreshAll(context);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;
    return DateFormat('dd/MM/yy hh:mm a').format(parsed.toLocal());
  }

  Widget _buildSummaryHeader(NotificationProvider provider) {
    final primary = Theme.of(context).primaryColor;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ColorResources.brandPrimary, ColorResources.brandPrimaryDark],
        ),
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
        boxShadow: ThemeShadow.raised(context),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.notifications_active_outlined,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: Dimensions.paddingSizeDefault),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  getTranslated('notifications', context) ?? 'Notifications',
                  style: ubuntuTitle.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${provider.unreadCount} ${getTranslated('unread', context) ?? 'unread'} • ${provider.totalCount} ${getTranslated('total', context) ?? 'total'}',
                  style: robotoRegular.copyWith(
                    color: Colors.white.withOpacity(0.92),
                    fontSize: Dimensions.fontSizeSmall,
                  ),
                ),
              ],
            ),
          ),
          if (provider.unreadCount > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                provider.unreadCount > 99 ? '99+' : '${provider.unreadCount}',
                style: robotoBold.copyWith(
                  color: primary,
                  fontSize: Dimensions.fontSizeDefault,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorResources.getHomeBg(context),
      appBar: CustomAppBar(
        title: getTranslated('notifications', context) ?? 'Notifications',
      ),
      body: Consumer<NotificationProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.notificationList.isEmpty) {
            return const AppLoading();
          }

          if (provider.notificationList.isEmpty) {
            return RefreshIndicator(
              color: Theme.of(context).primaryColor,
              onRefresh: () => provider.refreshAll(context),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                children: [
                  _buildSummaryHeader(provider),
                  SizedBox(height: MediaQuery.of(context).size.height * 0.12),
                  const NoDataScreen(
                    title: 'no_notification_found',
                    icon: Icons.notifications_none_rounded,
                  ),
                ],
              ),
            );
          }

          final imageBase = Provider.of<SplashProvider>(context, listen: false)
              .baseUrls
              ?.notificationImageUrl;

          return RefreshIndicator(
            color: Theme.of(context).primaryColor,
            onRefresh: () => provider.refreshAll(context),
            child: Scrollbar(
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                child: Column(
                  children: [
                    _buildSummaryHeader(provider),
                    PaginatedListView(
                      scrollController: _scrollController,
                      onPaginate: (offset) => provider.getNotificationList(
                        context,
                        offset ?? 1,
                        reload: false,
                        fetchCount: false,
                      ),
                      totalSize: provider.notificationModel?.totalSize,
                      offset: int.tryParse(
                              provider.notificationModel?.offset ?? '1') ??
                          1,
                      enabledPagination: provider.notificationModel == null,
                      itemView: ListView.separated(
                        itemCount: provider.notificationList.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        separatorBuilder: (_, __) => const SizedBox(
                          height: Dimensions.paddingSizeSmall,
                        ),
                        itemBuilder: (context, index) {
                          final item = provider.notificationList[index];
                          final imageUrl = item.resolveImageUrl(imageBase);
                          final dateText = _formatDate(item.createdAt);
                          return _NotificationCard(
                            item: item,
                            imageUrl: imageUrl,
                            dateText: dateText,
                            onTap: () {
                              provider.markAsSeen(context, index);
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor:
                                    ColorResources.surface(context),
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(
                                        Dimensions.radiusLarge),
                                  ),
                                ),
                                builder: (_) => _NotificationDetailSheet(
                                  item: item,
                                  imageUrl: imageUrl,
                                  dateText: dateText,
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
        },
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final NotificationItem item;
  final String? imageUrl;
  final String dateText;
  final VoidCallback onTap;

  const _NotificationCard({
    required this.item,
    required this.imageUrl,
    required this.dateText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final description = item.plainDescription;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
        boxShadow: ThemeShadow.card(context),
      ),
      child: Material(
      color: ColorResources.surface(context),
      borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: item.isUnread
                ? primary.withOpacity(0.04)
                : ColorResources.surface(context),
            borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
            border: Border.all(
              color: item.isUnread
                  ? primary.withOpacity(0.22)
                  : ColorResources.border(context),
            ),
          ),
          child: IntrinsicHeight(
            child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 4,
                color: item.isUnread ? primary : Colors.transparent,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (imageUrl != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: CustomImage(
                            image: imageUrl!,
                            width: 54,
                            height: 54,
                            fit: BoxFit.cover,
                            placeholder: Images.alarm,
                          ),
                        )
                      else
                        Container(
                          width: 54,
                          height: 54,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.notifications_outlined,
                            color: primary,
                            size: 24,
                          ),
                        ),
                      const SizedBox(width: Dimensions.paddingSizeDefault),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.title ?? 'Notification',
                                    style: robotoMedium.copyWith(
                                      fontSize: Dimensions.fontSizeDefault,
                                      color: ColorResources.textPrimary(context),
                                    ),
                                  ),
                                ),
                                if (item.isUnread)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: primary.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'New',
                                      style: robotoMedium.copyWith(
                                        color: primary,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            if ((item.sentBy ?? '').isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'From: ${item.sentBy}',
                                style: robotoRegular.copyWith(
                                  fontSize: Dimensions.fontSizeExtraSmall,
                                  color: primary.withOpacity(0.85),
                                ),
                              ),
                            ],
                            if (description.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                description,
                                maxLines: 4,
                                overflow: TextOverflow.ellipsis,
                                style: robotoRegular.copyWith(
                                  fontSize: Dimensions.fontSizeSmall,
                                  color: ColorResources.textSecondary(context),
                                  height: 1.45,
                                ),
                              ),
                            ],
                            if (dateText.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Icon(
                                    Icons.access_time,
                                    size: 14,
                                    color: ColorResources.textSecondary(context),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    dateText,
                                    style: ubuntuCaption.copyWith(
                                      color: ColorResources.textSecondary(context),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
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
  }
}

class _NotificationDetailSheet extends StatelessWidget {
  final NotificationItem item;
  final String? imageUrl;
  final String dateText;

  const _NotificationDetailSheet({
    required this.item,
    required this.imageUrl,
    required this.dateText,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final description = item.plainDescription;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            Dimensions.paddingSizeLarge,
            Dimensions.paddingSizeSmall,
            Dimensions.paddingSizeLarge,
            Dimensions.paddingSizeLarge,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(
                      bottom: Dimensions.paddingSizeDefault),
                  decoration: BoxDecoration(
                    color: ColorResources.border(context),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              if (imageUrl != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                  child: CustomImage(
                    image: imageUrl!,
                    width: double.infinity,
                    height: 180,
                    fit: BoxFit.cover,
                    placeholder: Images.alarm,
                  ),
                ),
                const SizedBox(height: Dimensions.paddingSizeDefault),
              ],
              Text(
                item.title ?? 'Notification',
                style: ubuntuTitle.copyWith(
                  color: ColorResources.textPrimary(context),
                ),
              ),
              if ((item.sentBy ?? '').isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  'From: ${item.sentBy}',
                  style: robotoRegular.copyWith(
                    fontSize: Dimensions.fontSizeSmall,
                    color: primary.withOpacity(0.85),
                  ),
                ),
              ],
              if (dateText.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  dateText,
                  style: ubuntuCaption.copyWith(
                    color: ColorResources.textSecondary(context),
                  ),
                ),
              ],
              if (description.isNotEmpty) ...[
                const SizedBox(height: Dimensions.paddingSizeDefault),
                Text(
                  description,
                  style: robotoRegular.copyWith(
                    fontSize: Dimensions.fontSizeDefault,
                    color: ColorResources.textPrimary(context),
                    height: 1.5,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
