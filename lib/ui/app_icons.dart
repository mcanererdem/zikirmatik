import 'package:flutter/material.dart';

/// Shared rounded icons so opened pages, dialogs, and the home bar stay consistent.
abstract final class AppIcons {
  static const IconData back = Icons.arrow_back_rounded;
  static const IconData close = Icons.close_rounded;
  static const IconData settings = Icons.tune_rounded;
  static const IconData profile = Icons.person_outline_rounded;
  static const IconData statistics = Icons.bar_chart_rounded;
  // Material's leaderboard glyph is another bar chart, so it reads as statistics.
  static const IconData leaderboard = Icons.format_list_numbered_rounded;
  static const IconData trophies = Icons.emoji_events_rounded;
  static const IconData goals = Icons.flag_outlined;
  static const IconData refresh = Icons.refresh_rounded;
  static const IconData download = Icons.file_download_outlined;
  static const IconData theme = Icons.palette_outlined;
  static const IconData language = Icons.translate_rounded;
  static const IconData reminders = Icons.notifications_none_rounded;
  static const IconData schedule = Icons.schedule_rounded;
  static const IconData chevron = Icons.chevron_right_rounded;
  static const IconData check = Icons.check_rounded;
  static const IconData lock = Icons.lock_outline_rounded;
  static const IconData offline = Icons.wifi_off_rounded;
  static const IconData zikr = Icons.menu_book_rounded;
  static const IconData add = Icons.add_rounded;
  static const IconData edit = Icons.edit_outlined;
  static const IconData delete = Icons.delete_outline_rounded;
  static const IconData share = Icons.ios_share_rounded;
  static const IconData about = Icons.info_outline_rounded;
  static const IconData support = Icons.mail_outline_rounded;
  static const IconData importExport = Icons.import_export_rounded;
  static const IconData weekly = Icons.date_range_rounded;
  static const IconData monthly = Icons.calendar_month_rounded;
  static const IconData average = Icons.trending_up_rounded;
  static const IconData total = Icons.auto_awesome_rounded;
}
