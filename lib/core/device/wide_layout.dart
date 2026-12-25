import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'device_preferences.dart';
import 'phone_design.dart';

/// Tampilan komputer: menu di kiri dan panel di kanan. Web di jendela yang
/// sempit atau di browser HP tetap memakai menu bawah.
bool wideLayout(BuildContext context) =>
    !phoneDesign && MediaQuery.sizeOf(context).width >= 1000;

/// Panel kanan berikut jaraknya ke isi halaman.
const sidePanelWidth = 392.0;

/// Menu samping sedang diperkecil jadi ikon. Diingat di perangkat ini.
class SideMenuSmall extends Notifier<bool> {
  static const _key = 'side_menu_small';

  @override
  bool build() => ref.watch(devicePreferencesProvider).read(_key).isNotEmpty;

  void toggle() {
    state = !state;
    ref.read(devicePreferencesProvider).write(_key, [if (state) 'ya']);
  }
}

final sideMenuSmallProvider = NotifierProvider<SideMenuSmall, bool>(
  SideMenuSmall.new,
);

double sideMenuWidth({required bool small}) => small ? 78 : 220;
