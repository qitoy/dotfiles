let
  user = {
    name = "qitoy";
    email = "itmkan@icloud.com";
  };
in
{
  programs.git = {
    enable = true;
    settings = {
      inherit user;
    };
    ignores = [
      "*.DS_Store"
      "*.swp"
      "*.netrwhist"
      "*.out"
      "*.gch"
      "result"
      "result-*"
      ".direnv"
    ];
  };

  programs.gh = {
    enable = true;
    settings = {
      git_protocol = "ssh";
    };
  };
}
