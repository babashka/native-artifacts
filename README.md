# native-artifacts

Builds of native libraries for
[babashka.artifact](https://github.com/babashka/babashka.artifact), for
libraries without suitable upstream binaries.

GitHub Actions builds each archive from a pinned source commit. A published
archive does not change. A new build gets a new tag.

## TinyCC

Archives of `libtcc` from [TinyCC](https://repo.or.cz/tinycc.git), for macOS and
Linux (glibc) on aarch64 and x86_64, and for Windows on x86_64.

To use a build, copy `manifest.edn` from its
[release](https://github.com/babashka/native-artifacts/releases) to
`META-INF/babashka/artifacts/<group>/<name>/manifest.edn` on your classpath.

Pass the `lib/tcc` directory of the archive to `tcc_set_lib_path`. To use system
headers on macOS, install the Xcode command line tools. On Linux, install the C
library development files, such as `libc6-dev`.

To build and test, run these tasks. They need git and a C compiler: `cc`, or
`cl` on Windows.

```shell
bb tinycc:build
bb tinycc:test
```

To release, push a tag of the TinyCC commit and a build number, such as
`tinycc-3d75aa8-1`.

## License

The code in this repository has the MIT license, see [LICENSE](LICENSE).

The archives have the licenses of the libraries in them. TinyCC has the LGPL,
and some of its runtime files have other licenses. See
[NOTICE](licenses/tinycc/NOTICE), which is in each archive with the license
texts. Each release also has the TinyCC source.
