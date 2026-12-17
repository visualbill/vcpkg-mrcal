# vcpkg-mrcal vcpkg registry

This repository is a [vcpkg git registry](https://learn.microsoft.com/vcpkg/users/registries). It publishes the `vcpkg-mrcal` port. It is not the upstream mrcal source tree and it does not contain the C++ sources. The port builds those sources from `C:/dev/Projects/mrcal`.

| | |
| --- | --- |
| Port | `vcpkg-mrcal` |
| Version | `0.1.0` port-version `1` |
| Baseline commit | `df794fa49d6f8779236e05107742c650d1531c92` |
| Upstream project | [mrcal](https://mrcal.secretsauce.net/) |
| Upstream source | [dkogan/mrcal](https://github.com/dkogan/mrcal) |
| CMake package | `vcpkg-mrcal` |
| CMake target | `vcpkg-mrcal::mrcal` |

## Upstream project

[mrcal](https://mrcal.secretsauce.net/) is a toolkit for making and using camera models: calibration, tracking, mapping, and photogrammetry. Dima Kogan built it at NASA/JPL for the high-accuracy calibrations required by long-range stereo. It calibrates cameras, analyzes the accuracy of a solution, and propagates and reports uncertainties.

mrcal does not treat a pinhole model plus a separate distortion function as the only description of a lens. It supplies rich lens models, including a splined stereographic model, and it reports projection and triangulation uncertainty instead of using reprojection error as the quality measure. A chessboard may be modeled with a parabolic warp rather than assumed perfectly flat. Rectified stereo can use a projection other than a pinhole model. The upstream toolkit is a C library, a Python library, and command-line tools. OpenCV lens models and dense stereo remain available when a pipeline needs them.

Cite the upstream project as Dima Kogan, “mrcal,” [https://mrcal.secretsauce.net/](https://mrcal.secretsauce.net/).

## This port

`vcpkg-mrcal` is a C++17 library and command-line tools packaged for vcpkg. The numerical work lives in the `mrcal` library. The tools keep the upstream `mrcal-*` names and install under `tools/vcpkg-mrcal/`. `libdogleg` is replaced by the existing vcpkg Ceres port. The default feature is `cli`.

This port also builds [mrgingham](https://github.com/dkogan/mrgingham) (commit `539f00c79177940658f5e3ee9fdeff2ff4a9e5ec`) and installs it as `mrgingham::mrgingham`, with public headers `mrgingham.hh` and `point.hh`. mrgingham finds chessboard corners in an image. It needs OpenCV and Boost.Polygon. On Windows the port builds the library only. The upstream `mrgingham` command-line tool uses POSIX `getopt`, `glob`, and pthreads, so that tool is built only when the target is not Windows. MSVC builds force-include a small header that defines `_USE_MATH_DEFINES`, turns GNU `__attribute__` into a no-op, and maps the debug-dump `chmod` mode bits onto the Microsoft C runtime. A variable-length array in `find_grid.cc` is replaced with `std::vector` so the file compiles as standard C++.

| Feature | What it adds |
| --- | --- |
| `cli` (default) | The `mrcal` command-line tools |
| `stereo` | The optional LIBELAS stereo matcher (`libelas`) |
| `python` | Python bindings and the bundled Python helpers (`pybind11`) |

Host dependencies include `re2c`, which generates the camera-model lexer. Ceres, Eigen, LAPACK, and OpenCV come from the default vcpkg registry. `re2c` and `libelas` are published from their own registries, [visualbill/re2c](https://github.com/visualbill/re2c) and [visualbill/libelas](https://github.com/visualbill/libelas).

The portfile sets the source directory to `C:/dev/Projects/mrcal`. A machine that does not have the sources at that path cannot build this port until that path is changed.

## Use this registry

Add the registry in `vcpkg-configuration.json`. Replace `YOUR_VCPKG_BASELINE` with the commit of the vcpkg tree you use (`git -C <vcpkg-root> rev-parse HEAD`). Add the `re2c` registry when the host tool must come from that registry, and add the `libelas` registry when the `stereo` feature is installed.

```json
{
  "default-registry": {
    "kind": "builtin",
    "baseline": "YOUR_VCPKG_BASELINE"
  },
  "registries": [
    {
      "kind": "git",
      "repository": "https://github.com/visualbill/vcpkg-mrcal",
      "baseline": "df794fa49d6f8779236e05107742c650d1531c92",
      "packages": ["vcpkg-mrcal"]
    }
  ]
}
```

Install the library and the default command-line tools with:

```text
vcpkg install vcpkg-mrcal
```

A CMake consumer then uses:

```cmake
find_package(vcpkg-mrcal CONFIG REQUIRED)
target_link_libraries(your_target PRIVATE vcpkg-mrcal::mrcal)

find_package(mrgingham CONFIG REQUIRED)
target_link_libraries(your_target PRIVATE mrgingham::mrgingham)
```

From a checkout of this registry, the same port can be installed as an overlay:

```text
vcpkg install vcpkg-mrcal --overlay-ports=ports
```

## Update the baseline

After a change to `ports/vcpkg-mrcal`, commit the port, record `git rev-parse HEAD:ports/vcpkg-mrcal` in `versions/v-/vcpkg-mrcal.json`, update `versions/baseline.json`, and commit the version database. Consumers then set `baseline` to the new registry commit (`git rev-parse HEAD`).

## License

The port manifest records `Apache-2.0` for the mrcal sources. Upstream mrcal’s license and copyright are documented from [mrcal.secretsauce.net](https://mrcal.secretsauce.net/). mrgingham, which this port also installs, is LGPL-2.1-or-later. The optional LIBELAS matcher is GPL-licensed and is selected only with the `stereo` feature.
