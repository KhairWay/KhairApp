{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:

{
  # https://devenv.sh/basics/
  # env.GREET = "devenv";

  # https://devenv.sh/packages/
  packages = [
    pkgs.git
    pkgs.flutter
    pkgs.podman
  ];

  # https://devenv.sh/languages/
  languages = {
    typescript.enable = true;
    javascript.enable = true;
    javascript.package = pkgs.nodejs-slim_24;
  };

  # https://devenv.sh/processes/
  processes = {
    server-container = {
      exec = ''
        set -euo pipefail
        podman build -t khairapp-server ./server
        podman rm -f khairapp-server 2>/dev/null || true
        podman run --rm --name khairapp-server \
          -e MONGODB_URI="mongodb://127.0.0.1:27017/khairapp" \
          --network=host \
          -p 3000:3000 \
          khairapp-server
      '';
      watch = {
        paths = [
          ./server/src
          ./server/Dockerfile
          ./server/package.json
          ./server/package-lock.json
        ];
      };
    };
  };

  # https://devenv.sh/services/
  # Setup mongoDB server on port 27017, persists data in .devenv
  services.mongodb = {
    enable = true;
  };

  # https://devenv.sh/scripts/
  # scripts.hello.exec = ''
  # echo hello from $GREET
  # '';

  # https://devenv.sh/basics/
  # enterShell = ''
  # hello         # Run scripts directly
  # git --version # Use packages
  # '';

  # https://devenv.sh/tasks/
  tasks = {
    "server:typecheck" = {
      exec = ''
        set -euo pipefail
        cd "$DEVENV_ROOT/server"
        npm run typecheck
      '';
    };

    "server:image:build" = {
      after = [ "server:typecheck" ];
      exec = ''
        set -euo pipefail
        podman build -t khairapp-server "$DEVENV_ROOT/server"
      '';
    };

    "server:smoke" = {
      exec = ''
        set -euo pipefail
        curl -fsS -4 "''${API_BASE_URL:-http://127.0.0.1:3000}/health"
        echo ""
        curl -fsS -4 "''${API_BASE_URL:-http://127.0.0.1:3000}/api"
        echo ""
      '';
    };

    "app:analyze" = {
      exec = ''
        set -euo pipefail
        cd "$DEVENV_ROOT/app"
        flutter pub get
        flutter analyze
      '';
    };

    "app:test" = {
      after = [ "app:analyze" ];
      exec = ''
        set -euo pipefail
        cd "$DEVENV_ROOT/app"
        flutter test
      '';
    };

    "app:web:build" = {
      after = [ "app:test" ];
      exec = ''
        set -euo pipefail
        cd "$DEVENV_ROOT/app"
        flutter build web --release \
          --base-href "''${WEB_BASE_HREF:-/khairapp/}" \
          --dart-define=API_BASE_URL="''${API_BASE_URL:-http://127.0.0.1:3000}"
      '';
    };

    "verify:all" = {
      after = [
        "server:typecheck"
        "app:test"
      ];
      exec = ''
        echo "All local checks passed."
      '';
    };
  };
  # https://devenv.sh/tests/
  # enterTest = ''
  # echo "Running tests"
  # git --version | grep --color=auto "${pkgs.git.version}"
  # '';

  # https://devenv.sh/git-hooks/
  # git-hooks.hooks.shellcheck.enable = true;

  # See full reference at https://devenv.sh/reference/options/
}
