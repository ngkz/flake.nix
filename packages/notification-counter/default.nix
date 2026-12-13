# Notification Counter GNOME Shell extension
#
# Vendored because nixpkgs 26.11 only has v13, which does not declare GNOME 51
# support.
{ gnomeExtensions }:
gnomeExtensions.buildShellExtension {
  uuid = "NotificationCounter@coolllsk";
  name = "Notification Counter";
  pname = "notification-counter";
  description = "Shows number of notifications in queue.";
  link = "https://github.com/vkrizan/NotificationCounter";
  version = 15;
  sha256 = "sha256-VWm8O1ak6KhHbNkd/ODl5TDbVDUvTdeqsdmWclx8rO0=";
  metadata = "ewogICJfZ2VuZXJhdGVkIjogIkdlbmVyYXRlZCBieSBTd2VldFRvb3RoLCBkbyBub3QgZWRpdCIsCiAgImRlc2NyaXB0aW9uIjogIlNob3dzIG51bWJlciBvZiBub3RpZmljYXRpb25zIGluIHF1ZXVlLiIsCiAgIm5hbWUiOiAiTm90aWZpY2F0aW9uIENvdW50ZXIiLAogICJzaGVsbC12ZXJzaW9uIjogWwogICAgIjQ2IiwKICAgICI0NyIsCiAgICAiNDgiLAogICAgIjQ5IiwKICAgICI1MCIsCiAgICAiNTEiCiAgXSwKICAidXJsIjogImh0dHBzOi8vZ2l0aHViLmNvbS92a3JpemFuL05vdGlmaWNhdGlvbkNvdW50ZXIiLAogICJ1dWlkIjogIk5vdGlmaWNhdGlvbkNvdW50ZXJAY29vbGxsc2siLAogICJ2ZXJzaW9uIjogMTUKfQ==";
}
