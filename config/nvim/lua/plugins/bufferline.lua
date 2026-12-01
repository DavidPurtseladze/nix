return {
    "akinsho/bufferline.nvim",
    version = "*",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    event = "VeryLazy",
    keys = {
        { "<S-l>", "<cmd>BufferLineCycleNext<cr>", desc = "next tab" },
        { "<S-h>", "<cmd>BufferLineCyclePrev<cr>", desc = "prev tab" },
        { "]b", "<cmd>BufferLineMoveNext<cr>", desc = "move tab right" },
        { "[b", "<cmd>BufferLineMovePrev<cr>", desc = "move tab left" },
        { "<leader>bp", "<cmd>BufferLineTogglePin<cr>", desc = "pin tab" },
        { "<leader>bo", "<cmd>BufferLineCloseOthers<cr>", desc = "close other tabs" },
        { "<leader>bb", "<cmd>BufferLinePick<cr>", desc = "pick tab" },
        {
            "<leader>bd",
            function()
                local buf = vim.api.nvim_get_current_buf()
                vim.cmd("BufferLineCyclePrev")
                if vim.api.nvim_get_current_buf() == buf then
                    vim.cmd("enew")
                end
                vim.cmd("bdelete " .. buf)
            end,
            desc = "close tab",
        },
    },
    opts = {
        options = {
            diagnostics = "nvim_lsp",
            always_show_bufferline = true,
            show_buffer_close_icons = true,
            separator_style = "thin",
            offsets = {
                {
                    filetype = "neo-tree",
                    text = "Files",
                    highlight = "Directory",
                    text_align = "left",
                },
            },
        },
    },
}
