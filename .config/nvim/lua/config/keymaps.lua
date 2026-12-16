-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- 현재 파일 실행 (VS Code의 F5 / 실행 버튼처럼)
-- 아래쪽 터미널에서 실행되므로 input() 같은 키보드 입력도 그대로 됨
local run_term ---@type snacks.win?

local function run_file()
  if vim.bo.buftype ~= "" or vim.fn.expand("%") == "" then
    return Snacks.notify.warn("실행할 파일이 없어요 (먼저 파일을 저장하세요)")
  end
  vim.cmd.stopinsert()
  vim.cmd("silent! write")

  local q = vim.fn.shellescape
  local file = vim.fn.expand("%:p")
  local dir = vim.fn.expand("%:p:h")
  local bin_dir = vim.fn.stdpath("cache") .. "/run"
  vim.fn.mkdir(bin_dir, "p")
  local bin = q(bin_dir .. "/" .. vim.fn.expand("%:t:r")) -- 컴파일 결과물은 ~/.cache/nvim/run 에 (소스 폴더를 안 더럽힘)

  local find_up = function(name, type)
    return vim.fs.find(name, { path = dir, upward = true, type = type })[1]
  end

  local runners = {
    python = function()
      -- 가까운 상위 폴더에 .venv 가 있으면 그 파이썬을 사용
      local venv = find_up(".venv", "directory")
      return (venv and q(venv .. "/bin/python") or "python3") .. " " .. q(file)
    end,
    rust = function()
      local cargo = find_up("Cargo.toml", "file")
      if cargo then
        return "cargo run --manifest-path " .. q(cargo)
      end
      return "rustc " .. q(file) .. " -o " .. bin .. " && " .. bin
    end,
    c = function()
      return "gcc -O2 -Wall " .. q(file) .. " -o " .. bin .. " -lm && " .. bin
    end,
    cpp = function()
      return "g++ -std=c++23 -O2 -Wall " .. q(file) .. " -o " .. bin .. " && " .. bin
    end,
    javascript = function()
      return "node " .. q(file)
    end,
    lua = function()
      return "nvim -l " .. q(file)
    end,
    sh = function()
      return "bash " .. q(file)
    end,
    zsh = function()
      return "zsh " .. q(file)
    end,
  }

  local runner = runners[vim.bo.filetype]
  if not runner then
    return Snacks.notify.warn(("'%s' 파일은 실행 방법이 등록되어 있지 않아요"):format(vim.bo.filetype))
  end

  -- 이전 실행 창은 닫고 새로 실행
  if run_term and run_term:buf_valid() then
    run_term:close()
  end
  run_term = Snacks.terminal.open(runner(), {
    cwd = dir,
    auto_close = false, -- 프로그램이 끝나도 출력이 남아 있게
    win = { position = "bottom", height = 0.35 },
  })
end

vim.keymap.set({ "n", "i" }, "<F5>", run_file, { desc = "Run File" })
vim.keymap.set("n", "<leader>r", run_file, { desc = "Run File" })
