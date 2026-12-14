import 'package:share_plus/share_plus.dart';

import '../constants/app_strings.dart';
import '../models/post.dart';

/// US-057: shares a post as text through WhatsApp, Viber, Messenger or any
/// app the phone offers. The message has the shop, the item, the price and a
/// link, and never any of my measurements (AC4).
class SharePost {
  SharePost._();

  /// The link a friend taps. On a phone with NAAP, Android offers to open it
  /// in the app (AndroidManifest.xml), which goes straight to the post.
  static String link(Post post) => 'https://naap-48a5d.web.app/p/${post.id}';

  /// The message text. Pure, so it is tested without a phone.
  static String message(Post post) =>
      AppStrings.shareMessage(post.shopName, post.title, post.priceNpr, link(post));

  /// A post link the app was opened with, kept until the splash has signed
  /// the person in. Null when the app was opened normally.
  static String? pendingPostId;

  /// The post id in a link like https://naap-48a5d.web.app/p/abc, or null.
  static String? postIdFrom(String? link) {
    final path = Uri.tryParse(link ?? '')?.pathSegments ?? const [];
    return path.length == 2 && path[0] == 'p' && path[1].isNotEmpty ? path[1] : null;
  }

  static Future<void> share(Post post) => SharePlus.instance.share(ShareParams(text: message(post)));
}
