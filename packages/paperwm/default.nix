# PaperWM GNOME Shell extension
#
# Vendored because nixpkgs 26.11 only has v148, which does not declare GNOME 51
# support.
#
# Local patches, both in tiling.js:
#
# paperwm-minimize-on-map.patch - three minimisation fixes:
#  - a window minimised before its first paint never emits
#    MetaWindowActor::first-frame, which is the only place PaperWM inserts a new
#    window into its space, so it was never tiled;
#  - unmakeScratch() ran on LATER_IDLE, i.e. after the paint that inserts the
#    window, so the un-stick landed too late; use LATER_RESIZE;
#  - layout()/animate() showed and moved windows that are still in the space (or
#    in _floating) while mutter has them minimised, which looks like "minimise
#    does nothing" because mutter only re-syncs WindowActor visibility once an
#    effect completes.
#
# paperwm-scratch-winprop-focus.patch - focus the window a winprop moves to the
# scratch layer. Upstream only applies the winprop `focus` key together with
# `spaceIndex`, so a scratch popup is raised but keeps no keyboard.
{ gnomeExtensions }:
let
  extension = gnomeExtensions.buildShellExtension {
    uuid = "paperwm@paperwm.github.com";
    name = "PaperWM";
    pname = "paperwm";
    description = "Tiling window manager with a twist";
    link = "https://github.com/paperwm/PaperWM";
    version = 152;
    sha256 = "sha256-9h9uS+v+k6XKr7IMm9slkms4mMBq8rW5kZyUPFnoz/4=";
    metadata = "ewogICJfZ2VuZXJhdGVkIjogIkdlbmVyYXRlZCBieSBTd2VldFRvb3RoLCBkbyBub3QgZWRpdCIsCiAgImRlc2NyaXB0aW9uIjogIlRpbGluZyB3aW5kb3cgbWFuYWdlciB3aXRoIGEgdHdpc3QiLAogICJuYW1lIjogIlBhcGVyV00iLAogICJzZXR0aW5ncy1zY2hlbWEiOiAib3JnLmdub21lLnNoZWxsLmV4dGVuc2lvbnMucGFwZXJ3bSIsCiAgInNoZWxsLXZlcnNpb24iOiBbCiAgICAiNDUiLAogICAgIjQ2IiwKICAgICI0NyIsCiAgICAiNDgiLAogICAgIjQ5IiwKICAgICI1MCIsCiAgICAiNTEiCiAgXSwKICAidXJsIjogImh0dHBzOi8vZ2l0aHViLmNvbS9wYXBlcndtL1BhcGVyV00iLAogICJ1dWlkIjogInBhcGVyd21AcGFwZXJ3bS5naXRodWIuY29tIiwKICAidmVyc2lvbiI6IDE1MiwKICAidmVyc2lvbi1uYW1lIjogIjUxLjAuMCIKfQ==";
  };
in
extension.overrideAttrs (
  final: prev: {
    # buildShellExtension takes no `patches` argument
    patches = (prev.patches or [ ]) ++ [
      # XXX https://github.com/paperwm/PaperWM/issues/1145
      ./paperwm-minimize-on-map.patch
      ./paperwm-scratch-winprop-focus.patch
    ];
  }
)
