{
  config,
  lib,
  pkgs,
  ...
}:
with lib; let
  cfg = config.features.cli.neovim;

  treesitter = pkgs.vimPlugins.nvim-treesitter.withPlugins (p:
    with p; [
      html
      css
      javascript
      typescript
      tsx
      php
      blade
      go
      rust
      lua
      vim
      vimdoc
      query
      bash
      json
      yaml
      markdown
      markdown_inline
      regex
    ]);

  treesitterBundle = pkgs.symlinkJoin {
    name = "nvim-treesitter-bundle";
    paths = [treesitter] ++ treesitter.dependencies;
  };
in {
  options.features.cli.neovim.enable = mkEnableOption "Neovim";

  config = mkIf cfg.enable {
    xdg.dataFile."nvim-nix/nvim-treesitter".source = treesitterBundle;

    home.packages = [pkgs.stylua pkgs.codeium];

    programs.neovim = {
      enable = true;
      viAlias = true;
      vimAlias = true;
      defaultEditor = true;
      sideloadInitLua = true;
      withRuby = false;
      withPython3 = false;
      withNodeJs = false;
    };
  };
}
