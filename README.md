![PS3Eye Header](http://thomasdiewald.com/processing/libraries/PS3Eye/PS3Eye_header.jpg)

# PS3Eye
A Java/Processing Library for the PS3Eye USB-Camera.

The library-core is mostly a Java-port of the [PS3EYEDriver](https://github.com/inspirit/PS3EYEDriver) project.

Java Demo [PS3Eye_GUI.zip](https://github.com/diwi/PS3Eye/files/939853/PS3Eye_GUI.zip)

![PS3Eye Header](http://thomasdiewald.com/processing/libraries/PS3Eye/PS3Eye_capture.jpg)


<br>

## Download
+ [Releases](https://github.com/diwi/PS3Eye/releases)
+ [PS3Eye Website](http://thomasdiewald.com/processing/libraries/PS3Eye/)
+ Processing IDE -> Library Manager

JavaDoc: http://thomasdiewald.com/processing/libraries/PS3Eye/reference/index.html


<br>

## Controls
```
  Camera Controls
    gain       =    20 [0,  63]
    exposure   =   120 [0, 255]
    sharpness  =     0 [0,  63]
    hue        =   143 [0, 255]
    brightness =    20 [0, 255]
    contrast   =    37 [0, 255]
    blueblc    =   128 [0, 255]
    redblc     =   128 [0, 255]
    greenblc   =   128 [0, 255]
    autogain   = false     
    awb        = false
    flip_h     = false
    flip_v     = false
    ...
  
  Resolution
    PS3Eye.Resolution.VGA  ... framerate[2,  75]
    PS3Eye.Resolution.QVGA ... framerate[2, 187]
  
  PixelFormat
    PS3Eye.Format.RGB
    PS3Eye.Format.BGR
    PS3Eye.Format.BAYER
```

<br>

## Installation, Processing IDE

- Download [Processing 3](https://processing.org/download/?processing)
- Install PS3Eye via the Library Manager.
- Or manually, unzip and put the extracted PS3Eye folder into the libraries folder of your Processing sketches. Reference and examples are included in the PS3Eye folder. 

#### Platforms
Windows, Linux, macOS (Intel and Apple Silicon)

<br>

## macOS on Apple Silicon

usb4java 1.3.0 does not publish a native library for Apple Silicon, so this
repository bundles an arm64 build of the libusb4java JNI wrapper as a
classpath resource (`org/usb4java/darwin-aarch64/libusb4java.dylib`).
No separate libusb installation is required.

Requirements:

- an Apple Silicon Mac (arm64) running macOS 11 (Big Sur) or newer
- an arm64 JDK (for example Temurin or Zulu), Java 8 or newer
- on Java 24 and newer, add `--enable-native-access=ALL-UNNAMED` to the Java
  command line to suppress the restricted native-access warning

Build the library JAR with [Ant](https://ant.apache.org/):

```
ant jar
```

This produces `build/PS3Eye.jar`, which contains the compiled classes and the
native library. Put it on the classpath together with `usb4java-1.3.0.jar`,
`commons-lang3-3.8.1.jar`, and, when using `PS3EyeP5`, the Processing core
JAR. The Ant build downloads these dependencies into `lib/`.

The bundled native library is built from pinned libusb4java and libusb
sources and targets macOS 11 or newer. To rebuild it, run
`tools/build-native-darwin-aarch64.sh` (requires Xcode command line tools,
`make`, `curl`, and `tar`). See
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for source, license, and
relinking information.

For Windows, Linux, and Intel macOS, add the matching
`libusb4java-1.3.0-<platform>.jar` from Maven Central to the classpath. The
classifier names are `win32-x86`, `win32-x86-64`, `linux-x86`,
`linux-x86-64`, `linux-arm`, `linux-armel`, `linux-aarch64`, and
`darwin-x86-64`.

<br>

## Processing Example

```java
import com.thomasdiewald.ps3eye.PS3EyeP5;

PS3EyeP5 ps3eye;

public void settings() {
  size(640, 480);
}

public void setup() {
  ps3eye = PS3EyeP5.getDevice(this);

  if (ps3eye == null) {
    System.out.println("No PS3Eye connected. Good Bye!");
    exit();
    return;
  } 

  ps3eye.start();
}

public void draw() {
  image(ps3eye.getFrame(), 0, 0);
}
```

<br>

## Installation, PS3Eye Driver

[usb4java](http://usb4java.org/) (based on [libusb](http://libusb.info/)) is used to access PS3Eye USB-device.

So, to use the PS3Eye-Library you need to install the corresponding PS3Eye driver for your OS.

On macOS, including Apple Silicon, no additional driver installation is
needed: the bundled native library accesses the camera through Apple's IOKit
framework.

[How_to_use_libusb_on_Windows](https://github.com/libusb/libusb/wiki/Windows#How_to_use_libusb_on_Windows)

#### How i did it (Windows 10, x64)
1) plugin PS3Eye-USB-Camera
2) open the Device Manager and open [Zadig](http://zadig.akeo.ie/)
3) make sure no driver is installed (uninstall if necessary) and then use Zadig to install **libus-win32**

![PS3Eye_libusb_driver_install](http://thomasdiewald.com/processing/libraries/PS3Eye/PS3Eye_libusb_driver_install.jpg)

