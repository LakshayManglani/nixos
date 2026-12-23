{ config, pkgs, ... }:

{
  defaultEditor = true;

  viAlias = true;
  vimAlias = true;

  clipboard.providers.wl-copy.enable = true;
  clipboard.register = "unnamedplus";

  opts = {
    number = true;
    relativenumber = true;
  };

  extraPackages = with pkgs; [
    nixfmt
    stylua
  ];

  dependencies.ripgrep.enable = true;
  dependencies.fd.enable = true;

  plugins.treesitter = {
    enable = true;
    highlight.enable = true;
    indent.enable = true;

    grammarPackages = with config.plugins.treesitter.package.builtGrammars; [
      html
      json
      lua
      markdown
      markdown_inline
      nix
    ];
  };

  plugins.lsp.enable = true;

  lsp.servers = {
    nil_ls.enable = true;
    lua_ls.enable = true;
  };

  plugins.conform-nvim = {
    enable = true;

    settings = {
      formatters_by_ft = {
        nix = [ "nixfmt" ];
        lua = [ "stylua" ];
      };

      format_on_save = {
        timeout_ms = 500;
        lsp_format = "fallback";
      };
    };
  };

  plugins.blink-cmp = {
    enable = true;
  };

  plugins.telescope = {
    enable = true;
  };

  plugins.which-key.enable = true;

  plugins.nvim-autopairs.enable = true;
  plugins.nvim-surround.enable = true;

  plugins.gitsigns.enable = true;
  plugins.lualine.enable = true;
  plugins.bufferline.enable = true;

  plugins.lazygit = {
    enable = true;
  };

  dependencies.lazygit.enable = true;

  plugins.trouble.enable = true;
  plugins.web-devicons.enable = true;

  # Markdown rendering: simple inline view (render-markdown) + live browser preview (markdown-preview)
  plugins.render-markdown.enable = true;

  plugins.markdown-preview = {
    enable = true;
    settings = {
      theme = "dark";
      auto_close = 1;
    };
  };

  plugins.neo-tree = {
    enable = true;

    settings = {
      close_if_last_window = true;
      enable_git_status = true;
      enable_diagnostics = true;

      filesystem = {
        follow_current_file.enabled = true;
        use_libuv_file_watcher = true;
      };

      window = {
        mappings = {
          l = "open";
        };
      };
    };
  };

  plugins.toggleterm = {
    enable = true;

    settings = {
      direction = "float";
      float_opts = {
        border = "curved";
      };
      open_mapping = "[[<C-/\>]]";
    };
  };
}
