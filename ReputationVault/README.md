# ReputationVault

**A Decentralized Reputation Management System on Stacks**

ReputationVault is a comprehensive smart contract system that enables users to build and maintain reputation scores across multiple platforms through peer-to-peer evaluations backed by collateral.

## Overview

ReputationVault creates a trustless reputation system where users can rate each other's credibility and reliability. The system uses economic incentives through collateral requirements to ensure honest evaluations while providing verifiable reputation scores that can be integrated across various platforms and services.

## Key Features

### 🏛️ Decentralized Reputation Scoring
- Peer-to-peer reputation evaluation system
- Weighted average scoring algorithm
- Protection against manipulation through collateral requirements

### 💰 Economic Incentives
- Minimum 1 STX collateral required for submitting ratings
- Stake-based system ensures skin in the game
- Collateral tracking for accountability

### ✅ Verification System
- Admin-controlled verification for high-value accounts
- Verification status tracking
- Enhanced trust for verified profiles

### 🔗 Platform Integration
- Cross-platform reputation portability
- Configurable platform weights
- Service-specific reputation modifiers

## Contract Functions

### User Management

#### `create-user-profile()`
Registers a new user in the reputation system with a neutral starting score of 5000/10000.

#### `verify-user-profile(user: principal)`
Admin-only function to verify user profiles for enhanced trust.

### Reputation System

#### `submit-reputation-rating(rated-user, rating, rating-category)`
Submit a reputation rating (1-10) for another user with required collateral.

**Parameters:**
- `rated-user`: Principal of the user being rated
- `rating`: Rating value between 1-10
- `rating-category`: Category description (max 50 characters)

**Requirements:**
- Minimum 1 STX balance for collateral
- Cannot rate yourself
- Cannot rate the same user twice
- Target user must be registered

### Platform Integration

#### `register-platform(platform, platform-manager, weight)`
Admin function to integrate external platforms with custom reputation weights.

## Read-Only Functions

### Data Retrieval

- `get-user-profile(user)`: Retrieve complete user reputation profile
- `get-reputation-rating(rater, rated-user)`: Get specific rating between users
- `get-total-users()`: Get total registered user count
- `is-user-verified(user)`: Check verification status
- `get-reputation-percentage(user)`: Get reputation as 0-100 percentage
- `get-platform-info(platform)`: Get platform integration details

## Data Structures

### User Profile
```clarity
{
    reputation-score: uint,      // Score out of 10000
    rating-count: uint,          // Number of ratings received
    stake-balance: uint,         // Total collateral from ratings
    registration-height: uint,   // Block when registered
    verification-status: bool    // Admin verification status
}
```

### Reputation Rating
```clarity
{
    rating: uint,                // Rating value (1-10)
    stake-amount: uint,          // Collateral amount
    height-recorded: uint,       // Block when recorded
    rating-category: string      // Rating category/type
}
```

## Economic Model

### Collateral Requirements
- **Minimum Stake**: 1 STX required to submit any rating
- **Economic Security**: Collateral ensures raters have economic incentive for honest evaluations
- **Stake Tracking**: All collateral is tracked and attributed to rated users

### Reputation Calculation
- **Starting Score**: New users begin with 5000/10000 (neutral)
- **Weighted Average**: New ratings are incorporated using weighted averages
- **Scale Preservation**: Ratings (1-10) are scaled to maintain 1000-10000 range

## Usage Examples

### Basic User Flow
1. Call `create-user-profile()` to register
2. Other users rate you via `submit-reputation-rating()`
3. Your reputation score updates automatically
4. Check reputation with `get-reputation-percentage()`

### Platform Integration
1. Admin registers platform via `register-platform()`
2. Platform can query user reputations
3. Custom weights applied based on platform needs

## Security Features

- **Self-rating Prevention**: Users cannot rate themselves
- **Duplicate Protection**: Only one rating per evaluator-evaluated pair
- **Collateral Requirements**: Economic stake required for participation
- **Admin Controls**: Verification and platform management restricted to owner
