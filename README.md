# KhairApp: A social media platform for Khair

## Dev Environment setup:

### Option 1: devenv (Recommended) (MacOS and Linux):
<details><summary>About (and why) devenv</summary>
  
`devenv` is a tool that allows you to declare an entire development environment, like:

 - packages
 - services
 - environment variables
 - tasks
 - and secrets

in a single `devenv.nix` file, so every developer and CI job gets the same reproducible setup. It is built on Nix, the declarative package manager. This is the recommended path, as it allows everyone to have the same dependencies on their machine, minimizing issues like incorrect flutter versions or incorrect database configurations.

</details>
  
1. [Install nix & devenv](https://devenv.sh/getting-started/):
```
# Linux
sh <(curl -L https://nixos.org/nix/install) --daemon

# MacOS
curl -sSfL https://artifacts.nixos.org/nix-installer | sh -s -- install
nix-env --install --attr bashInteractive -f https://github.com/NixOS/nixpkgs/tarball/nixpkgs-unstable

# Both
nix-env --install --attr devenv -f https://github.com/NixOS/nixpkgs/tarball/nixpkgs-unstable
```
2. [Install direnv](https://direnv.net/docs/installation.html) and [hook it into your shell](https://direnv.net/docs/hook.html), then close that terminal and open a new one. This automatically enters the devenv environment when you open or cd into the project directory.
3. Open a terminal, and clone and enter the repo
```
git clone https://github.com/KhairWay/KhairApp
cd KhairApp
direnv allow
```
This will automatically install all dev dependencies. This command may take a while, as it downloads all the necessary packages.

5. Install the extensions for your IDE. [VSCode](https://marketplace.visualstudio.com/items?itemName=mkhl.direnv), Zed has direnv support built-in
6. You should be all set! Just open KhairApp in your IDE or terminal, and you should have Flutter and NodeJS installed. Run `devenv up` in the repo to build and start the server in `server/`, the container detects changes and rebuilds automatically

### Option 2: Manual setup (not recommended)

Setting everything up by hand works, but versions can drift between machines, which is the problem devenv avoids. If you can, use Option 1.

**You need:**

| Tool | Version | Used for |
|---|---|---|
| Git | any recent | cloning the repo |
| Flutter | stable channel | the app |
| Node.js | 24 | tooling / server |
| Podman | 4+ | running the server container |

After installing everything, run through the [Verify your setup](#verify-your-setup) checklist.

---

#### Linux

**1. Git and Podman**

Podman is in the default repos of most distros, and runs rootless by default.

```bash
# Debian / Ubuntu
sudo apt update
sudo apt install -y git podman

# Fedora / RHEL / Rocky
sudo dnf install -y git podman

# Arch Linux
sudo pacman -Syu
sudo pacman -S git podman
systemctl --user enable --now podman.socket
```

Test it (no sudo needed):
```bash
podman run --rm hello-world
```

**2. Flutter**

Download the latest stable SDK bundle, extract it, and add it to your `PATH`:

```bash
mkdir -p ~/develop
tar -xf ~/Downloads/flutter_linux_<version>-stable.tar.xz -C ~/develop/
echo 'export PATH="$HOME/develop/flutter/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
flutter doctor
```

`flutter doctor` lists anything still missing (Android SDK, Chrome, Linux toolchain, etc.). Fix what's relevant to your target platforms.

**3. Node.js 24**

Use a version manager so you can switch versions per project:

```bash
curl -fsSL https://fnm.vercel.app/install | bash
source ~/.bashrc
fnm install 24
fnm default 24
node --version
```

---

#### macOS

**1. Git**

Install Apple's command line tools, which include Git:

```bash
xcode-select --install
```

**2. Podman**

Download the installer (`.pkg`) from [podman.io](https://podman.io/downloads) or the [GitHub releases page](https://github.com/containers/podman/releases) and run it.

Podman on macOS runs containers in a Linux VM, so create and start the machine once:

```bash
podman machine init
podman machine start
podman info
```

After a reboot, run `podman machine start` again.

**3. Flutter**

Download the macOS SDK zip from the [Flutter install page](https://docs.flutter.dev/install/manual), then extract it and add it to your `PATH`:

```bash
mkdir -p ~/develop
unzip ~/Downloads/flutter_macos_<version>-stable.zip -d ~/develop/
echo 'export PATH="$HOME/develop/flutter/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
flutter doctor
```

**4. Node.js 24**

Install fnm with its install script, then Node 24:

```bash
curl -fsSL https://fnm.vercel.app/install | bash
source ~/.zshrc
fnm install 24
fnm default 24
node --version
```

The fnm script normally adds its shell setup for you. If `fnm` isn't found, run `echo 'eval "$(fnm env --use-on-cd)"' >> ~/.zshrc && source ~/.zshrc` and restart the terminal

#### Windows

Run these in PowerShell.

**1. Git and fnm**

```powershell
winget install Git.Git Schniz.fnm
```

**2. Podman**

Podman runs through a Linux VM that uses WSL or Hyper-V. Install [Podman Desktop](https://podman-desktop.io/docs/installation/windows-install) or the Podman CLI from [podman.io](https://podman.io/docs/installation), and enable the WSL feature if prompted. Then create the machine:

```powershell
podman machine init
podman machine start
podman info
```

You can choose the backend explicitly with `podman machine init --provider wsl` or `--provider hyperv`.

**3. Flutter**

Download the Windows SDK zip from the [Flutter install page](https://docs.flutter.dev/install/manual) and extract it to a simple path such as `C:\dev\flutter`. Avoid paths with spaces or `Program Files`. Add `C:\dev\flutter\bin` to your `PATH` through System Properties → Environment Variables, open a new terminal, and run:

```powershell
flutter doctor
```

**4. Node.js 24**

Follow the [fnm Windows setup](https://github.com/Schniz/fnm) so your shell loads fnm, then open a new terminal:

```powershell
fnm install 24
fnm default 24
node --version
```

---

#### Clone and run

```bash
git clone https://github.com/KhairWay/KhairApp
cd KhairApp
```

Then install the app's dependencies and start the server in `server/` using your repo's commands, running the container with `podman` (for example `podman build` / `podman run`, or `podman compose up` if you use compose files).

#### Verify your setup

```bash
git --version
podman --version && podman run --rm hello-world
flutter --version
node --version    # should print v24.x
```
