#import "../templates/note.typ": *

#show: note.with(
  date: datetime(year: 2026, month: 12, day: 22),
  tags: ("esp-idf", "esp32", "embedded"),
  title: "ESP-IDF",
)

The _Espressif IoT Development Framework_ (ESP-IDF) is the official development
framework for the ESP32 family of microcontrollers produced by Espressif. It
contains a complete toolchain, as well as scripts and libraries for developing
applications.

= Installation

The ESP-IDF is managed using the _ESP-IDF Installation Manager_ (EIM). To
install it, visit the #link(
  "https://docs.espressif.com/projects/esp-idf/en/stable/esp32/get-started/index.html",
)[official website] and follow the guide for the relevant operating system. The
instructions shown below assume a recent installation of Fedora Linux.

+ Install the prerequisites:

  #snippet(number-enabled: false)[
    ```sh
    sudo dnf install git wget flex bison gperf ccache libffi-devel openssl-devel dfu-util libusb1 libgcrypt glib2 pixman SDL2 libslirp
    ```
  ]

  #info-callout(title: "Python Installation")[
    In addition to the prerequisites shown above, ESP-IDF requires Python to be
    installed. As of ESP-IDF v6.1.1 (December 2026), Python 3.10 is the minimum
    supported version.
  ]

+ Install the EIM:

  #snippet(number-enabled: false)[
    ```sh
    sudo rpm --import https://dl.espressif.com/dl/eim/eim.asc
    sudo curl -fsSL https://dl.espressif.com/dl/eim/rpm/eim.repo -o /etc/yum.repos.d/espressif-eim.repo
    sudo dnf install eim-cli
    ```
  ]

  #tip-callout(title: "Alternative Interface")[
    The `eim-cli` package only contains a CLI. Alternatively, the package `eim`
    may be installed, which also features a GUI.
  ]

  Verify the installation by running `eim --version`.

+ Install ESP-IDF:

  #snippet(number-enabled: false)[
    ```sh
    eim install              # Install the latest stable version.
    eim install -i <version> # Install a specific version (e.g., v6.1.1).
    eim wizard               # Install using a TUI.
    ```
  ]

  For more configuration options, see `eim install --help`.

#pagebreak()

= Usage

The following sections list common commands used when working with ESP-IDF. In
general, the `-h` or `--help` option may be specified to obtain more information
about an individual command.

== Managing Installations

Installations of ESP-IDF are managed using the following commands:

#snippet(number-enabled: false)[
  ```sh
  eim list                # List installed versions.
  eim install             # Install versions.
  eim wizard              # Install versions using a TUI.
  eim select <version>    # Select the default version.
  eim remove [version]... # Remove specific versions.
  eim purge               # Remove all versions.
  ```
]

== Managing Projects

As ESP-IDF relies on Python scripts under the hood, many commands for project
management require an activated environment. Although it is possible to activate
the environment manually using an activation script (usually placed at
`~/.espressif/tools/activate_idf_<version>.sh`), the recommended way is to use
the following command, which opens a subshell with all tools automatically made
available:

#snippet(number-enabled: false)[
  ```sh
  eim shell
  ```
]

Once inside an activated environment, the typical development workflow uses the
following commands:

#snippet(number-enabled: false)[
  ```sh
  idf.py create-project [option]... <name> # Create a project.
  idf.py set-target <target>               # Set the target chip (e.g., esp32c6).
  idf.py menuconfig                        # Edit the configuration using a TUI.
  idf.py build                             # Build the project.
  idf.py fullclean                         # Remove all build artifacts.
  idf.py size                              # Show the firmware size.
  idf.py -p /dev/<device> flash monitor    # Flash the project and show serial output.
  idf.py -p /dev/<device> erase-flash      # Erase the flash memory.
  ```
]

#tip-callout(title: "Multiple Target Chips")[
  Commands such as `set-target` reset the `sdkconfig` configuration file and
  build directory. When working with multiple target chips, it is usually a good
  idea to store default configuration options in an `sdkconfig.defaults` file,
  which is found automatically and used to generate the full configuration.
  Additionally, different build directories can be used to avoid rebuilding the
  entire project whenever the target chip changes:

  #snippet(number-enabled: false)[
    ```sh
    idf.py -B build/<target> -D SDKCONFIG=build/<target>/sdkconfig set-target <target>
    idf.py -B build/<target> -D SDKCONFIG=build/<target>/sdkconfig build
    ```
  ]
]

== Managing Components

An ESP-IDF project consists of one or more _components_. These building blocks
are placed in separate directories, compiled as static libraries, and linked to
the final executable. Some components are provided by ESP-IDF itself, others
come from the #link(
  "https://components.espressif.com/",
)[ESP Component Registry] (essentially third-party libraries), and it is also
possible to develop custom components for a project. Each project has a `main`
component that requires all other components referenced by the application.

By convention, custom components are placed in a `components/` directory on the
same level as the project's `CMakeLists.txt`, such that they can be discovered
automatically. If components are organized differently, it might be necessary to
add the directories explicitly:

#snippet[
  ```cmake
  set(EXTRA_COMPONENT_DIRS <dirs>)
  ```
]

To create a custom component, use the following command:

#snippet(number-enabled: false)[
  ```sh
  idf.py create-component -C <dir> <name>
  ```
]

For example, with `<dir>=components` and `<name>=marker`, this creates a
component called `marker` in the directory `components/`. The component is
placed in its own subdirectory, which typically has the following structure:

#snippet(number-enabled: false)[
  ```txt
  components/
    marker/
      include/           # Public API of the component.
        marker.h
      src/               # Private implementation of the component.
        marker.c
      CMakeLists.txt     # Registers the component and its dependencies.
      Kconfig            # Optional: Configuration options shown in menuconfig.
      idf_component.yaml # Optional: Registry metadata and dependencies.
  ```
]

The `CMakeLists.txt` file is used to register the component, including its
public headers and other components it depends on. Private headers should not be
added to any of the directories specified as part of `INCLUDE_DIRS`, and
dependencies should be added either to `REQUIRES` or `PRIV_REQUIRES`, depending
on whether they need to be exposed as part of the public API.

#snippet[
  ```cmake
  idf_component_register(
      SRCS "src/marker.c"
      INCLUDE_DIRS "include"
      PRIV_REQUIRES "esp_driver_gpio"
  )
  ```
]

Components can optionally provide configuration options using something called
the _Kconfig configuration system_, which was originally developed for the Linux
kernel, but has been adopted in other projects as well.

#pagebreak()

Configuration options must be declared in a `Kconfig` file at the top level of
the component's directory:

#snippet[
  ```txt
  menu "Marker"
      config MARKER_GPIO
          int "Marker GPIO"
          default 5 if IDF_TARGET_ESP32C6
          default 4
          help
              GPIO to mark measurement phases.
  endmenu
  ```
]

#warn-callout(title: "Configuration Caveats")[
  Configuration options should use a unique prefix (such as `MARKER_` in the
  example shown above) to avoid naming conflicts with other components.
  Additionally, conditional default values must be placed before a regular
  default value, as the first match wins.
]

To configure a component's options, either use the interactive
`idf.py menuconfig` command, or add them to an `sdkconfig.defaults` file (note
the `CONFIG_` prefix!):

#snippet[
  ```txt
  CONFIG_MARKER_GPIO=10
  ```
]

The component itself can access the configured options by including the
`sdkconfig.h` header:

#snippet[
  ```c
  #include "driver/gpio.h"
  #include "marker.h"
  #include "sdkconfig.h"

  void marker_set(uint32_t level) {
      gpio_set_level(CONFIG_MARKER_GPIO, level);
  }
  ```
]

Third-party dependencies from the component registry can be added to a component
as follows:

#snippet(number-enabled: false)[
  ```sh
  idf.py add-dependency -p <path> <dependency>
  ```
]

This creates an `idf_component.yml` file in the component's directory with the
following typical content:

#snippet()[
  ```yaml
  dependencies:
    idf:
      version: ">=4.1.0"
    esp-idf-lib/bmp280: ^1.0.9
  ```
]

On the next build, ESP-IDF automatically downloads the dependencies and puts
them in a `managed_components/` subdirectory. Furthermore, it creates a
`dependencies.lock` file that specifies the exact resolved versions to enable
reproducible builds. In contrast to the `managed_components/` directory, this
file should be added to version control.
