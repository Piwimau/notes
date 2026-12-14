#import "../templates/note.typ": *

#show: note.with(
  date: datetime(year: 2026, month: 12, day: 14),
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

  #command[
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

  #command[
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

  #command[
    ```sh
    eim install              # Install the latest stable version.
    eim install -i <version> # Install a specific version (e.g., v6.1.1).
    eim wizard               # Install using a TUI.
    ```
  ]

  For more configuration options, see `eim install --help`.

= Usage

The following sections list common commands used when working with ESP-IDF. In
general, the `-h` or `--help` option may be specified to obtain more information
about an individual command.

== Managing Installations

Installations of ESP-IDF are managed using the following commands:

#command[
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
management require an activated environment. By default, activation scripts for
the relevant version are written to `~/.espressif/tools/` during installation,
which must be run in the current shell:

#command[
  ```sh
  source ~/.espressif/tools/activate_idf_<version>.sh
  ```
]

A modern and nice alternative is to use `eim shell`, which opens a subshell with
all tools automatically made available. To exit the subshell, use `Ctrl+D`. It
is also possible to run a single command inside the ESP-IDF environment:

#command[
  ```sh
  eim run <command>
  ```
]

Once inside an activated environment, the typical development workflow uses the
following commands:

#command[
  ```sh
  idf.py create-project [option]... <name> # Create a project.
  idf.py set-target <target>               # Set the target chip (e.g., esp32c6).
  idf.py menuconfig                        # Edit the configuration using a TUI.
  idf.py build                             # Build the project.
  idf.py fullclean                         # Remove all build artifacts.
  idf.py size                              # Show the firmware size.
  idf.py -p /dev/<device> flash monitor    # Flash the project and show serial output.
  ```
]

#tip-callout(title: "Multiple Target Chips")[
  Commands such as `set-target` reset the `sdkconfig` configuration file and
  build directory. When working with multiple target chips, it is usually a good
  idea to store default configuration options in an `sdkconfig.defaults` file,
  which is found automatically and used to generate the full configuration.
  Additionally, different build directories can be used to avoid rebuilding the
  entire project whenever the target chip changes:

  #command[
    ```sh
    idf.py -B build/<target> -D SDKCONFIG=<config> set-target <target>
    idf.py -B build/<target> -D SDKCONFIG=<config> build
    ```
  ]
]
