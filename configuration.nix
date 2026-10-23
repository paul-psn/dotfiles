# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ pkgs, lib, inputs, home-manager, noctalia, helium, ... }: {
  imports =
  
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  # Bootloader.
  boot={
    loader={
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
    kernelParams=[
      "acpi_backlight=native"
      "quiet"
      "udev.log_level=3"
      "systemd.show_status=auto"
    ];
    consoleLogLevel=3;
    plymouth.enable=true;
    initrd.verbose=false;

  };
  environment.pathsToLink = [ "/share/applications" "/share/xdg-desktop-portal" ];

  environment.etc."libinput/local-overrides.quirks".text = pkgs.lib.mkForce ''
    [ThinkPad internal keyboard]
    MatchUdevType=keyboard
    MatchBus=ps2
    MatchName=AT Translated Set * keyboard
    ModelTabletModeNoSuspend=1

    [Touchpad]
    MatchUdevType=touchpad
    MatchName=SYNA8004:00 06CB:CD8B Touchpad
    ModelTabletModeNoSuspend=1


    [Trackpoint]
    MatchUdevType=pointingstick
    MatchName=TPPS/2 ALPS TrackPoint
    ModelTabletModeNoSuspend=1

    '';
  systemd.user.services.noctalia = {
    enable = false;
    after = [ "graphical-session.target" ];
    requires= ["graphical-session.target"];
    wantedBy = [ "graphical-session.target" ];
    description = "Noctalia";
    serviceConfig = {
        Type = "simple";
        ExecStart = ''${pkgs.zsh}/bin/zsh -c 'QT_QPA_PLATFORMTHEME="gtk3" ${inputs.noctalia.packages.x86_64-linux.default}/bin/noctalia-shell' '';
    };
  };


  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;
  networking.firewall = rec {
    allowedTCPPortRanges = [ { from = 1714; to = 1764; } ];
    allowedUDPPortRanges = allowedTCPPortRanges;
  };
  

  # Set your time zone.
  time.timeZone = "Europe/Paris";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "fr_FR.UTF-8";
    LC_IDENTIFICATION = "fr_FR.UTF-8";
    LC_MEASUREMENT = "fr_FR.UTF-8";
    LC_MONETARY = "fr_FR.UTF-8";
    LC_NAME = "fr_FR.UTF-8";
    LC_NUMERIC = "fr_FR.UTF-8";
    LC_PAPER = "fr_FR.UTF-8";
    LC_TELEPHONE = "fr_FR.UTF-8";
    LC_TIME = "fr_FR.UTF-8";
  };


  security.pam.services.swaylock = {};

  security.polkit.enable=true;
  # security.soteria.enable=true;

  
  # Enable the X11 windowing system.
  # You can disable this if you're only using the Wayland session.
  services.xserver.enable = true;

  # Enable the KDE Plasma Desktop Environment.
  #services.displayManager.sddm.enable = true;
  #services.desktopManager.plasma6.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "fr";
    variant = "azerty";
  };

  # Configure console keymap
  console.keyMap = "fr";

  # Enable CUPS to print documents.
  services.printing.enable = true;
  hardware.bluetooth={
  	enable=true;
  	powerOnBoot=false;
  	settings = {
      General = {
        ControllerMode = "dual"; # Force stable dual-mode (BR/EDR + LE)
        Enable = "Source,Sink,Media,Socket";
        Experimental = false;   # Disable experimental LE Audio features
      };
    };
  };
  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
    wireplumber.extraConfig = {
      "10-bluez" = {
        "monitor.bluez.properties" = {
          "bluez5.enable-sbc-xq" = true;
          "bluez5.enable-msbc" = true;
          "bluez5.roles" = [ "a2dp_sink" "a2dp_source" "hsp_hs" "hfp_hf" ];
        };
      };
    };
  };


  services.acpid={
    enable=true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  services.greetd = let
      niri-config = pkgs.writeText "niri-config" ''
  hotkey-overlay {
      skip-at-startup
  }
  environment {
      GTK_USE_PORTAL "0"
      GDK_DEBUG "no-portals"
  }

  // other settings

  spawn-at-startup "zsh" "-c" "${pkgs.regreet}/bin/regreet; niri msg action quit"
  '';
    in {
      enable = true;
      settings = {
        default_session = {
          command = "niri -c ${niri-config}";
          user = "greeter";
        };
        initial_session = {
          command= "niri-session";
          user = "paul";
        };
      };
    };

  services.upower.enable=true;

  powerManagement.powertop.enable = true; # enable powertop auto tuning on startup.
  services.system76-scheduler.settings.cfsProfiles.enable = true; # Better scheduling for CPU cycles - thanks System76!!!
  services.thermald.enable = true; # Enable thermald, the temperature management daemon. (only necessary if on Intel CPUs)
  services.tlp = {
    enable = false; # Enable TLP (better than gnomes internal power manager)
    pd.enable=true;
    settings = {
      TLP_PROFILE_AC="BAL";
      TLP_PROFILE_BAT="SAV";
      PLATFORM_PROFILE_ON_AC="balanced";
      PLATFORM_PROFILE_ON_BAT="low-power";

      START_CHARGE_THRESH_BAT0 = 75;
      STOP_CHARGE_THRESH_BAT0 = 81;
      CPU_MIN_PERF_ON_AC = 0;
      CPU_MAX_PERF_ON_AC = 100;
      CPU_MIN_PERF_ON_BAT = 0;
      CPU_MAX_PERF_ON_BAT = 30;
    };
  };

  services.power-profiles-daemon.enable = true;


  services.playerctld.enable=true;
  services.fprintd.enable=true;
  services.languagetool.enable=true;
  services.udisks2.enable=true;
  services.gvfs.enable=true;
  
    
  programs.regreet.enable = true;
  
  users.users.paul = {
    isNormalUser = true;
    description = "Paul";
    extraGroups = [ "networkmanager" "wheel" ];
    packages =  [
    #  thunderbird
    ];
    shell=pkgs.zsh;
  };

  programs.nix-ld.enable = true;

  programs.kdeconnect.enable=true;
  programs.dconf.enable=true;

  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };
  services.pcscd.enable = true;


  services.openssh={
    enable=true;
  };

  programs.ssh={
    extraConfig="
        Host thinkpad
      ";
  };



  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;
  #nixpkgs.config.allowBroken=true;

  programs.zsh={
    enable=true;
    enableCompletion=true;
    autosuggestions.enable=true;
    syntaxHighlighting.enable=true;
    ohMyZsh={
       enable=true;
       theme="agnoster";
       plugins=["direnv"];
    };
    shellAliases = {
      edit = "sudo -e";
      #update = "sudo nixos-rebuild switch |& nom";
      update = "sudo nixos-rebuild switch --flake ~/nnnv5#nix-niri";
      youtube="uv tool run yt-dlp -x --add-metadata --no-check-certificates -a \"-\" -P \"/home/paul/Music\" ; picard ~/Music/*.(mp3|opus) -e CLUSTER -e LOOKUP clustered -e LOOKUP unclustered -e SAVE_MATCHED -e QUIT ";
    };
    shellInit= ''function y() {
    	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
    	command yazi "$@" --cwd-file="$tmp"
    	IFS= read -r -d "" cwd < "$tmp"
    	[ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd"
    	rm -f -- "$tmp"
    }'';
  };

  programs.direnv.enable=true;

  programs.vscode = {
	  enable = true;
	  extensions = with pkgs.vscode-extensions; [
	   	rust-lang.rust-analyzer
	   	ms-python.python
	   	ms-vscode.cpptools
	   	ocamllabs.ocaml-platform
	   	james-yu.latex-workshop
	   	vscjava.vscode-java-pack
	   	oracle.oracle-java
	   	redhat.java
	   	ms-python.vscode-python-envs
	   	ms-toolsai.jupyter
	  ];
	};

  programs.java = {
    enable = false;
    package = pkgs.jdk25_headless.override { enableJavaFX = true; };
    # package=pkgs.temurin-bin;
    #package=pkgs.oraclejdk;
  };
  
  programs.neovim.enable=true;
  
  xdg.portal={
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
    ];
    config = {
      common = {
        default = [ "hyprland" "gtk" ];
      };
    };
  };

  
  users.defaultUserShell=pkgs.zsh;
  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.sessionVariables={
    NIXOS_OZONE_WL = "1";
    QT_QPA_PLATFORMTHEME = "qt6ct";
    QT_QPA_PLATFORM = "wayland";
  };
  environment.variables.EDITOR = "hx";



  #  services.flatpak = {
  #   enable = true;
  #   # Set the remotes to official flathub repo - Unecessary
  #   # remotes = [
  #   #   {
  #   #     name = "flathub";
  #   #     location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
  #   #   }
  #   # ];
  #   # The packages to install
  #   packages = [
  #     "com.github.tchx84.Flatseal"
  #     "com.usebottles.bottles"
  #     # "org.freedesktop.Platform.VulkanLayer.vkBasalt/x86_64/25.08" # bottles # gets pinned
  #     # "org.freedesktop.Platform.VulkanLayer.gamescope/x86_64/25.08" # bottles # gets pinned
  #     # "org.freedesktop.Platform.VulkanLayer.MangoHud/x86_64/25.08" # bottles # gets pinned
  #     # "com.obsproject.Studio.Plugin.OBSVkCapture" # bottles # gets pinned
  #   ];
  # };

  
  environment.systemPackages = with pkgs; [
    git
  	micro
  	thunderbird
  	strawberry
  	yt-dlp
  	picard
  	kdePackages.partitionmanager
  	kdePackages.kget
  	kdePackages.filelight
  	kdePackages.kate
  	kdePackages.okular
  	kdePackages.breeze
  	kdePackages.dolphin
  	poppler
  	kile
  	fastfetch
  	rustc
  	rustup
  	cargo
  	ocaml
  	ocamlPackages.utop
  	ocamlPackages.lsp
  	gcc
  	resources
  	p7zip
  	unrar
  	texliveFull
  	texlivePackages.titlesec
  	libreoffice-qt
  	hunspell
    hunspellDicts.fr-any
  	nix-output-monitor
  	qbittorrent
  	ffmpeg
  	ntfs3g
  	uv
  	neovim
  	# ventoy
  	inkscape
  	smartmontools
  	qdirstat
  	playerctl
  	brightnessctl
  	xwayland-satellite
  	qt6.qtwayland
  	imagemagick
  	mupdf
  	wl-clipboard
  	nixfmt
  	statix
  	deadnix
    cliphist
    wlr-randr
    ddcutil
    sweet-nova
    # jetbrains.idea
    # jetbrains.jdk
    pinentry-tty
    clang-tools
    ocaml
    ocamlPackages.ocaml-lsp
    nil
    btop
    ncdu
    gdb
    uget
    linux-wifi-hotspot
    marksman
    obsidian
    pandoc
    usbutils
    libmtp
    powertop
    trash-cli
    glib
    inputs.helium.packages.${system}.default
    deno
    wev
    libinput
    xxd
    evtest
    godot_4_7
    steam-run
    github-desktop
    sioyek
    sxiv
    ghostscript
    sc-im
    lazygit
    blender
    gnumake
    file
    # protonplus
    # lutris
   ];
   # nixpkgs.config.permittedInsecurePackages = [
   #  "ventoy-1.1.10"
   # ];
   
   
  fonts = let
    mytex =
      pkgs.texliveConTeXt.withPackages
        (ps: with ps; [ 
          palatino
          tex-gyre
        ]);
    in {
    enableDefaultPackages=true;
    enableGhostscriptFonts=true;
    packages = builtins.attrValues {
      inherit (pkgs)
        inter;
    } ++ [pkgs.nerd-fonts.jetbrains-mono mytex.fonts ];
    fontconfig={
      defaultFonts= {
        monospace=["Jetbrains mono"];
      };
    };
  };


  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?
  nix.settings.experimental-features=["nix-command" "flakes"];

}

