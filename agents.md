# Agents.md - KOReader Plugin Development

## Project Overview
KOReader plugin for searching Anna's Archive. See `plan.md` for architecture details.

## Development Environment

### Nix Shell
```bash
nix develop  # Enter development environment with all tools
```

### Required Tools
- `lua` - Lua 5.1 interpreter (KOReader uses LuaJIT which is 5.1 compatible)
- `luacheck` - Lua linter
- `lua-language-server` - LSP for IDE support

## Project Structure

```
annasarchive.koplugin/
├── _meta.lua              # Plugin metadata
├── main.lua               # Main entry point
├── annasarchive_search.lua # HTTP + parser
├── settings.lua           # Settings management
└── .luarc.json           # Lua LSP configuration
```

## Development Commands

### Linting
```bash
luacheck *.lua
```

### Testing Lua Syntax
```bash
lua -c main.lua
```

### Testing Parser (quick check)
```bash
lua test_parser.lua
```

## Code Conventions

### Lua Style
- Use 4 spaces for indentation (no tabs)
- Max line length: 100 characters
- Use `local` for all variables
- Function naming: `camelCase` for local, `PascalCase` for module exports
- Comment style: `--` for inline, `--[[ ]]` for blocks

### KOReader Patterns
- Always require widgets at top of file
- Use `logger.dbg()` for debug output
- Handle errors with `pcall()` for network operations
- Clean up widgets in `onCloseWidget()`

### Required Headers
```lua
local _ = require("gettext")
local logger = require("logger")
```

## Key Files Reference

### main.lua Template
```lua
local _ = require("gettext")
local logger = require("logger")
local WidgetContainer = require("ui/widget/container/widgetcontainer")
local InputDialog = require("ui/widget/inputdialog")
local Menu = require("ui/widget/menu")
local UIManager = require("ui/uimanager")
local InfoMessage = require("ui/widget/infomessage")

local AnnasArchiveSearch = WidgetContainer:extend{
    name = "annasarchive_search",
}

function AnnasArchiveSearch:init()
    self.ui.menu:registerToMainMenu(self)
end

function AnnasArchiveSearch:addToMainMenu(menu_items)
    menu_items.annasarchive_search = {
        text = _("Anna's Archive Search"),
        sorting_hint = "more_tools",
        callback = function()
            self:showSearchDialog()
        end,
    }
end

function AnnasArchiveSearch:showSearchDialog()
    -- Implementation here
end

return AnnasArchiveSearch
```

### _meta.lua Template
```lua
local _ = require("gettext")
return {
    name = "annasarchive_search",
    fullname = _("Anna's Archive Search"),
    description = _([[Search Anna's Archive for books directly from KOReader.]]),
}
```

## Common KOReader Widgets

| Widget | Use Case | Import Path |
|--------|----------|-------------|
| `InputDialog` | Text input | `ui/widget/inputdialog` |
| `Menu` | Scrollable lists | `ui/widget/menu` |
| `InfoMessage` | Notifications | `ui/widget/infomessage` |
| `ConfirmBox` | Yes/No dialogs | `ui/widget/confirmbox` |
| `TextWidget` | Display text | `ui/widget/textwidget` |
| `LineWidget` | Visual separators | `ui/widget/linewidget` |

## Testing on Device

### Installation
1. Copy `annasarchive.koplugin/` to `/mnt/us/koreader/plugins/` (Kindle)
2. Or to `/adds/koreader/plugins/` (Kobo)
3. Restart KOReader

### Debug Output
Check logs at:
- Kindle: `/mnt/us/koreader/crash.log`
- Kobo: `/adds/koreader/crash.log`

Enable debug mode in KOReader: `Settings → Developer options → Debug mode`

## HTML Parsing Notes

### Safe Pattern Matching
Lua patterns are not regex! Key differences:
- `%` escapes special characters (not `\`)
- `.-` is non-greedy match (like `.*?`)
- Use `%%` to match literal `%`

### Example Patterns
```lua
-- Extract text between tags (non-greedy)
local text = html:match('<tag>(.-)</tag>')

-- Match with class attributes
local div = html:match('<div class="class%-name">(.-)</div>')

-- Handle optional attributes
local link = html:match('<a[^>]*href="([^"]+)"[^>]*>')
```

## HTTP Request Pattern

```lua
local http = require("socket.http")
local ltn12 = require("ltn12")

function fetchSearchResults(query, callback)
    local url = "https://annas-archive.gl/search?q=" .. urlEncode(query)
    local response = {}
    
    local result, code = http.request{
        url = url,
        method = "GET",
        sink = ltn12.sink.table(response),
        timeout = 15,
    }
    
    if result and code == 200 then
        callback(table.concat(response))
    else
        callback(nil, "HTTP error: " .. tostring(code))
    end
end
```

## Error Handling Pattern

```lua
local ok, result = pcall(function()
    return performNetworkRequest()
end)

if not ok then
    logger.err("Network error:", result)
    UIManager:show(InfoMessage:new{
        text = _("Network error. Please check your connection."),
        timeout = 3,
    })
    return
end
```

## Git Workflow

1. Create feature branch: `git checkout -b feature/description`
2. Make changes following conventions
3. Test with `luacheck`
4. Commit with descriptive messages
5. Push and create PR

## Resources

- [KOReader Developer Docs](https://koreader.rocks/doc/)
- [KOReader GitHub](https://github.com/koreader/koreader)
- [Lua 5.1 Reference](https://www.lua.org/manual/5.1/)
- [LuaSocket Docs](http://w3.impa.br/~diego/software/luasocket/http.html)
