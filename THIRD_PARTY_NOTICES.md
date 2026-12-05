# Third-Party Notices

PS3Eye itself is licensed under the MIT License; see [LICENSE](LICENSE).

## Bundled native library

This repository includes a prebuilt macOS Apple Silicon native library at:

```
src/org/usb4java/darwin-aarch64/libusb4java.dylib
```

SHA-256:

```
3120838156e5193a67aee71d0a97303e8c941d9e3d34e53d44678ddb9062ae2a
```

It is a JNI wrapper around libusb, built from the sources below. It is
packaged as a classpath resource because usb4java 1.3.0 loads the library
from `org/usb4java/<os>-<arch>/` and does not publish a `darwin-aarch64`
artifact.

### libusb4java

- Project: https://github.com/usb4java/libusb4java
- Version: 1.3.1 development sources
- Commit: `710bdb3466a68f92ab247ee7e2bf486b1d3840e7`
- License: MIT

Copyright (C) 2011 Klaus Reimer, k@ailis.de
Copyright (C) 2013 Luca Longinotti, l@longi.li

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in
all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
THE SOFTWARE.

### libusb

- Project: https://github.com/libusb/libusb
- Version: 1.0.30
- License: GNU Lesser General Public License, version 2.1 (LGPL-2.1)
- License text: [licenses/LGPL-2.1.txt](licenses/LGPL-2.1.txt)

The bundled `libusb4java.dylib` statically links libusb. No modifications
were made to the libusb sources. libusb is built from the official
`libusb-1.0.30.tar.bz2` release archive with a deployment target of macOS
11.0. The complete corresponding libusb source is available from the project
link above (tag `v1.0.30`). To relink the native library against a different
or modified libusb, use the provided build script:

```
tools/build-native-darwin-aarch64.sh
```

The script downloads and builds the pinned libusb release, then compiles the
pinned libusb4java sources against it, producing a replacement
`libusb4java.dylib`. See the script for the exact commands and
prerequisites.

## Build-time dependencies (not bundled)

The Ant build downloads the following JARs into `lib/` and compiles against
them without repackaging their contents:

| Dependency | Version | License |
| --- | --- | --- |
| [usb4java](https://github.com/usb4java/usb4java) | 1.3.0 | MIT |
| [Apache Commons Lang](https://commons.apache.org/proper/commons-lang/) | 3.8.1 | Apache License 2.0 |
| [Processing core](https://github.com/processing/processing) | 3.3.7 | LGPL-2.1 |

Users of the built library must provide the usb4java and Commons Lang JARs at
runtime, together with the usb4java native library for their platform.
