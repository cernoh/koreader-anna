{
  description = "KOReader Anna's Archive Search Plugin Development Environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        
        # Lua 5.1 for KOReader compatibility (KOReader uses LuaJIT which is 5.1 compatible)
        luaPackage = pkgs.lua51Packages;
      in
      {
        devShells.default = pkgs.mkShell {
          name = "koreader-annasarchive-dev";
          
          buildInputs = with pkgs; [
            # Lua 5.1 interpreter
            lua5_1
            
            # Lua package manager for dependencies
            luaPackage.luarocks
            
            # Linter
            luaPackages.luacheck
            
            # Language server for IDE support
            lua-language-server
            
            # Additional useful tools
            jq          # JSON processing
            curl        # HTTP requests for testing
            gnumake     # For build scripts
            
            # Git tools
            git
            git-lfs
          ];

          shellHook = ''
            echo "========================================="
            echo "KOReader Plugin Development Environment"
            echo "Anna's Archive Search Plugin"
            echo "========================================="
            echo ""
            echo "Available commands:"
            echo "  luacheck *.lua     - Lint Lua files"
            echo "  lua -c file.lua    - Check Lua syntax"
            echo "  lua file.lua       - Run Lua script"
            echo ""
            echo "Lua version: $(lua -v 2>&1)"
            echo "Working directory: $(pwd)"
            echo ""
            
            # Create .luarc.json for Lua LSP if it doesn't exist
            if [ ! -f .luarc.json ]; then
              cat > .luarc.json << 'EOF'
{
  "workspace": {
    "library": [
      "./koreader/frontend"
    ],
    "ignoreDir": [
      ".git",
      ".direnv",
      "result"
    ]
  },
  "diagnostics": {
    "globals": [
      "G_reader_settings",
      "G_named_settings"
    ]
  },
  "runtime": {
    "version": "Lua 5.1"
  }
}
EOF
              echo "Created .luarc.json for Lua LSP configuration"
            fi
            
            # Create a basic .luacheckrc if it doesn't exist
            if [ ! -f .luacheckrc ]; then
              cat > .luacheckrc << 'EOF'
-- Luacheck configuration for KOReader plugin
-- Reference: https://luacheck.readthedocs.io/en/stable/config.html

globals = {
    -- KOReader global objects
    "G_reader_settings",
    "G_named_settings",
    "logger",
    "_",
    -- LuaSocket globals
    "socket",
    "ssl",
    "ltn12",
}

-- Allow unused arguments (common in KOReader callbacks)
unused_args = false

-- Maximum line length
max_line_length = 100

-- Maximum cyclomatic complexity
max_cyclomatic_complexity = 15

-- Ignore some common KOReader patterns
ignore = {
    "212", -- Unused argument
    "631", -- Line is too long
}

-- Files to exclude from checking
exclude_files = {
    "koreader/**",
    ".direnv/**",
    "result/**",
}
EOF
              echo "Created .luacheckrc for luacheck configuration"
            fi
            
            echo ""
            echo "Setup complete! Happy coding!"
            echo ""
          '';

          # Set environment variables
          LUAROCKS_CONFIG = "${pkgs.writeText "luarocks-config.lua" ''
            rocks_trees = {
              { name = "user", root = home .. "/.luarocks" };
              { name = "system", root = "${luaPackage.lua}/lib/luarocks" };
            }
          ''}";
        };

        # Package output for building/testing
        packages.default = pkgs.stdenvNoCC.mkDerivation {
          name = "annasarchive-koplugin";
          src = ./.;
          
          installPhase = ''
            mkdir -p $out/share/koreader/plugins/annasarchive.koplugin
            cp -r *.lua $out/share/koreader/plugins/annasarchive.koplugin/
          '';
          
          doCheck = true;
          checkPhase = ''
            ${pkgs.luaPackages.luacheck}/bin/luacheck *.lua
          '';
        };
      });
}