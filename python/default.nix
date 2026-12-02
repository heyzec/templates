{
  python = {
    path = ./basic;
    description = "Python dev shell with packages from nixpkgs, no package manager";
  };
  python-poetry = {
    path = ./poetry;
    description = "Python dev shell using Poetry imperatively";
  };
  python-uv2nix = {
    path = ./uv2nix;
    description = "Python dev shell using uv2nix declaratively";
  };

  python-telegram-bot = {
    path = ./examples/python-telegram-bot;
    description = "Telegram bot using python-telegram-bot";
    welcomeText = ''
      Run `python main.py` to see the bot in action!
      Remember to fill up populate .env first!
    '';
  };
}
