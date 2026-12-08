import 'package:shadcn_flutter/shadcn_flutter.dart';

import 'tokens.dart';

class Icons2 {
  Icons2._();

  static const IconData email = Icons2.mail;

  static const IconData home = LucideIcons.house;
  static const IconData community = LucideIcons.users;
  static const IconData payments = LucideIcons.receiptText;
  static const IconData help = LucideIcons.lifeBuoy;
  static const IconData profile = LucideIcons.userRound;

  static const IconData visitors = LucideIcons.userPlus;
  static const IconData amenities = LucideIcons.dumbbell;
  static const IconData marketplace = LucideIcons.store;
  static const IconData property = LucideIcons.building2;
  static const IconData documents = LucideIcons.fileText;
  static const IconData domesticHelp = LucideIcons.handHeart;
  static const IconData emergency = LucideIcons.siren;
  static const IconData vehicles = LucideIcons.car;
  static const IconData chat = LucideIcons.messageSquare;
  static const IconData directory = LucideIcons.contactRound;
  static const IconData notices = LucideIcons.megaphone;
  static const IconData invoices = LucideIcons.fileSpreadsheet;
  static const IconData complaints = LucideIcons.ticket;

  static const IconData guard = LucideIcons.shieldCheck;
  static const IconData gate = LucideIcons.doorOpen;
  static const IconData deliveries = LucideIcons.package;
  static const IconData lostFound = LucideIcons.search;
  static const IconData incidents = LucideIcons.triangleAlert;
  static const IconData scan = LucideIcons.scanLine;

  static const IconData approvals = LucideIcons.clipboardCheck;
  static const IconData residents = LucideIcons.contactRound;
  static const IconData roles = LucideIcons.keyRound;
  static const IconData finance = LucideIcons.indianRupee;
  static const IconData staff = LucideIcons.briefcaseBusiness;
  static const IconData vendors = LucideIcons.truck;
  static const IconData setup = LucideIcons.settings2;
  static const IconData reports = LucideIcons.chartColumn;
  static const IconData support = LucideIcons.headset;
  static const IconData security = LucideIcons.shieldAlert;
  static const IconData communications = LucideIcons.send;
  static const IconData administrators = LucideIcons.userCog;

  static const IconData societies = LucideIcons.building;
  static const IconData platform = LucideIcons.layoutDashboard;
  static const IconData monitoring = LucideIcons.activity;
  static const IconData audit = LucideIcons.history;
  static const IconData templates = LucideIcons.fileCog;

  static const IconData add = LucideIcons.plus;
  static const IconData edit = LucideIcons.pencil;
  static const IconData delete = LucideIcons.trash2;
  static const IconData save = LucideIcons.check;
  static const IconData cancel = LucideIcons.x;
  static const IconData close = LucideIcons.x;
  static const IconData search = LucideIcons.search;
  static const IconData filter = LucideIcons.listFilter;
  static const IconData refresh = LucideIcons.rotateCw;
  static const IconData more = LucideIcons.ellipsisVertical;
  static const IconData back = LucideIcons.chevronLeft;
  static const IconData forward = LucideIcons.chevronRight;
  static const IconData expand = LucideIcons.chevronDown;
  static const IconData collapse = LucideIcons.chevronUp;
  static const IconData external = LucideIcons.externalLink;
  static const IconData download = LucideIcons.download;
  static const IconData upload = LucideIcons.upload;
  static const IconData camera = LucideIcons.camera;
  static const IconData image = LucideIcons.image;
  static const IconData file = LucideIcons.paperclip;
  static const IconData share = LucideIcons.share2;
  static const IconData logout = LucideIcons.logOut;
  static const IconData settings = LucideIcons.settings;
  static const IconData notifications = LucideIcons.bell;
  static const IconData notificationOff = LucideIcons.bellOff;
  static const IconData theme = LucideIcons.sunMoon;
  static const IconData switchIcon = LucideIcons.arrowLeftRight;

  static const IconData empty = LucideIcons.inbox;
  static const IconData error = LucideIcons.circleAlert;
  static const IconData warning = LucideIcons.triangleAlert;
  static const IconData success = LucideIcons.circleCheck;
  static const IconData pending = LucideIcons.clock;
  static const IconData info = LucideIcons.info;
  static const IconData offline = LucideIcons.cloudOff;

  static const IconData flat = LucideIcons.doorClosed;
  static const IconData tower = LucideIcons.building2;
  static const IconData family = LucideIcons.usersRound;
  static const IconData move = LucideIcons.truck;
  static const IconData poll = LucideIcons.chartNoAxesColumn;
  static const IconData like = LucideIcons.thumbsUp;
  static const IconData comment = LucideIcons.messageCircle;
  static const IconData star = LucideIcons.star;
  static const IconData pin = LucideIcons.mapPin;
  static const IconData phone = LucideIcons.phone;
  static const IconData mail = LucideIcons.mail;
  static const IconData password = LucideIcons.lockKeyhole;
  static const IconData visibility = LucideIcons.eye;
  static const IconData visibilityOff = LucideIcons.eyeOff;
  static const IconData calendar = LucideIcons.calendarDays;
  static const IconData clock = LucideIcons.clock;
  static const IconData panic = LucideIcons.siren;
  static const IconData wifiOff = LucideIcons.wifiOff;
}

class IconSize {
  IconSize._();

  static const double inline = 16;
  static const double row = 18;
  static const double header = 20;
  static const double hero = 24;
  static const double empty = 32;

  static const double nav = 22;
}

Color iconColor(BuildContext context) => Tokens.inkFaint;

Color iconAccent(BuildContext context) => Tokens.accent;

Color iconDanger(BuildContext context) => Tokens.danger;

class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size = IconSize.row,
    this.color,
    this.semanticLabel,
  });

  final IconData icon;
  final double size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon,
      size: size,
      color: color ?? iconColor(context),
      semanticLabel: semanticLabel,
    );
  }
}

extension Icons2Aliases on Icons2 {
  static const IconData email = Icons2.mail;
}
