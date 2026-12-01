{
  inputs,
  config,
  lib,
  ...
}:
{
  imports = [
    inputs.hex.homeManagerModules.hex
  ];

  config = lib.mkIf config.programs.hex.enable {
    programs.hex = {
      autostart = true;

      shortcut = "F9";

      language = "en";
      installModel = true;
      model = "parakeet_unified_en";

      settings = {
        shortcut_mode = "toggle";
        history_retention = "day";

        "labs.filler_words" = true;
        "labs.smart_spacing" = true;
        "labs.spoken_formatting" = true;
        "labs.spoken_symbols" = true;

        "labs.unload_idle" = true;
        "labs.unload_idle_minutes" = 5;
      };
    };
  };
}
