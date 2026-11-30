{
    config,
    lib,
    pkgs,
    ...
}:
with lib;
let cfg = config.features.cli.claude-code;
in {
    options.features.cli.claude-code.enable = mkEnableOption "Enable Claude Code";

    config = mkIf cfg.enable {
        home.packages = with pkgs; [lightpanda];

        programs.claude-code = {
            enable = true;
            package = pkgs.claude-code;
            mcpServers.lightpanda = {
                command = getExe pkgs.lightpanda;
                args = ["mcp"];
                env.LIGHTPANDA_DISABLE_TELEMETRY = "true";
            };
        };
    };
}
