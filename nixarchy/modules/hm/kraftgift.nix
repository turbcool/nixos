{
  config,
  lib,
  pkgs,
  ...
}:

let
  servers = {
    kraftgift = {
      endpoint = "designer-mcp";
      secret = "kraftgift-mcp";
    };
    kraftgift_cms = {
      endpoint = "cms-mcp";
      secret = "kraftgift-cms-mcp";
    };
  };
  codexServers = lib.mapAttrs (name: server: {
    url = "https://api.kraftgift.ru/${server.endpoint}";
    http_headers_helper = pkgs.writeShellScript "${name}-headers" ''
      exec ${lib.getExe pkgs.jq} -n --rawfile key "${config.age.secrets.${server.secret}.path}" \
        '{Authorization: ("Bearer " + ($key | rtrimstr("\n")))}'
    '';
  }) servers;
  python = pkgs.python3.withPackages (ps: [ ps.tomlkit ]);
in
{
  age.secrets = lib.mapAttrs' (
    _: server:
    lib.nameValuePair server.secret {
      file = ../../../common/secrets + "/${server.secret}.age";
      mode = "0400";
    }
  ) servers;

  # Codex also writes its own settings, including project trust, to this file.
  home.activation.kraftgift = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${python}/bin/python - <<'PY'
    from pathlib import Path
    import tempfile
    import tomlkit

    path = Path.home() / ".codex/config.toml"
    doc = tomlkit.parse(path.read_text() if path.exists() else "")
    servers = doc.setdefault("mcp_servers", tomlkit.table(is_super_table=True))
    for name, options in ${builtins.toJSON codexServers}.items():
        servers.setdefault(name, tomlkit.table()).update(options)
    text = tomlkit.dumps(doc)
    if not path.exists() or path.read_text() != text:
        path.parent.mkdir(mode=0o700, exist_ok=True)
        with tempfile.NamedTemporaryFile(mode="w", dir=path.parent, delete=False) as out:
            out.write(text)
        Path(out.name).replace(path)
    PY
  '';
}
