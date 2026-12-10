return {
    {
        "lervag/vimtex",
        init = function()
            vim.g.tex_flavor = "latex"
        end,
    },
    "rhysd/vim-grammarous",
    {
        "dpelle/vim-LanguageTool",
        init = function()
            vim.g.languagetool_jar = "/home/steven/bin/languagetool/languagetool-commandline.jar"
            vim.g.languagetool_lang = "de-DE"
            vim.g.languagetool_disable_rules = "LEERZEICHEN_HINTER_DOPPELPUNKT,GERMAN_SPELLER_RULE"
        end,
    },
    "dbmrq/vim-ditto",
    {
        "ron89/thesaurus_query.vim",
        init = function()
            vim.g.tq_map_keys = 0
            vim.g.tq_language='de'
        end,
    },
    {
        "obsidian-nvim/obsidian.nvim",
        lazy = false,
        dependencies = { "nvim-lua/plenary.nvim", "ibhagwan/fzf-lua" },
        opts = {
            workspaces = {
                { name = "personal", path = "~/notes/" },
            },
            legacy_commands = false,
            daily_notes = {
                folder = "daily",
                date_format = "%Y-%m-%d.%a",
            },
            templates = {
                folder = "tmpl",
                date_format = "%Y-%m-%d.%a",
            },
            attachments = {
                folder = "tmpl",
            },
            ui = {
                enable = false,
                bullets = { char = "", hl_group = "ObsidianBullet" },
                max_file_length = 100000,
            },
            checkbox = {
                order = { " ", "x" },
            },
            picker = {
                name = "fzf-lua",
                note_mappings = {
                    new = "<C-x>",
                    insert_link = "<C-l>",
                },
                tag_mappings = {
                    tag_note = "<C-x>",
                    insert_tag = "<C-l>",
                }
            },
            link = {
                style = function(opts)
                    ---@type string
                    local header_or_block = ""
                    if opts.anchor then
                        header_or_block = string.format("#%s", opts.anchor.header)
                    elseif opts.block then
                        header_or_block = string.format("#%s", opts.block.id)
                    end
                    return string.format("[[%s%s]]", opts.label, header_or_block)
                end
            }, -- Create as [[link]]

            note_id_func = function(title)
                -- Create note IDs in a Zettelkasten format with a timestamp and a suffix.
                -- In this case a note with the title 'My new note' will be given an ID that looks
                -- like '1657296016-my-new-note', and therefore the file name '1657296016-my-new-note.md'.
                -- You may have as many periods in the note ID as you'd like—the ".md" will be added automatically
                local suffix = ""
                if title ~= nil then
                    -- If title is given, transform it into valid file name.
                    suffix = title:gsub(" ", "-"):gsub("[^A-Za-z0-9-]", ""):lower()
                else
                    -- If title is nil, just add 4 random uppercase letters to the suffix.
                    for _ = 1, 4 do
                        suffix = suffix .. string.char(math.random(65, 90))
                    end
                    suffix = tostring(os.time()) .. "-" .. suffix
                end
                return suffix
            end,

        },
        -- init = function()
        --     vim.cmd([[
        --         augroup markdown_conceal
        --         autocmd!
        --         " Setup formatexpr specified filetype(s).
        --         autocmd FileType markdown setlocal conceallevel=1 concealcursor=
        --         augroup end
        --     ]])
        -- end,
        keys = {
            { "<leader>ot", "<cmd>Obsidian today<cr>", desc = "Obsidian Today" },
            { "<leader>oy", "<cmd>Obsidian yesterday<cr>", desc = "Obsidian Yesterday" },
            { "<leader>om", "<cmd>Obsidian tomorrow<cr>", desc = "Obsidian Tomorrow" },
            { "<leader>on", "<cmd>Obsidian new<cr>", desc = "Obsidian New Note" },
            { "<leader>os", "<cmd>Obsidian search<cr>", desc = "Obsidian Search" },
            { "<leader>oq", "<cmd>Obsidian quick_switch<cr>", desc = "Obsidian Quick Switch" },
            { "<leader>oa", "<cmd>Obsidian tags<cr>", desc = "Obsidian Tags" },
            { "<leader>od", "<cmd>Obsidian dailies<cr>", desc = "Obsidian Dailies" },
        },
    },
    {
        "OXY2DEV/markview.nvim",
        enabled = true,
        lazy = false,

        init = function()
            -- markview's built-in nvim-cmp integration also overrides the cmp sources of the
            -- "codecompanion" filetype, which hides codecompanion's own completions.
            -- Skip it and register the markview source for markdown only (see config below).
            vim.g.markview_cmp_loaded = true
        end,

        config = function()
            -- Define different colors for Markdown headers
            local function set_gruvbox_rainbow_headings()
                -- Gruvbox dark bright accent palette
                local colors = {
                    "#fe8019", -- H1: Orange
                    "#fabd2f", -- H2: Yellow
                    "#b8bb26", -- H3: Green
                    "#8ec07c", -- H4: Aqua
                    "#d3869b", -- H5: Purple
                    "#fb4934", -- H6: Red
                }

                for i, hex in ipairs(colors) do
                    vim.api.nvim_set_hl(0, "@markup.heading." .. i .. ".markdown", {
                        fg = hex,
                        bold = true,
                    })
                end
            end

            -- Apply immediately if gruvbox is already loaded
            set_gruvbox_rainbow_headings()

            -- Re-apply automatically if you reload or switch colorschemes
            vim.api.nvim_create_autocmd("ColorScheme", {
                pattern = "*gruvbox*",
                callback = set_gruvbox_rainbow_headings,
            })

            local presets = require("markview.presets")

            --- Formats heading numbers starting from heading_2 (skips heading_1)
            ---@param _ integer
            ---@param item table
            ---@return string
            local function get_sub_number(_, item)
                if not item or not item.levels then
                    return ""
                end

                local parts = {}
                for i = 2, #item.levels do
                    if item.levels[i] ~= 0 then
                        table.insert(parts, item.levels[i])
                    end
                end

                if #parts == 0 then
                    return ""
                end

                return table.concat(parts, ".") .. ". "
            end

            require("markview.extras.editor").setup();

            require('markview').setup({
                preview = {
                    icon_provider = "devicons", -- or "mini" / "internal"
                    modes = { "n", "no", "i", "c" },
                    filetypes = { "markdown", "codecompanion" },
                    ignore_buftypes = {},
                    hybrid_modes = { "i", "n" },
                    hybrid_mode = true,
                },
                markdown = {
                    headings = vim.tbl_deep_extend("force", presets.headings.marker, {
                        -- Style heading_1 as an unnumbered document title
                        heading_1 = {
                            icon = "   ", -- or "" for plain title text
                        },
                        -- Start numbering at heading_2 (1, 1.1, 1.1.1, etc.)
                        heading_2 = { icon = get_sub_number },
                        heading_3 = { icon = get_sub_number },
                        heading_4 = { icon = get_sub_number },
                        heading_5 = { icon = get_sub_number },
                        heading_6 = { icon = get_sub_number },
                    }),
                    block_quotes = presets.obsidian,
                    horizontal_rules = presets.thin,
                    list_items = {
                        enable = false,
                    },
                }
            })

            local has_cmp, cmp = pcall(require, "cmp")
            if has_cmp then
                cmp.register_source("cmp-markview", require("cmp-markview"))
                cmp.setup.filetype("markdown", {
                    sources = vim.list_extend(vim.deepcopy(require("cmp.config").global.sources or {}), {
                        { name = "cmp-markview", keyword_length = 1 },
                    }),
                })
            end

            -- Fold headers
            vim.treesitter.query.set("markdown", "folds", [[
                ((section (atx_heading)) @fold
                (#trim! @fold))
            ]])

            local foldexpr = "v:lua.vim.treesitter.foldexpr()"

            -- Fold options are window-local, so apply them to every window showing the buffer.
            -- BufWinEnter covers buffers that were loaded in the background (e.g. by
            -- codecompanion or an LSP), where FileType fires while another window is current.
            vim.api.nvim_create_autocmd({ "FileType", "BufWinEnter" }, {
                callback = function(args)
                    if vim.bo[args.buf].filetype ~= "markdown" then
                        return
                    end
                    for _, win in ipairs(vim.fn.win_findbuf(args.buf)) do
                        local wo = vim.wo[win][0]
                        -- Skip windows that are already set up, so open/closed folds are kept.
                        -- Check foldmethod too: e.g. the lua ftplugin sets this foldexpr with foldmethod=manual.
                        if wo.foldmethod ~= "expr" or wo.foldexpr ~= foldexpr then
                            wo.foldmethod = "expr"
                            wo.foldexpr = foldexpr
                            wo.foldtext = ""     -- show the (rendered) heading line itself as the fold line
                            wo.foldlevel = 99    -- start with everything open
                        end
                    end
                end,
            })

            -- Files given on the command line (`nvim README.md`) get their folds computed before
            -- VimEnter. vim.treesitter.foldexpr() drops its fold cache on VimEnter without updating
            -- the window, which leaves no folds. Recompute them once startup is done.
            vim.api.nvim_create_autocmd("VimEnter", {
                once = true,
                callback = function()
                    vim.schedule(function()
                        for _, win in ipairs(vim.api.nvim_list_wins()) do
                            if vim.wo[win].foldmethod == "expr" and vim.wo[win].foldexpr == foldexpr then
                                vim.api.nvim_win_call(win, function()
                                    vim.cmd("normal! zx")
                                end)
                            end
                        end
                    end)
                end,
            })
        end,
    },
}
