local phrases = {
  "Welcome, Elijah",
}

local fonts = {
  "roman",
  "doh",
  "basic",
  "fender",
  "hollywood",
  "poison",
  "isometric1",
  "chunky",
  "mirror",
  "block",
  "univers",
  "banner3-d",
  "script",
  "nancyj-underlined",
  "kban",
  "whimsy",
  "ticks",
  "goofy",
  "speed",
  "dotmatrix",
  "acrobatic",
  "larry3d",
  "broadway",
  "tinker-toy",
}

math.randomseed(os.time())
local phrase = phrases[math.random(#phrases)]
local font = fonts[math.random(#fonts)]

return {
  "folke/snacks.nvim",
  opts = {
    dashboard = {
      preset = {
        ---@diagnostic disable-next-line: undefined-global
        header = vim.fn.system({ "figlet", "-w", tostring(math.floor(vim.o.columns * 0.8)), "-f", font, phrase }),
      },
    },
  },
}
