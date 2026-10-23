{ config, pkgs, inputs, ... }:

{
  imports=[
    ./niri.nix
  ];
  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "paul";
  home.homeDirectory = "/home/paul";

  home.stateVersion = "26.05"; # Please read the comment before changing.

  home.packages = [
  ];

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    # ".config/noctalia/config.toml".source = config.lib.file.mkOutOfStoreSymlink "./noctalia-config.toml";
    ".local/state/noctalia/settings.toml".source=config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nnnv5/noctalia-settings.toml";
    # # Building this configuration will create a copy of 'dotfiles/screenrc' in
    # # the Nix store. Activating the configuration will then make '~/.screenrc' a
    # # symlink to the Nix store copy.
    # ".screenrc".source = dotfiles/screenrc;

    # # You can also set the file content immediately.
    # ".gradle/gradle.properties".text = ''
    #   org.gradle.console=verbose
    #   org.gradle.daemon.idletimeout=3600000
    # '';
  };

  # Home Manager can also manage your environment variables through
  # 'home.sessionVariables'. These will be explicitly sourced when using a
  # shell provided by Home Manager. If you don't want to manage your shell
  # through Home Manager then you have to manually source 'hm-session-vars.sh'
  # located at either
  #
  #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  /etc/profiles/per-user/paul/etc/profile.d/hm-session-vars.sh
  #
  home.sessionVariables = {
    # EDITOR = "emacs";
    QT_QPA_PLATFORMTHEME="qt5ct";
  };

  home.pointerCursor={
    name="Sweet-cursors";
    gtk.enable=true;
    x11.enable=true;
    size=24;
    package=pkgs.sweet-nova;
  };
  

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  # programs.alacritty={
  #   enable = true;
  #   settings={
  #     font={
  #       normal={
  #         family="JetBrainsMono NF";
  #       };
  #     };
  #   };
  # };

  programs.kitty = {
    enable=true;
    shellIntegration.enableZshIntegration=true;
    font={
      name="JetBrainsMono NF";
      size=11;
    };
    settings={
      confirm_os_window_close = 0;
      enable_audio_bell = false;
      allow_cloning=true;
    };
    themeFile="GruvboxMaterialDarkMedium";
    keybindings={
      "ctrl+f"="clone-in-kitty";
    };
  };

  programs.yazi=

  {
    enable = true;
 		enableZshIntegration = true;
		shellWrapperName = "y";
	  plugins = {
        inherit (pkgs.yaziPlugins)
        mount
        mediainfo
        recycle-bin
        gvfs
        ;
        kdeconnect-send=pkgs.fetchFromGitHub {
          owner = "Deepak22903";
          repo = "kdeconnect-send.yazi";
          rev = "master";
          hash= "sha256-pfvmjQw8m/0yUdCK+TW0mvZDWAfyx1skmPjvWSTvk00=";
        };
    };
    keymap={
      mgr.prepend_keymap=[
        { on = [ "f"  "m" ]; run = "plugin gvfs -- select-then-mount"; desc = "Select device then mount" ;}
        { on = [ "f"  "R" ]; run = "plugin gvfs -- remount-current-cwd-device"; desc = "Remount device under cwd" ;}
        # { on = [ "f"  "u" ]; run = "plugin gvfs -- select-then-unmount"; desc = "Select device then unmount" ;}
        { on = [ "f"  "u" ]; run = "plugin gvfs -- select-then-unmount --eject"; desc = "Select device then eject" ;}
        { on = [ "f"  "U" ]; run = "plugin gvfs -- select-then-unmount --eject --force"; desc = "Select device then force to eject/unmount" ;}
        { on = [ "f"  "a" ]; run = "plugin gvfs -- add-mount"; desc = "Add a GVFS mount URI" ;}
        { on = [ "f"  "e" ]; run = "plugin gvfs -- edit-mount"; desc = "Edit a GVFS mount URI" ;}
        { on = [ "f"  "r" ]; run = "plugin gvfs -- remove-mount"; desc = "Remove a GVFS mount URI" ;}
        # { on = [ "f"  "m" ]; run = "plugin gvfs -- jump-to-device"; desc = "Select device then jump to its mount point" ;}
        { on = [ "f"  "m" ]; run = "plugin gvfs -- jump-to-device --automount"; desc = "Automount then select device to jump to its mount point" ;}
        { on = [ "f"  "t" ]; run = "plugin gvfs -- automount-when-cd"; desc = "Enable automount when cd to device under cwd" ;}
        { on = [ "f"  "T" ]; run = "plugin gvfs -- automount-when-cd --disabled"; desc = "Disable automount when cd to device under cwd" ;}
        { on   = "<C-s>";run  = "plugin kdeconnect-send";desc = "Send selected files via KDE Connect";}
        { on="M"; run = "plugin mount"; desc="Mount";}
        { on = ["R" "o"]; run = "plugin recycle-bin -- open";        desc = "Open Trash" ;}
        { on = ["R" "e"]; run = "plugin recycle-bin -- empty";       desc = "Empty Trash" ;}
        { on = ["R" "D"]; run = "plugin recycle-bin -- emptyDays";   desc = "Empty by days deleted" ;}
        { on = ["R" "d"]; run = "plugin recycle-bin -- delete";      desc = "Delete from Trash" ;}
        { on = ["R" "r"]; run = "plugin recycle-bin -- restore";     desc = "Restore from Trash" ;}
      ];
    };
		settings={
      plugin.prepend_preloaders=[
        { mime = "{audio,video,image}/*"; run = "mediainfo" ;}
        { mime = "application/subrip"; run = "mediainfo" ;}
        { mime = "image/x-eps"; run = "mediainfo" ;}
        { mime = "application/eps"; run = "mediainfo" ;}
      ];
		  opener={
		    edit=[{run = ''hx %s''; block=true; desc= "Helix";}];
        view=[{run = ''sxiv "$@"''; oprhan=true; desc = "Sxiv";}];
        view-pdf=[{run = ''zathura "$@"''; orphan=true; desc="Zathura";}
                  {run = ''sioyek "$@"''; orphan=true; desc="Sioyek";}
                  {run = ''mupdf "$@"''; oprhan=true; desc = "MuPDF";}];
		    play=[{run = ''mpv "$@"''; orphan=true; desc= "MPV";}];
		    edit-doc=[{run=''libreoffice "$@"''; orphan=true; desc = "LibreOffice";}];
		    play-audio=[{run = ''strawberry "$@"''; orphan=true; desc = "Strawberry";}];
		    open-vscode=[{run = ''code "$@"'';  orphan=true; desc="VS Code";}];
		    unzip=[{run=''7z x "$1" -aos -o"''${1%.*}"''; desc="7zip";}];
		    picard=[{run=''picard "$@"''; desc="Picard";}];
		    open-shell=[{run=''nix shell "$@"''; block=true;desc="Open Shell";}];
		    obsidian=[{run=''obsidian "$@"''; orphan=true; desc="Obsidian";}];
      };
		  open={
  		  rules=[
  		    { url = "*.{pdf,epub}"; use=["view-pdf"];}
  		    { url = "*.md"; use=["obsidian" "edit"];}
  		    { mime = "application/vnd.*"; use="edit-doc";}
  		    { url =  "*.{doc,docx,odt,pptx,ppt,odf,xls,xlsx,ods,odp}"; use="edit-doc";}
  		    { mime = "video/*"; use="play";}
  		    { mime = "image/*"; use="view";}
  		    { mime = "audio/*"; use=["play-audio" "picard"];}
  		    { url = "*.{zip,rar,tar.gz,7z}"; use="unzip";}
  		    { url= "*.{conf,json}"; use=["edit" "open-vscode" "edit-doc"];}
  		    { mime = "text/*"; use=["edit" "open-vscode" "edit-doc"];}
  		  ];
  		};
		};
  };

  programs.firefox={
    enable=true;
    languagePacks=["fr"];
    policies={
      Preferences={
        "full-screen-api.ignore-widgets"={
          Value = true;
          Status = "locked";
        };
      };
      
      ExtensionSettings={
        "uBlock0@raymondhill.net" = {
          default_area = "menupanel";
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
          installation_mode = "force_installed";
          private_browsing = true;
        };
        "Protonvpn"={
          install_url="https://addons.mozilla.org/firefox/downloads/latest/proton-vpn-firefox-extension/latest.xpi";
        };
      };
    };
  };



  programs.helix={
    enable=true;
    settings={
      editor.file-picker.hidden=true;
      theme = "gruvbox-material";
    };
    languages={
      language-server.ruff={
          command="uvx";
          args=["ruff" "server"];
          environment={"RUFF_TRACE" = "messages";};
        };
        
      language=[{
       name="python";
       language-servers=["ruff"];
       formatter = { command = "sh"; args = ["-c"  "uvx ruff check --fix - | uvx ruff format -"] ;};
      }];
    };
  };


  programs.mpv.enable=true;

  programs.zathura={
    enable=true;
    options={
      selection-clipboard="clipboard";
    };
  };


 # programs.lutris = {
 #    enable = true;

 #    defaultWinePackage = pkgs.proton-ge-bin;
 #    protonPackages = [ pkgs.proton-ge-bin ]; # config.programs.steam.extraCompatPackages;
 #  };



  qt= 
  let p = {
    Appearance={
      style="breeze";
      standard_dialogue="xdgdesktopportal";
    };
    Fonts={
      fixed="\"JetBrainsMono NF,11\"";
      general= "\"DejaVu,10\"";
    };
  } ; in
  {
    enable=true;
    platformTheme.name="qtct";
    style.name="breeze";
    qt5ctSettings=p;
    qt6ctSettings=p;
  };


  gtk = {
    enable=true;
    iconTheme={
      package=pkgs.papirus-icon-theme;
      name="Papirus";
    };
  };

  # services.swayidle =
  # let
  #   lock="loginctl lock-session";
  #   display = status: "${pkgs.niri}/bin/niri msg action power-${status}-monitors";
  # in
  # {
  #   enable = true;
  #   timeouts = [
  #     {
  #       timeout = 25;
  #       command = display "off";
  #       resumeCommand = display "on";
  #     }
  #     {
  #       timeout = 30;
  #       command = "${pkgs.systemd}/bin/systemctl suspend";
  #     }
  #   ];
  #   events = {
  #     "before-sleep" = (display "off") + "; " + lock;
  #     "after-resume" = display "on";
  #     "lock"= (display "off") + "; " + lock;
  #     "unlock"= display "on";
  #    };
  # };

  services.hypridle={
    enable=true;
  
    settings={
      general = {
        # lock_cmd = "loginctl lock-session";                                     # avoid starting multiple hyprlock instances.
        # before_sleep_cmd = "loginctl lock-session";                                  # lock before suspend.
        # after_sleep_cmd = "niri msg action power-on-monitors";  # to avoid having to press a key twice to turn on the display.
        lock_cmd="";
        before_sleep_cmd="";
        after_sleep_cmd="";
      };

      listener=[
        {
          timeout = 55;     
          on-timeout = "brightnessctl -s set 1";         # set monitor backlight to minimum, avoid 0 on OLED monitor.
          on-resume = "brightnessctl -r";               # monitor backlight restore.
        }

      # turn off keyboard backlight, comment out this section if you dont have a keyboard backlight.
        { 
          timeout = 10 ;                        
          on-timeout = "brightnessctl -sd tpacpi::kbd_backlight set 0"; # turn off keyboard backlight.
          on-resume = "brightnessctl -rd tpacpi::kbd_backlight";        # turn on keyboard backlight.
          ignore_inhibit=true;
        }
        {
          timeout = 300;                       # 5min
          on-timeout = "loginctl lock-session";            # lock screen when timeout has passed
        }

        {
          timeout = 60;                                                                                 # 5.5min
          on-timeout = "niri msg action power-off-monitors";                            # screen off when timeout has passed
          on-resume = "niri msg action power-on-monitors";          # screen on when activity is detected after timeout has fired.
        }
        {
          timeout = 1800;                                # 30min
          on-timeout = "noctalia msg session lock-and-suspend";                # suspend pc
        }
      ];
    };
  };
}


  

