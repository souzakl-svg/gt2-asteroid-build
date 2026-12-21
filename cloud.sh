#!/usr/bin/env bash
set -e
base=$(pwd)
export LANG=en_US.UTF-8
fetch() {
  git init -q "$1"
  git -C "$1" remote add origin "https://github.com/$2.git"
  git -C "$1" fetch --depth 1 origin "$3"
  git -C "$1" checkout -q --detach FETCH_HEAD
  test "$(git -C "$1" rev-parse HEAD)" = "$3"
}
mkdir "$RUNNER_TEMP/asteroid"
cd "$RUNNER_TEMP/asteroid"
fetch . AsteroidOS/asteroid 2e96808416f55068cfa6cf5e0bf3d4cd377cd044
fetch src/oe-core openembedded/openembedded-core bba638620fd241cb43b5c7b64e07e84b4dff6024
fetch src/oe-core/bitbake openembedded/bitbake ac097300921590ed6a814f2c3fa08a59f4ded92d
fetch src/meta-asteroid AsteroidOS/meta-asteroid bd68d7d2c9d4e699ea6fe17909dafff3d1f65841
fetch src/meta-asteroid-community AsteroidOS/meta-asteroid-community 90a95811193a0592e3cd9de04bb0babc64fb9e4c
fetch src/meta-openembedded openembedded/meta-openembedded 07330a98cf93806b7a4e0170a541b94962ff3960
fetch src/meta-qt5 meta-qt5/meta-qt5 b3d5107775a6161f301fdd36bb0b66dd52efe420
fetch src/meta-smartphone shr-distribution/meta-smartphone e7edd032d54be538ee071be0675ebe9371b38ea1
fetch src/meta-smartwatch AsteroidOS/meta-smartwatch 7d6de21fbe11b5da3013d7fb57b6317093859458
layer=src/meta-smartwatch/meta-emulator
install -Dm644 "$base/gt2preview.conf" "$layer/conf/machine/gt2preview.conf"
install -Dm644 "$base/kms.json" "$layer/recipes-asteroid/asteroid-launcher/asteroid-launcher-configs/gt2preview/kms.json"
. ./prepare-build.sh emulator
export MACHINE=gt2preview
cat >>conf/local.conf <<'CONF'
INHERIT += "rm_work"
BB_DISKMON_DIRS = "STOPTASKS,${TMPDIR},3G,50K"
BB_NUMBER_THREADS = "4"
PARALLEL_MAKE = "-j 4"
PARALLEL_MAKE:pn-rust-llvm-native = "-j 2"
CONF
bitbake tar-replacement-native -c populate_sysroot
mkdir -p gt2-tools
cp tmp/sysroots-components/x86_64/tar-native/usr/bin/tar-native/tar gt2-tools/tar
test -L tmp/hosttools/tar
ln -sfn "$PWD/gt2-tools/tar" tmp/hosttools/tar
bitbake asteroid-image
mkdir "$base/result"
cd tmp/deploy/images/gt2preview
find . -maxdepth 1 -type f \( -name '*.ext4' -o -name 'bzImage*' -o -name '*.qemuboot.conf' \) -exec cp {} "$base/result/" \;
compgen -G "$base/result/*.ext4"
