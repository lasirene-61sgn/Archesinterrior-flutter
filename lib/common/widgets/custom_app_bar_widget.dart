import 'package:Archies_user/helper/responsive_helper.dart';
import 'package:Archies_user/main.dart';
import 'package:Archies_user/common/widgets/web_app_bar_widget.dart';
import 'package:flutter/material.dart';
import 'package:Archies_user/utill/dimensions.dart';
import 'package:Archies_user/utill/routes.dart';
import 'package:Archies_user/utill/styles.dart';

class CustomAppBarWidget extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final bool isBackButtonExist;
  final bool onlyDesktop;
  final Function? onBackPressed;
  final double space;
  final Widget? actionView;
  const CustomAppBarWidget({super.key, this.title, this.isBackButtonExist = true, this.onBackPressed, this.onlyDesktop = false, this.space = 20, this.actionView,});

  @override
  Widget build(BuildContext context) {
    return ResponsiveHelper.isDesktop(context) ? const WebAppBarWidget() : onlyDesktop ? SizedBox(height: space) : AppBar(
      title: title == null ? null : Text(title!, style: rubikMedium.copyWith(
        fontSize: Dimensions.fontSizeLarge,
        color: Theme.of(context).textTheme.bodyLarge!.color,
      )),
      centerTitle: true,
      leading: isBackButtonExist ? IconButton(
        icon: const Icon(Icons.arrow_back_ios),
        color: Theme.of(context).textTheme.bodyLarge!.color,
        onPressed: () => onBackPressed != null ? onBackPressed!()
            : Navigator.of(context).canPop() ? Navigator.pop(context)
            : RouteHelper.getMainRoute(context, action: RouteAction.pushNamedAndRemoveUntil),
      ) : const SizedBox(),
      backgroundColor: Theme.of(context).cardColor,
      elevation: 0,
      actions: [
        actionView != null ? actionView! : const SizedBox(),
      ],
    );
  }

  @override
  Size get preferredSize => Size(double.maxFinite, ResponsiveHelper.isDesktop(Get.context!) ? 90 : 50);
}
