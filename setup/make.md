# make

The repo uses `make` to start and stop the lab platform.

## Install it

- **macOS:** run `xcode-select --install`. This installs the Apple command line tools, which include `make`.
  Official guide: https://developer.apple.com/documentation/xcode/installing-the-command-line-tools
- **Ubuntu, Debian or WSL2:** `sudo apt install make`
- **Fedora:** `sudo dnf install make`

Check it with `make --version`.

More about make itself: https://www.gnu.org/software/make/

## DOME-specific notes

- Many machines already have `make`, because other developer tools install it. A new laptop often does not.