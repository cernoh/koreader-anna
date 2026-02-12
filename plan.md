# Anna's Archive Search Plugin for KOReader

A KOReader plugin that searches Anna's Archive and displays the top 10 results with title, author, publisher, and file size.

## Overview

This plugin allows KOReader users to search Anna's Archive (annas-archive.gl) directly from their e-reader device. It fetches search results via HTTPS, parses the HTML response, and displays book information in a scrollable, e-ink friendly interface.

## Features

- Search Anna's Archive by keyword
- Display top 10 results
- Show: Title, Author, Publisher, File Size
- Navigate results with touch or physical buttons
- Search history (last 5 searches)
- Error handling for network issues

## Architecture

### File Structure

```
annasarchive.koplugin/
├── _meta.lua              # Plugin metadata for KOReader
├── main.lua               # Main plugin entry point and UI
├── annasarchive_search.lua # HTTP client and HTML parser
└── settings.lua           # Settings management
```

### Components

#### 1. HTTP Client (`annasarchive_search.lua`)
- Uses `socket.http` (built into KOReader)
- HTTPS support via `ssl.https`
- Timeout: 15 seconds
- Error handling for network failures

#### 2. HTML Parser (`annasarchive_search.lua`)
Lightweight pattern-based parser (no external libraries):
- Extracts book entries from `<div class="flex pt-3 pb-3...">` containers
- Parses title from `<a class="...font-semibold text-lg...">`
- Extracts author from icon pattern `[mdi--user-edit]`
- Extracts publisher from icon pattern `[mdi--company]`
- Extracts file size from metadata pattern `· [SIZE] ·`

#### 3. UI Layer (`main.lua`)
- **SearchDialog**: Input field using `InputDialog`
- **ResultsMenu**: Scrollable list using KOReader's `Menu` widget
  - Truncated titles for e-ink displays
  - Touch and key navigation
  - Shows: `Title - Author (Publisher) - Size`
- **LoadingSpinner**: `InfoMessage` during network requests
- **ErrorDialog**: Network/parse error display

#### 4. Settings (`settings.lua`)
- LuaSettings for persisting:
  - Recent searches (max 5)
  - Default search options
  - Cache of last results

## Data Flow

```
User Input
    ↓
SearchDialog → Encode URL
    ↓
HTTP GET → annas-archive.gl/search?q=QUERY&page=1
    ↓
HTML Parser → Extract up to 10 books
    ↓
ResultsMenu → Display scrollable list
    ↓
User Selection → Show details menu
```

## Technical Specifications

### HTML Parsing Patterns

Based on Anna's Archive HTML structure:

```lua
-- Book entry container pattern
entry_pattern = '<div class="flex pt%-3 pb%-3[^"]*"[^>]*>(.-)</div>%s*</div>%s*</div>'

-- Title extraction
title_pattern = '<a[^>]*class="[^"]*font%-semibold[^"]*text%-lg[^"]*"[^>]*href="/md5/[^"]*"[^>]*>(.-)</a>'

-- Author extraction  
author_pattern = 'icon%-%[mdi%-%-user%-edit%][^<]*</span>%s*([^<]+)'

-- Publisher extraction
publisher_pattern = 'icon%-%[mdi%-%-company%][^<]*</span>%s*([^<]+)'

-- File size extraction (from metadata line)
size_pattern = '·%s*(%d+%.?%d*%s*[KMGT]B)%s*·'
```

### Memory Management
- Clear HTML string after parsing
- Limit results to 10 items
- Use local variables to minimize global state
- Cache parsed results only for current session

### Error Handling
- Network timeout → Retry dialog
- HTTP errors (4xx/5xx) → Display error message
- Parse failures → "No results found"
- Empty results → Informative message

## Menu Integration

**Location**: Main Menu → Tools → Anna's Archive Search

**Alternative access**: Configurable gesture (optional)

## UI Mockup

### Search Dialog
```
┌─────────────────────────┐
│  Anna's Archive Search  │
├─────────────────────────┤
│                         │
│  Search: [crime        ]│
│                         │
│  [Cancel]          [OK] │
└─────────────────────────┘
```

### Results Menu
```
┌─────────────────────────┐
│  Search Results (10)    │
├─────────────────────────┤
│ ▶ Crime and Punishment  │
│   - Dostoevsky (Penguin)│
│   2.4 MB                │
│                         │
│   The Crime Book        │
│   - DK (DK Publishing)  │
│   45.2 MB               │
│                         │
│   ...                   │
└─────────────────────────┘
```

### Book Details (on selection)
```
┌─────────────────────────┐
│  Crime and Punishment   │
├─────────────────────────┤
│  Author: Dostoevsky     │
│  Publisher: Penguin     │
│  Size: 2.4 MB           │
│                         │
│  [Open in Browser]      │
│  [Copy Link]            │
│  [Back]                 │
└─────────────────────────┘
```

## Implementation Phases

### Phase 1: Core Functionality
- [ ] Create plugin structure (_meta.lua, main.lua)
- [ ] Implement HTTP client with socket.http
- [ ] Create HTML parser for book extraction
- [ ] Build search dialog UI
- [ ] Display results in basic menu

### Phase 2: Polish
- [ ] Add search history
- [ ] Implement settings persistence
- [ ] Add loading indicators
- [ ] Error handling and retry logic
- [ ] Truncate long titles for display

### Phase 3: Enhancements
- [ ] Book details view
- [ ] Open in browser option
- [ ] Copy link to clipboard
- [ ] Gesture configuration
- [ ] Proxy support (if needed)

## Dependencies

**Built into KOReader:**
- `socket.http` - HTTP requests
- `ssl.https` - HTTPS support
- `ui/widget/*` - UI components
- `luasettings` - Settings storage

**No external dependencies required**

## Testing Strategy

1. **Unit tests**: Parse sample HTML fragments
2. **Integration tests**: Live search queries
3. **Device tests**: Test on actual Kindle/Kobo hardware
4. **Error tests**: Network failures, timeouts, invalid HTML

## Limitations

- Only shows first page (10 results)
- No cover images (text-only for e-ink)
- Requires internet connection
- Anna's Archive availability dependent
- HTML parsing may break if site structure changes

## Future Ideas

- Multi-page result browsing
- Filter by format (EPUB, PDF, etc.)
- Sort options (relevance, size, year)
- Download integration
- OPDS catalog integration
