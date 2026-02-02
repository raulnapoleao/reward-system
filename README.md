# Daily Reward System - Client-Server Integration

A comprehensive daily reward system implementation for an Open Tibia Server client, featuring sequential reward collection, streak tracking, and real-time server synchronization via ExtendedOpcodes.

## Overview

This project implements a fully functional daily reward system that allows players to collect rewards on consecutive days, track their streak progress, and view reward history. The system uses ExtendedOpcodes for efficient client-server communication and integrates seamlessly with the existing game interface.

## Technical Implementation

### Client-Side (Lua/OTClient)

- **Language**: Lua
- **Framework**: OTClient (Open Tibia Client)
- **Communication Protocol**: ExtendedOpcodes (200, 201, 202, 203)
- **UI Framework**: OTUI (Open Tibia UI)

### Server-Side (Lua/OTServ)

- **Language**: Lua
- **Server**: Open Tibia Server
- **Event System**: CreatureScripts ExtendedOpcode handlers
- **Data Storage**: Player Storage Values and Database

## Architecture

### Client Components

```
modules/game_dailyreward/
├── dailyreward.lua          # Main module logic, ExtendedOpcode handlers
├── dailyreward.otui         # UI definitions and layout
└── dailyreward.otmod        # Module configuration
```

### Server Components

```
data/
├── lib/daily_reward_system.lua              # Reward definitions and data structure
└── creaturescripts/scripts/dailyreward.lua   # ExtendedOpcode handlers
```

## Key Features

- Sequential reward collection system (7-day cycle)
- Streak tracking and validation
- Real-time synchronization between client and server
- Protection Zone requirement enforcement
- Reward history tracking
- Dynamic UI updates based on server state
- Error handling and user feedback system

## Communication Protocol

### ExtendedOpcode 200: Window Management

**Client → Server**: 
- `"requestOpen@"` - Request window access
- `"requestData@"` - Request initial data

**Server → Client**:
- `"open@"` - Access granted
- `"denied@message@"` - Access denied with reason
- `"close@"` - Close window

### ExtendedOpcode 201: Reward Collection

**Client → Server**: `"collect@DAY@STREAK@"`

**Server → Client**:
- `"success@DAY@STREAK@RESET@"` - Collection successful
- `"error@message@"` - Collection error
- `"invalid@message@"` - Invalid sequence attempt

### ExtendedOpcode 202: Initial Data

**Server → Client**: `"data@CURRENTDAY@STREAK@COLLECTEDTODAY@COLLECTIONSTATE@"`

Format:
- `CURRENTDAY`: Current day (1-7)
- `STREAK`: Consecutive days collected
- `COLLECTEDTODAY`: 1 if collected today, 0 otherwise
- `COLLECTIONSTATE`: Bitmask indicating collected days

### ExtendedOpcode 203: Reward List

**Server → Client**: `"rewards@1:ITEMID:COUNT:NAME@2:ITEMID:COUNT:NAME@..."`

Format:
- Each day: `DAY:ITEMID:COUNT:NAME`
- Separated by `@` delimiter

## Implementation Details

### Client-Side Data Management

The client maintains reward state and validates collection sequences:

```lua
function parseRewardData(buffer)
    -- Parses server response into structured data
    -- Updates UI state and reward display
    -- Handles bitmask decoding for collection state
end
```

### Server-Side Validation

The server enforces business rules:

- Protection Zone requirement
- Sequential collection validation
- Streak calculation and reset logic
- Reward application and storage updates

### UI State Management

The interface dynamically updates based on:

- Current day and streak information
- Collection state (which days collected)
- Reward availability
- Error conditions

## UI Integration

The daily reward button is integrated into the inventory panel as a text-based button, following the existing UI pattern used by other game modules.

**Location**: `data/styles/40-inventory.otui`

## Technical Skills Demonstrated

- **Protocol Design**: Custom ExtendedOpcode communication protocol with multiple message types
- **State Management**: Complex state synchronization between client and server
- **Data Parsing**: String-based protocol parsing with bitmask operations
- **UI Development**: Dynamic UI updates and state-driven rendering
- **Business Logic**: Sequential validation and streak tracking algorithms
- **Error Handling**: Comprehensive error management and user feedback
- **Security**: Server-side validation and protection zone enforcement

## File Structure

```
Client:
modules/game_dailyreward/dailyreward.lua
modules/game_dailyreward/dailyreward.otui
modules/game_dailyreward/dailyreward.otmod
data/styles/40-inventory.otui (button integration)

Server:
data/lib/daily_reward_system.lua
data/creaturescripts/scripts/dailyreward.lua
data/creaturescripts/creaturescripts.xml
```

## Data Flow

1. User clicks Reward button in inventory
2. Client sends ExtendedOpcode 200 "requestOpen@"
3. Server validates Protection Zone and responds
4. Client requests initial data via ExtendedOpcode 200 "requestData@"
5. Server sends ExtendedOpcode 202 (current state) and 203 (reward list)
6. Client parses and displays reward interface
7. User selects reward to collect
8. Client validates sequence locally and sends ExtendedOpcode 201
9. Server validates and applies reward
10. Server responds with updated state
11. Client updates UI accordingly

## Validation Logic

### Sequential Collection

Rewards must be collected in order (day 1, then 2, then 3, etc.). The system prevents skipping days and validates the sequence both client-side and server-side.

### Streak Tracking

The streak counter increments with each consecutive day collected. It resets to 0 when day 7 is collected, starting a new cycle.

### Collection State

A bitmask tracks which days have been collected:
- Bit 0 = Day 1 collected
- Bit 1 = Day 2 collected
- Bit 2 = Day 3 collected
- And so on...

## Error Handling

The system handles various error conditions:

- Not in Protection Zone
- Already collected today
- Invalid sequence (skipping days)
- Server-side validation failures
- Network communication errors

## Dependencies

- OTClient framework
- Open Tibia Server
- ExtendedOpcode support enabled
- Game inventory module (for button integration)
- Protection Zone system (server-side)

## Testing

The implementation includes comprehensive logging for debugging:
- ExtendedOpcode registration and communication
- State synchronization tracking
- Validation logic execution
- Error condition handling
- UI update triggers

## Notes

- Compatible with Open Tibia Server protocol
- Uses ExtendedOpcodes for efficient data transfer
- Follows existing client module patterns
- Integrates with existing UI systems
- Server-side validation ensures data integrity
