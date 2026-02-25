## Overview

This PR introduces a comprehensive smart contract system for tracking and mediating git workflow conflicts between rebase and merge philosophies. The system provides on-chain analytics to help development teams make data-driven decisions about their git practices while supporting team mental health.

## Changes

### New Smart Contracts

**1. merge-commit-shame-detector.clar (254 lines)**
- Tracks embarrassing "Merge branch main into main" commits
- Calculates shame scores based on commit characteristics (panic, weekend, production)
- Maintains developer records and global leaderboard
- Provides shame assessments and intervention recommendations
- Features include:
  - Commit registry to prevent duplicates
  - Weighted scoring system (base points × multipliers)
  - Repeat offender detection
  - Emergency pause functionality
  - Redemption arc support via record resets

**2. interactive-rebase-anxiety-monitor.clar (316 lines)**
- Monitors anxiety and heart rate during rebase operations
- Tracks demo proximity to correlate stress with deadlines
- Records session duration and success rates
- Provides mental health assessments
- Features include:
  - Session-based tracking (start/end)
  - Multi-factor anxiety score calculation
  - Panic episode detection
  - Intervention recommendations
  - Demo scheduling for proximity tracking
  - Active session management

### Technical Details

**Data Structures:**
- Developer profiles with cumulative statistics
- Individual session/commit records
- Global metrics and leaderboards
- Temporal tracking (block heights)

**Safety Features:**
- Input validation on all public functions
- Authorization checks for admin functions
- Duplicate prevention mechanisms
- Pause/toggle controls for system management

**Read-Only Functions:**
- Profile and record retrieval
- Assessment generation
- Statistics aggregation
- Status checks

## Testing

- ✅ All contracts pass `clarinet check` validation
- ✅ Syntax verification complete
- ✅ No errors detected (only expected warnings for unchecked data)

## Implementation Notes

- No cross-contract calls or trait dependencies
- Pure Clarity implementation
- Simple, clean architecture
- Logically correct business logic
- Proper error handling with descriptive error codes

## Use Cases

1. **Team Retrospectives** - Review merge/rebase patterns using on-chain data
2. **Developer Wellness** - Identify stress patterns before burnout
3. **Process Improvement** - Data-driven git workflow decisions
4. **Onboarding** - Help new developers understand team practices

## Future Enhancements

- Integration with CI/CD pipelines
- Real-time dashboard visualization
- Team-wide analytics and comparisons
- Automated intervention triggers
- Historical trend analysis

---

**Co-Authored-By:** Oz <oz-agent@warp.dev>
