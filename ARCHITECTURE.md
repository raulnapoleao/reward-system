# Architecture Documentation - Daily Reward System

## System Overview

The Daily Reward system implements a client-server communication pattern using ExtendedOpcodes for real-time data synchronization. The architecture follows a modular design with clear separation between client UI, business logic, and server data management.

## Component Architecture

### Client Module Structure

```
game_dailyreward/
├── dailyreward.lua          # Core module logic
│   ├── ExtendedOpcode handlers (200, 201, 202, 203)
│   ├── Data parsing functions
│   ├── State management
│   ├── UI update logic
│   └── Validation functions
├── dailyreward.otui         # UI definitions
│   ├── DailyRewardWindow (LiveMainWindow)
│   ├── Reward panels (7 days)
│   └── Collection interface
└── dailyreward.otmod        # Module metadata
```

### Server Module Structure

```
daily_reward_system.lua      # Reward data definitions
dailyreward.lua              # ExtendedOpcode handlers
creaturescripts.xml          # Event registration
```

## Data Flow

1. User clicks Reward button
2. Client sends ExtendedOpcode 200 "requestOpen@"
3. Server validates Protection Zone
4. Server responds with "open@" or "denied@message@"
5. Client requests data via ExtendedOpcode 200 "requestData@"
6. Server sends ExtendedOpcode 202 (state) and 203 (rewards)
7. Client parses and displays interface
8. User selects reward
9. Client validates sequence locally
10. Client sends ExtendedOpcode 201 "collect@DAY@STREAK@"
11. Server validates and processes collection
12. Server responds with updated state
13. Client updates UI

## Protocol Design

### ExtendedOpcode 200: Window Management

**Request Types**:
- `"requestOpen@"` - Initial access request
- `"requestData@"` - Data refresh request

**Response Types**:
- `"open@"` - Access granted
- `"denied@message@"` - Access denied
- `"close@"` - Close window

### ExtendedOpcode 201: Collection

**Request Format**: `"collect@DAY@STREAK@"`

**Response Formats**:
- Success: `"success@DAY@STREAK@RESET@"`
- Error: `"error@message@"`
- Invalid: `"invalid@message@"`

### ExtendedOpcode 202: State Data

**Format**: `"data@CURRENTDAY@STREAK@COLLECTEDTODAY@COLLECTIONSTATE@"`

**Parsing**:
- Split by "@" delimiter
- Parse numeric values
- Decode bitmask for collection state

### ExtendedOpcode 203: Reward List

**Format**: `"rewards@1:ITEMID:COUNT:NAME@2:ITEMID:COUNT:NAME@..."`

**Parsing**:
- Split by "@" for days
- Split by ":" for day data
- Parse item ID, count, and name

## State Management

### Client State

- Current day (1-7)
- Streak counter
- Collection state (bitmask)
- Collected today flag
- Reward definitions (7 items)

### Server State

- Player storage values
- Database records
- Protection Zone status
- Collection history

## Validation Logic

### Sequential Validation

Both client and server validate that rewards are collected in sequence:

```lua
-- Client-side validation
if dayRequested > currentDay + 1 then
    -- Invalid: skipping days
end

-- Server-side validation
if dayRequested != expectedDay then
    -- Invalid sequence
end
```

### Streak Calculation

Streak increments with each consecutive day. Resets when day 7 is collected.

### Bitmask Operations

Collection state uses bitwise operations:

```lua
-- Check if day collected
local bitValue = bit32.rshift(collectionState, day - 1)
local collected = (bit32.band(bitValue, 1) == 1)

-- Set day as collected
collectionState = bit32.bor(collectionState, bit32.lshift(1, day - 1))
```

## Error Handling

- Network errors: Retry mechanism
- Validation errors: User notification
- State inconsistencies: Server reconciliation
- UI errors: Graceful degradation

## Performance Considerations

- Client-side validation reduces server load
- Bitmask encoding minimizes data transfer
- Cached state reduces redundant requests
- Efficient UI updates prevent unnecessary redraws

## Extension Points

- Additional reward types can be configured
- Cycle length can be modified
- Validation rules can be customized
- UI themes can be adjusted via OTUI styles
