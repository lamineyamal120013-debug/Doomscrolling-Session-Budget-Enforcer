# Doomscrolling Session Budget Enforcer

Allocates a daily doomscrolling quota and then politely watches you exceed it by 400%.

## Overview

The Doomscrolling Session Budget Enforcer is a smart contract system designed to help users manage their social media consumption habits through blockchain-based tracking and accountability. This system monitors scrolling behavior, enforces daily limits, and provides insights into usage patterns.

## Architecture

This project consists of two interconnected smart contracts:

### 1. Infinite Scroll Singularity Detector
Alerts when you've hit content indistinguishable from the last 50 posts. This contract tracks scrolling patterns and identifies when users are caught in repetitive content loops, signaling when it's time to take a break.

### 2. Bedtime Boundary Negotiation Engine
Mediates repeated treaties between 'one more reel' and 'functional tomorrow'. This contract manages time-based boundaries for social media usage, especially during late-night hours, helping users maintain healthy sleep schedules.

## Features

- **Daily Quota Management**: Set and track daily scrolling limits
- **Pattern Detection**: Identify repetitive content consumption
- **Time-Based Boundaries**: Enforce bedtime restrictions
- **Usage Analytics**: Track and analyze scrolling behavior
- **Smart Notifications**: Receive alerts when approaching or exceeding limits
- **Accountability System**: Transparent, immutable record of usage patterns

## Smart Contract Details

### Infinite Scroll Singularity Detector

**Core Functions:**
- Track individual scroll sessions
- Detect content repetition patterns
- Generate alerts when singularity is reached
- Store historical scroll data

**Key Features:**
- Content similarity detection
- Session tracking
- Alert management
- User statistics

### Bedtime Boundary Negotiation Engine

**Core Functions:**
- Set personalized bedtime boundaries
- Track "one more reel" requests
- Enforce time-based restrictions
- Manage boundary negotiations

**Key Features:**
- Flexible time boundaries
- Negotiation history tracking
- Override mechanisms
- Sleep health metrics

## Technical Stack

- **Language**: Clarity
- **Framework**: Clarinet
- **Blockchain**: Stacks
- **Testing**: Vitest

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Node.js and npm
- Git

### Installation

```bash
# Clone the repository
git clone <repository-url>

# Navigate to project directory
cd Doomscrolling-Session-Budget-Enforcer

# Install dependencies
npm install

# Check contracts
clarinet check
```

### Testing

```bash
# Run all tests
npm test

# Check contract syntax
clarinet check
```

## Usage

### Setting Daily Quotas

Users can set their daily scrolling quota, which the system will monitor and enforce.

### Monitoring Sessions

The system automatically tracks scrolling sessions and detects when users are caught in repetitive content loops.

### Bedtime Boundaries

Configure your ideal bedtime and the system will help enforce healthy sleep habits by limiting late-night scrolling.

## Development

### Contract Structure

```
contracts/
├── infinite-scroll-singularity-detector.clar
└── bedtime-boundary-negotiation-engine.clar
```

### Testing

All contracts include comprehensive test coverage to ensure reliability and security.

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues for bugs and feature requests.

## License

MIT License

## Acknowledgments

Built with Clarinet and the Stacks blockchain ecosystem.

---

*Remember: The best scroll is the one you choose to end.*
