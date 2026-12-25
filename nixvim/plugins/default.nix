{ myLib, ... }:
{
  plugins = myLib.mkEnableList [
    # TODO: re-enable once it builds again
    # "cord"
    "crates"
    "fidget"
    "gitsigns"
    "helpview"
    "hex"
    "modicator"
    "nvim-autopairs"
    "rainbow-delimiters"
    "todo-comments"
    "web-devicons"
  ];
}
