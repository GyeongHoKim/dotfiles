-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
if vim.fn.has("win32") == 1 then
  if vim.fn.executable("pwsh") == 1 then
    -- See :help shell-powershell and :help shell-pwsh
    vim.o.shell = "pwsh"
    vim.o.shelltemp = false
    vim.o.shellcmdflag = "-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command "
      .. "[Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.UTF8Encoding]::new();"
      .. "$PSDefaultParameterValues['Out-File:Encoding']='utf8';"
      .. "$PSStyle.OutputRendering = 'PlainText';"
    vim.o.shellpipe = "> %s 2>&1"
    vim.o.shellquote = ""
    vim.o.shellxquote = ""
    vim.env.__SuppressAnsiEscapeSequences = "1"
  end
elseif vim.fn.executable("zsh") == 1 then
  vim.o.shell = "zsh"
end
