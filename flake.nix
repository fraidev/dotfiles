{
  description = "felipe dotfiles — cross-platform via home-manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, ... }:
    let
      username = "frai";

      darwinOverlay = final: prev:
        let
          # Zig's generated bootstrap C mixes uintptr_t* and uint64_t* on Darwin.
          fixZigBootstrap = zig: zig.overrideAttrs (old: {
            postPatch = old.postPatch + ''
              echo 'target_compile_options(zig2 PRIVATE -Wno-error=incompatible-pointer-types)' >> CMakeLists.txt
            '';
          });
        in {
          # Use the official binary to avoid a macOS 26 linker crash on Virtualization.framework.
          lima = final.callPackage ./nix/packages/lima-bin.nix { };

          # The Darwin target warning makes cc-rs reject supported flags in bundled Cairo.
          wezterm = prev.wezterm.overrideAttrs {
            NIX_CC_WRAPPER_SUPPRESS_TARGET_WARNING = "1";
          };

          zig_0_15 = fixZigBootstrap prev.zig_0_15; # required by zls_0_15
          zig_0_16 = fixZigBootstrap prev.zig_0_16;
        };

      mkHome = { system, extraModules, homeDirectory, overlays ? [ ] }:
        home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
            inherit overlays;
          };
          modules = [
            ./nix/home.nix
            {
              home.username = username;
              home.homeDirectory = homeDirectory;
            }
          ] ++ extraModules;
        };
    in {
      homeConfigurations = {
        "frai-mac" = mkHome {
          system = "aarch64-darwin";
          homeDirectory = "/Users/${username}";
          overlays = [ darwinOverlay ];
          extraModules = [ ./nix/darwin.nix ./nix/gui.nix ];
        };

        "frai-linux" = mkHome {
          system = "x86_64-linux";
          homeDirectory = "/home/${username}";
          extraModules = [ ./nix/linux.nix ];
        };
      };
    };
}
