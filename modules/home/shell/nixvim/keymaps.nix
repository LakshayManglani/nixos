{
  globals = {
    mapleader = " ";
    maplocalleader = " ";
  };

  keymaps = [
    # Window navigation
    {
      key = "<C-h>";
      action = "<C-w>h";
      mode = "n";
      options.desc = "Go to Left Window";
    }
    {
      key = "<C-j>";
      action = "<C-w>j";
      mode = "n";
      options.desc = "Go to Lower Window";
    }
    {
      key = "<C-k>";
      action = "<C-w>k";
      mode = "n";
      options.desc = "Go to Upper Window";
    }
    {
      key = "<C-l>";
      action = "<C-w>l";
      mode = "n";
      options.desc = "Go to Right Window";
    }

    # Buffers
    {
      key = "<S-h>";
      action = "<cmd>bprevious<CR>";
      mode = "n";
      options.desc = "Previous Buffer";
    }
    {
      key = "<S-l>";
      action = "<cmd>bnext<CR>";
      mode = "n";
      options.desc = "Next Buffer";
    }

    # Save
    {
      key = "<C-s>";
      action = "<cmd>w<CR>";
      mode = [
        "n"
        "i"
        "x"
        "s"
      ];
      options.desc = "Save File";
    }

    # Diagnostics
    {
      key = "]d";
      action = "<cmd>lua vim.diagnostic.goto_next()<CR>";
      mode = "n";
      options.desc = "Next Diagnostic";
    }
    {
      key = "[d";
      action = "<cmd>lua vim.diagnostic.goto_prev()<CR>";
      mode = "n";
      options.desc = "Previous Diagnostic";
    }

    # Format
    {
      key = "<leader>cf";
      action = "<cmd>lua require('conform').format({ async = true, lsp_fallback = true })<CR>";
      mode = [
        "n"
        "x"
      ];
      options.desc = "Format";
    }

    # LazyGit
    {
      key = "<leader>gg";
      action = "<cmd>LazyGit<CR>";
      mode = "n";
      options.desc = "LazyGit";
    }

    # Trouble
    {
      key = "<leader>xx";
      action = "<cmd>Trouble diagnostics toggle<CR>";
      mode = "n";
      options.desc = "Diagnostics";
    }

    # Neo-tree
    {
      key = "<leader>e";
      action = "<cmd>Neotree toggle<CR>";
      mode = "n";
      options.desc = "File Explorer (Neo-tree)";
    }

    # Markdown (markview + browser markdown-preview)
    {
      key = "<leader>mp";
      action = "<cmd>MarkdownPreviewToggle<CR>";
      mode = "n";
      options.desc = "Markdown Browser Preview";
    }
    {
      key = "<leader>mt";
      action = "<cmd>Markview toggle<CR>";
      mode = "n";
      options.desc = "Toggle Markview";
    }
    {
      key = "<leader>ms";
      action = "<cmd>Markview splitToggle<CR>";
      mode = "n";
      options.desc = "Toggle Markview Split";
    }

    # Buffers
    {
      key = "[b";
      action = "<cmd>bprevious<CR>";
      mode = "n";
      options.desc = "Previous Buffer";
    }
    {
      key = "]b";
      action = "<cmd>bnext<CR>";
      mode = "n";
      options.desc = "Next Buffer";
    }
    {
      key = "<leader>bb";
      action = "<cmd>e #<CR>";
      mode = "n";
      options.desc = "Switch to Other Buffer";
    }
    {
      key = "<leader>bd";
      action = "<cmd>bdelete<CR>";
      mode = "n";
      options.desc = "Delete Buffer";
    }

    # Git hunks
    {
      key = "<leader>hs";
      action = "<cmd>Gitsigns stage_hunk<CR>";
      mode = "n";
      options.desc = "Stage Hunk";
    }
    {
      key = "<leader>hr";
      action = "<cmd>Gitsigns reset_hunk<CR>";
      mode = "n";
      options.desc = "Reset Hunk";
    }
    {
      key = "<leader>hp";
      action = "<cmd>Gitsigns preview_hunk<CR>";
      mode = "n";
      options.desc = "Preview Hunk";
    }
    {
      key = "]h";
      action = "<cmd>Gitsigns next_hunk<CR>";
      mode = "n";
      options.desc = "Next Hunk";
    }
    {
      key = "[h";
      action = "<cmd>Gitsigns prev_hunk<CR>";
      mode = "n";
      options.desc = "Previous Hunk";
    }
  ];

  plugins.telescope.keymaps = {
    "<leader>ff" = {
      action = "find_files";
      options.desc = "Find Files";
    };

    "<leader><leader>" = {
      action = "find_files";
      options.desc = "Find Files";
    };

    "<leader>fg" = {
      action = "live_grep";
      options.desc = "Live Grep";
    };

    "<leader>fb" = {
      action = "buffers";
      options.desc = "Buffers";
    };

    "<leader>fr" = {
      action = "oldfiles";
      options.desc = "Recent Files";
    };
  };

  lsp.keymaps = [
    {
      key = "gd";
      lspBufAction = "definition";
    }
    {
      key = "gr";
      lspBufAction = "references";
    }
    {
      key = "gI";
      lspBufAction = "implementation";
    }
    {
      key = "gy";
      lspBufAction = "type_definition";
    }
    {
      key = "gD";
      lspBufAction = "declaration";
    }
    {
      key = "K";
      lspBufAction = "hover";
    }
    {
      key = "<leader>ca";
      lspBufAction = "code_action";
      mode = [
        "n"
        "x"
      ];
    }
    {
      key = "<leader>cr";
      lspBufAction = "rename";
    }
  ];
}
