import 'package:Archies_user/common/enums/footer_type_enum.dart';
import 'package:Archies_user/common/models/config_model.dart';
import 'package:Archies_user/features/support/widgets/support_card_widget.dart';
import 'package:Archies_user/helper/responsive_helper.dart';
import 'package:Archies_user/localization/language_constrants.dart';
import 'package:Archies_user/features/splash/providers/splash_provider.dart';
import 'package:Archies_user/utill/dimensions.dart';
import 'package:Archies_user/utill/images.dart';
import 'package:Archies_user/utill/styles.dart';
import 'package:Archies_user/common/widgets/custom_app_bar_widget.dart';
import 'package:Archies_user/common/widgets/custom_shadow_widget.dart';
import 'package:Archies_user/common/widgets/footer_web_widget.dart';
import 'package:Archies_user/common/widgets/web_app_bar_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher_string.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ConfigModel? configModel = Provider.of<SplashProvider>(context, listen: false).configModel;

    return Scaffold(
      appBar: (ResponsiveHelper.isDesktop(context) ? const PreferredSize(preferredSize: Size.fromHeight(90), child: WebAppBarWidget()) : CustomAppBarWidget(title: getTranslated('help_and_support', context))) as PreferredSizeWidget?,
      body: CustomScrollView(slivers: [
        SliverToBoxAdapter(child: Center(child: SizedBox(
          width: Dimensions.webScreenWidth,
          child: CustomShadowWidget(
            isActive: ResponsiveHelper.isDesktop(context) ? true : false,
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveHelper.isDesktop(context) ? 300 : Dimensions.paddingSizeExtraLarge,
              vertical: ResponsiveHelper.isDesktop(context) ? Dimensions.paddingSizeLarge : 0,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: ResponsiveHelper.isDesktop(context) ? 0 : Dimensions.paddingSizeLarge),
              child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [

                Align(alignment: Alignment.center, child: SvgPicture.asset(Images.support, height: 300, width: 300)),
                const SizedBox(height: 20),

                Text(getTranslated('need_any_help', context), style: rubikBold.copyWith(
                  fontSize: Dimensions.fontSizeExtraLarge,
                  fontWeight: FontWeight.w800,
                )),
                const SizedBox(height: Dimensions.paddingSizeDefault),

                Text(
                  getTranslated('communicate_with_our_support_team', context),
                  style: rubikRegular.copyWith(color: Theme.of(context).textTheme.titleMedium?.color?.withValues(alpha: 0.4)),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: Dimensions.paddingSizeLarge),

                SupportCardWidget(
                  title: configModel?.ecommerceAddress ?? '',
                  icon: Images.branchIcon,
                  onTap: (){},
                ),
                const SizedBox(height: Dimensions.paddingSizeDefault),

                SupportCardWidget(
                  title: configModel?.ecommercePhone ?? '',
                  icon: Images.callIcon,
                  onTap: ()=> launchUrlString('tel:${configModel?.ecommercePhone}', mode: LaunchMode.externalApplication),
                ),
                const SizedBox(height: Dimensions.paddingSizeDefault),

                SupportCardWidget(
                  title: configModel?.ecommerceEmail ?? '',
                  icon: Images.messageIcon,
                  onTap: () async {
                    await launchUrl(Uri.parse('mailto:${configModel?.ecommerceEmail ?? ''}'), mode: LaunchMode.externalApplication);

                  },
                ),
                const SizedBox(height: Dimensions.paddingSizeDefault),
              ]),
            ),
          ),
        ))),

        const FooterWebWidget(footerType: FooterType.sliver),


      ]),
    );
  }
}

