vim.g.clipboard = "osc52"
vim.g.trouble_lualine = false

local o = vim.o

o.clipboard = ""
o.swapfile = false
o.wrap = true
o.updatetime = 100

-- disable built-in completion
o.complete = ""
