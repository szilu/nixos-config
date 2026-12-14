{
	description = "NixOS configuration";

	inputs = {
		#nixpkgs.url = "nixpkgs/nixos-25.05";
		#nixpkgs.url = "nixpkgs/nixos-25.11";
		#nixpkgs.url = "nixpkgs/nixos-26.05";
		nixpkgs.url = "nixpkgs/nixos-26.11";

		# Hyprland and the hy3 plugin come from nixpkgs (pkgs.hyprland and
		# pkgs.hyprlandPlugins.hy3). nixpkgs builds the plugin against the same
		# hyprland in the tree, so they are always a matched pair and both are
		# prebuilt on cache.nixos.org. The single nixos-26.05 pin keeps them in
		# sync; bumping it advances both together. (Dedicated hyprwm/hy3 flake
		# inputs were dropped — they dragged in a second nixpkgs and forced
		# from-source builds for no benefit.)

		# Brave was removed from nixpkgs. The module's overlay provides pkgs.brave.
		brave = {
			url = "git+https://codeberg.org/buckley310/brave-browser-nix?ref=main";
			inputs.nixpkgs.follows = "nixpkgs";
		};
	};

	outputs = { self, nixpkgs, brave, ... }:
		let
			system = "x86_64-linux";
			braveOverlay = {
				nixpkgs.overlays = [
					(final: prev: { inherit (prev.callPackage "${brave}/brave" { }) brave; })
				];
			};
		in {
			nixosConfigurations.fanny = nixpkgs.lib.nixosSystem {
				inherit system;
				modules = [ braveOverlay ./configuration-fanny.nix ];
			};
			nixosConfigurations.harmony = nixpkgs.lib.nixosSystem {
				inherit system;
				modules = [ braveOverlay ./configuration-harmony.nix ];
			};
		};
}

# vim: ts=4
