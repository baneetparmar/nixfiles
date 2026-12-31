{ lib }:
rec {
  /**
    Map a Nix system string to a module directory. Fail early if a new
    platform has no matching directory policy.
  */
  osFor = system:
    if lib.hasSuffix "-linux" system then "linux"
    else if lib.hasSuffix "-darwin" system then "darwin"
    else throw "Unsupported platform ${system}. Expected a Linux or Darwin system.";

  /**
    Choose a value using the target package set. Only the chosen branch
    is evaluated, so each branch can refer to platform-specific packages.

    ```nix
    compiler = lib.custom.forPlatform pkgs { linux = pkgs.gcc; darwin = pkgs.clang; };
    ```
  */
  forPlatform = pkgs: { linux, darwin }: if pkgs.stdenv.isLinux then linux
    else if pkgs.stdenv.isDarwin then darwin
    else throw "forPlatform requires a Linux or Darwin package set";

  /**
    Append a named package on Linux. On macOS the result is an empty list.

    ```nix
    home.packages = [ pkgs.ripgrep ] ++ lib.custom.ifLinux pkgs "glibc";
    ```
  */
  ifLinux = pkgs: name: lib.optional pkgs.stdenv.isLinux pkgs.${name};

  /**
    Append a named package on macOS. On Linux the result is an empty list.

    ```nix
    home.packages = [ pkgs.ripgrep ] ++ lib.custom.ifDarwin pkgs "cocoapods";
    ```
  */
  ifDarwin = pkgs: name: lib.optional pkgs.stdenv.isDarwin pkgs.${name};

  /**
    Return the parent of user homes, /home on Linux or /Users on macOS.
    Pass the system string from the module arguments, such as x86_64-darwin.
  */
  homeRoot = system: if osFor system == "darwin" then "/Users" else "/home";

  /**
    Construct the default path for a user on the target OS.
    For example, lib.custom.homeDir "x86_64-darwin" "alex" returns "/Users/alex".
  */
  homeDir = system: username: "${homeRoot system}/${username}";

  /**
    Return the root account's home, /root on Linux or /var/root on macOS.
  */
  rootDir = system: if osFor system == "darwin" then "/var/root" else "/root";
}
