#!/usr/bin/env bash
# Builds libtcc for the current platform into target/. On Windows, run it in Git
# Bash with the MSVC environment.
#
#   tinycc/build.sh
#
# Archive layout: lib/libtcc.{dylib,so,dll}, and lib/tcc with the headers and
# runtime files. Pass lib/tcc to tcc_set_lib_path.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
. "$root/tinycc/version.env"

case "$(uname -s)" in Darwin) os=macos ;; Linux) os=linux ;; MINGW*|MSYS*) os=windows ;; *) echo "unsupported OS" >&2; exit 1 ;; esac
case "$(uname -m)" in arm64|aarch64) arch=aarch64 ;; x86_64) arch=x86_64 ;; *) echo "unsupported arch" >&2; exit 1 ;; esac

name="tinycc-${TINYCC_COMMIT:0:7}-$os-$arch"
src="$root/target/src-$os-$arch"
out="$root/target/$name"
rm -rf "$src" "$out"
mkdir -p "$src" "$out/lib"

cd "$src"
git init -q
git fetch -q --depth 1 "$TINYCC_REPO" "$TINYCC_COMMIT"
git checkout -q FETCH_HEAD

if [ $os = windows ]; then
  (cd win32 && cmd //c "build-tcc.bat -c cl -t x86_64")
  mkdir -p "$out/lib/tcc"
  cp win32/libtcc.dll "$out/lib/"
  cp -R win32/include win32/lib "$out/lib/tcc/"
else
  options=(--prefix=/usr/local --disable-static)
  if [ $os = macos ]; then
    export MACOSX_DEPLOYMENT_TARGET=11.0
    clt=/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/usr/include
    xcode=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk/usr/include
    options+=("--sysincludepaths={B}/include:$clt:$xcode")
    lib=libtcc.dylib
    # LDFLAGS here replaces the -flat_namespace of the TinyCC Makefile
    exports='-Wl,-exported_symbol,_tcc_* -Wl,-exported_symbol,__tcc_*'
  else
    lib=libtcc.so
    echo '{ global: tcc_*; _tcc_*; local: *; };' > exports.map
    exports='-Wl,--version-script=exports.map'
  fi

  ./configure "${options[@]}"
  make
  # the tcc executable uses internal symbols, so limit the exports afterwards
  rm $lib
  make $lib LDFLAGS="$exports"

  make install DESTDIR="$src/install"
  cp $lib "$out/lib/"
  cp -R install/usr/local/lib/tcc "$out/lib/"
fi

cp COPYING "$out/"
echo "$TINYCC_REPO/tree/$TINYCC_COMMIT" > "$out/SOURCE"
tar -czf "$out.tar.gz" -C "$root/target" "$name"
echo "$out.tar.gz"
