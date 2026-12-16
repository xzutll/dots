-- VS Code 스타일 사이드바: Neovim을 켜면 왼쪽에 파일 탐색기(snacks explorer)가 자동으로 열림
--   <leader>e        탐색기 열기/닫기 (LazyVim 기본)
--   <C-h> / <C-l>    탐색기 <-> 편집 창 이동
--   <Del>            탐색기에서 커서 위(또는 <Tab>으로 선택한) 파일 삭제 (확인 후 휴지통으로, `d`와 같음)
-- 편집 창을 모두 닫으면(:q) 탐색기도 같이 닫히고 Neovim이 종료됨
return {
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        sources = {
          explorer = {
            win = {
              list = {
                keys = {
                  ["<Del>"] = "explorer_del",
                },
              },
            },
          },
        },
      },
    },
    init = function()
      local group = vim.api.nvim_create_augroup("user_explorer_sidebar", { clear = true })

      local function explorers()
        return Snacks.picker.get({ source = "explorer" })
      end

      -- 현재 탭에서 탐색기에 속한 창 id 집합
      local function explorer_wins()
        local set = {}
        for _, p in ipairs(explorers()) do
          for _, w in ipairs({ p.layout and p.layout.root, p.list and p.list.win, p.input and p.input.win }) do
            if w and w.win then
              set[w.win] = true
            end
          end
        end
        return set
      end

      -- 탐색기를 빼고 남은 일반(떠있지 않은) 창 개수
      local function other_wins(except)
        local ex, n = explorer_wins(), 0
        for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
          if win ~= except and not ex[win] and vim.api.nvim_win_get_config(win).relative == "" then
            n = n + 1
          end
        end
        return n
      end

      local function close_explorers()
        for _, p in ipairs(explorers()) do
          p:close()
          if p.layout then
            p.layout:close() -- 창을 바로(동기적으로) 닫기
          end
        end
      end

      -- 사이드바 열기 (포커스는 편집 창에 그대로)
      local function open_sidebar()
        if #explorers() > 0 then
          return
        end
        Snacks.explorer({
          cwd = LazyVim.root(),
          focus = false, -- 열 때 포커스를 뺏지 않음
          on_show = function(p)
            p.opts.focus = "list" -- 이후 <C-h>로 들어가면 검색창 말고 파일 목록으로
          end,
        })
      end

      -- 시작할 때 자동으로 열기
      local from_stdin = false
      vim.api.nvim_create_autocmd("StdinReadPre", {
        group = group,
        callback = function()
          from_stdin = true
        end,
      })
      vim.api.nvim_create_autocmd("VimEnter", {
        group = group,
        once = true,
        callback = function()
          if from_stdin or vim.tbl_contains({ "gitcommit", "gitrebase" }, vim.bo.filetype) then
            return
          end
          -- `nvim 폴더` 로 열면 snacks가 이미 탐색기를 열어두므로 open_sidebar가 알아서 건너뜀
          vim.schedule(open_sidebar)
        end,
      })

      -- :q 로 마지막 편집 창을 닫을 때 탐색기를 먼저 닫아서 바로 종료되게.
      -- 저장 안 된 파일이 있어 종료가 막히면(E37) 사이드바를 다시 열어줌
      vim.api.nvim_create_autocmd("QuitPre", {
        group = group,
        callback = function()
          local cur = vim.api.nvim_get_current_win()
          if explorer_wins()[cur] or other_wins(cur) > 0 then
            return
          end
          close_explorers()
          vim.schedule(function()
            if vim.v.exiting == vim.NIL then
              open_sidebar()
            end
          end)
        end,
      })

      -- 그 밖의 방법(<C-w>c 등)으로 편집 창이 다 닫혀 탐색기만 남은 경우
      vim.api.nvim_create_autocmd("WinClosed", {
        group = group,
        callback = function()
          vim.schedule(function()
            if #explorers() == 0 or other_wins() > 0 then
              return
            end
            if #vim.api.nvim_list_tabpages() > 1 then
              close_explorers() -- 탭의 마지막 창들이 닫히면서 탭도 같이 닫힘
              return
            end
            if pcall(vim.cmd.quitall) then
              return
            end
            -- 저장 안 된 파일이 있어서 종료할 수 없음 → 그 파일을 다시 보여줌
            local buf
            for _, b in ipairs(vim.api.nvim_list_bufs()) do
              if vim.bo[b].buflisted and vim.bo[b].modified then
                buf = buf or b
              end
            end
            vim.api.nvim_open_win(buf or vim.api.nvim_create_buf(true, false), true, { split = "right", win = -1 })
            vim.notify("저장하지 않은 파일이 있어요 (:w 저장, :qa! 버리고 종료)", vim.log.levels.WARN)
          end)
        end,
      })
    end,
  },
}
