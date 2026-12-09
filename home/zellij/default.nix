{ ... }:

{
  programs.zellij = {
    # Explicit: Home Manager defaults this to home.shell.enableZshIntegration (true),
    # which would start Zellij in every new zsh.
    enableZshIntegration = false;

    settings = {
      pane_frames = false;
      show_startup_tips = false;
      ui = {
        pane_frames = {
          hide_session_name = true;
        };
      };
    };
  };
}
