{ libfprint }:

# Adds the 2c0a:5816 "Generic Realtek USB2.0 Finger Print Bridge" (a Realtek
# MoC sensor clone) to the realtek MoC driver, on top of upstream MR 703
# (047d:8228 long template/UID record support).
# Not supported upstream.
libfprint.overrideAttrs (
  finalAttrs: prevAttrs: {
    patches = (prevAttrs.patches or [ ]) ++ [ ./add-realtek-2c0a-5816.patch ];
  }
)
