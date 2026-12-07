{ fetchFromGitHub }:
rec {
  version = "0.7.2";
  src = fetchFromGitHub {
    owner = "tsukumijima";
    repo = "px4_drv";
    rev = "v${version}";
    hash = "sha256-kjKvnK70H0VeEr8T4CNDaC5q3ff/sKa5X+lQfcF/mMs=";
  };
}
