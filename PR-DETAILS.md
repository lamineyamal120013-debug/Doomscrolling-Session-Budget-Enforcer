## Overview

This pull request introduces a comprehensive smart contract system for managing social media consumption habits through blockchain-based tracking and accountability.

## Contracts Implemented

### 1. Infinite Scroll Singularity Detector (`infinite-scroll-singularity-detector.clar`)

**Purpose:** Tracks scrolling patterns and identifies when users are caught in repetitive content loops.

**Key Features:**
- **Session Management:** Start, track, and end scrolling sessions with complete state management
- **Content Fingerprinting:** Records and analyzes content IDs to detect viewing patterns
- **Similarity Detection:** Calculates content similarity scores to identify repetitive viewing
- **Singularity Alerts:** Triggers warnings when repetitive content threshold (40+ items) is reached
- **User Statistics:** Maintains comprehensive metrics including total sessions, scroll counts, and singularity events
- **Alert System:** Creates and tracks alerts that can be acknowledged by users

**Public Functions:**
- `start-session` - Initiates a new scrolling session
- `record-scroll` - Records individual scroll events with content tracking
- `track-content-similarity` - Analyzes content similarity and triggers singularity detection
- `end-session` - Concludes active session and updates statistics
- `acknowledge-alert` - Allows users to acknowledge singularity warnings
- `toggle-global-alerts` - Owner-only function to enable/disable alert system

**Read-Only Functions:**
- `get-user-session` - Retrieves current session information
- `get-user-statistics` - Returns comprehensive user metrics
- `get-session-content` - Fetches content tracking data for specific session
- `get-singularity-alert` - Retrieves specific alert details
- `get-global-stats` - Returns system-wide statistics
- `get-content-fingerprint` - Gets fingerprint data for content ID
- `is-singularity-detected` - Checks if singularity has been reached for user

**Lines of Code:** 313 lines

---

### 2. Bedtime Boundary Negotiation Engine (`bedtime-boundary-negotiation-engine.clar`)

**Purpose:** Manages time-based boundaries for social media usage, especially during late-night hours, helping users maintain healthy sleep schedules.

**Key Features:**
- **Customizable Boundaries:** Set personalized bedtime and wake hours with strict mode option
- **Negotiation System:** Request time extensions with diminishing returns (75% → 50% → 25%)
- **Daily Quotas:** Maximum 5 negotiations per night (3 in strict mode)
- **Sleep Health Tracking:** Records compliance, streaks, and long-term patterns
- **Smart Denial:** Automatically denies excessive negotiations to protect sleep
- **User Settings:** Configurable notifications, warnings, and grace periods

**Public Functions:**
- `set-boundary` - Establishes bedtime and wake hour boundaries
- `negotiate-extension` - Request additional time with reason and approval logic
- `update-boundary` - Modify existing boundary times
- `toggle-boundary` - Enable/disable boundary enforcement
- `record-sleep-compliance` - Log whether boundaries were respected
- `update-settings` - Configure notification and warning preferences
- `toggle-strict-mode` - Enable/disable strict enforcement mode
- `toggle-system` - Owner-only system enable/disable

**Read-Only Functions:**
- `get-user-boundary` - Retrieves boundary configuration
- `get-daily-negotiations` - Returns negotiation history for specific day
- `get-negotiation-record` - Gets details of specific negotiation
- `get-sleep-metrics` - Returns comprehensive sleep health data
- `get-user-settings` - Retrieves user preference configuration
- `get-system-status` - Returns global system statistics
- `is-currently-bedtime` - Checks if current time is within bedtime hours
- `get-remaining-negotiations` - Returns available negotiations for the day

**Lines of Code:** 360 lines

---

## Technical Implementation

### Data Structures

Both contracts utilize:
- **Maps** for user-specific data storage
- **Data Variables** for global state management
- **Tuples** for complex data structures
- **Principal-based** access control

### Error Handling

Comprehensive error codes for:
- Permission violations
- Invalid parameters
- Session state conflicts
- Not found errors
- Quota violations

### Security

- Proper use of `tx-sender` for authentication
- Owner-only administrative functions
- Input validation on all public functions
- Safe unwrapping with error propagation

## Testing

Both contracts include TypeScript test scaffolding created via Clarinet CLI.

## Configuration

Updated `Clarinet.toml` with both contract definitions and proper settings for:
- Devnet deployment
- Contract paths
- Clarity version compatibility

## Benefits

1. **Accountability:** Immutable, transparent record of usage patterns
2. **Behavioral Insights:** Data-driven understanding of consumption habits
3. **Flexible Enforcement:** Configurable boundaries with negotiation options
4. **Health Focus:** Sleep-first design with diminishing returns on negotiations
5. **User Empowerment:** Complete control over boundaries and settings

## Future Enhancements

- Token-based incentive system for compliance
- Social accountability features
- Integration with productivity metrics
- Advanced ML-based pattern detection

## Deployment Notes

- Contracts are syntactically valid and pass `clarinet check`
- No cross-contract dependencies
- Ready for devnet/testnet deployment
- Gas-optimized data structures

---

**Total Lines of Smart Contract Code:** 673 lines across 2 contracts
