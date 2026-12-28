vim.pack.add({
    "https://github.com/glacambre/firenvim", -- use nvim in browser, add extension
})
-- Firenvim configuration table (must be set before firenvim#run is called)
vim.g.firenvim_config = {
    globalSettings = {
        alt = "all",
    },
    localSettings = {
        [".*"] = {
            cmdline = "neovim",
            content = "text",
            priority = 0,
            selector = "textarea",
            takeover = "once", -- use "never" to trigger manually with <C-e>
        },
        ["https?://github.com/"] = {
            takeover = "always",
            priority = 1,
        },
    },
}

-- Firenvim itself is added in plugins/text_editing.lua.
-- vim.pack has no `build` hook, so the browser native-messaging manifest has
-- to be (re)installed with `:call firenvim#install(0)`.
local function install_firenvim()
    -- pcall: the autoload function may not exist yet before the plugin is added
    local ok, err = pcall(vim.cmd, "call firenvim#install(0)")
    if not ok then
        vim.notify("Firenvim install failed: " .. err, vim.log.levels.WARN)
    end
end

local firenvim_script = vim.fs.normalize(vim.fn.stdpath("data") .. "/../firenvim/firenvim")
if vim.fn.has("win32") == 1 then
    firenvim_script = firenvim_script:gsub("firenvim$", "firenvim.bat")
end
if vim.fn.filereadable(firenvim_script) == 0 then
    install_firenvim()
end

vim.api.nvim_create_autocmd("PackChanged", {
    desc = "Reinstall Firenvim browser native-messaging manifest",
    callback = function(ev)
        if ev.data.spec.name == "firenvim" and ev.data.kind ~= "delete" then
            install_firenvim()
        end
    end,
})

-- Keep browser frames clean
if vim.g.started_by_firenvim then
    vim.o.laststatus = 0
    vim.o.showtabline = 0
end

-- Set Markdown for GitHub textareas
vim.api.nvim_create_autocmd("BufEnter", {
    pattern = "github.com_*.txt",
    command = "setlocal filetype=markdown",
})
