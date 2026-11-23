{ lib, ... }:

{
  imports = [ ./. ];

  desktop.fontSize = 16;
  desktop.barFontSize = 16;

  xsession.windowManager.i3.config = {
    # Thicker window borders than i3's default 2px
    window.border = 5;
    floating.border = 5;

    startup = [
      # Set up the monitors
      {
        command = lib.concatStringsSep " " [
          "xrandr"
          "--output HDMI-1-0 --mode 2560x1440 --pos 0x565 --rotate left"
          "--output HDMI-1-1 --primary --mode 3840x2160 --pos 1440x0 --rotate left"
          "--output DP-1 --mode 2560x1440 --pos 3600x565 --rotate left"
        ];
        notification = false;
      }

      # Speed up the Logitech mouse.
      {
        command = /* bash */ ''xinput --set-prop "Logitech USB Receiver Mouse" "libinput Accel Speed" 1'';
        always = true;
        notification = false;
      }
    ];
  };
}
