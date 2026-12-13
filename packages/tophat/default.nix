# TopHat GNOME Shell extension
#
# Vendored because the last upstream release (v24) predates GNOME 51 and
# metadata.json is patched to declare shell 51.
{ gnomeExtensions }:
gnomeExtensions.buildShellExtension {
  uuid = "tophat@fflewddur.github.io";
  name = "TopHat";
  pname = "tophat";
  description = "View CPU, memory, disk, and network activity in the GNOME top bar.";
  link = "https://github.com/fflewddur/tophat";
  version = 24;
  sha256 = "sha256-99IkWhKfySs2Bho3vIErs4H5d0KKBm8ReamBR8rzC74=";
  metadata = "ewogICJfZ2VuZXJhdGVkIjogIkdlbmVyYXRlZCBieSBTd2VldFRvb3RoLCBkbyBub3QgZWRpdCIsCiAgImRlc2NyaXB0aW9uIjogIlZpZXcgQ1BVLCBtZW1vcnksIGRpc2ssIGFuZCBuZXR3b3JrIGFjdGl2aXR5IGluIHRoZSBHTk9NRSB0b3AgYmFyLiIsCiAgImdldHRleHQtZG9tYWluIjogInRvcGhhdEBmZmxld2RkdXIuZ2l0aHViLmlvIiwKICAibmFtZSI6ICJUb3BIYXQiLAogICJzZXR0aW5ncy1zY2hlbWEiOiAib3JnLmdub21lLnNoZWxsLmV4dGVuc2lvbnMudG9waGF0IiwKICAic2hlbGwtdmVyc2lvbiI6IFsKICAgICI0NSIsCiAgICAiNDYiLAogICAgIjQ3IiwKICAgICI0OCIsCiAgICAiNDkiLAogICAgIjUwIiwKICAgICI1MSIKICBdLAogICJ1cmwiOiAiaHR0cHM6Ly9naXRodWIuY29tL2ZmbGV3ZGR1ci90b3BoYXQiLAogICJ1dWlkIjogInRvcGhhdEBmZmxld2RkdXIuZ2l0aHViLmlvIiwKICAidmVyc2lvbiI6IDI0Cn0=";
}
