# ADR 0009: Remove Today’s Priorities

- Status: Accepted
- Roadmap: PEEK-291
- Supersedes: the day display provisions of ADR 0004 and ADR 0008

## Decision

Remove the Today’s Priorities popover section and its settings switch. The
context reader treats the former optional top-level `day` as an unknown field,
regardless of its contents. Schema v1 files with that field continue to load
their meeting entries. Writers may omit `day`, and older versions of Peek will
still load the meeting entries.

The context file continues to carry per-meeting prep points, links and
freshness information. The link rules in ADR 0004 and ADR 0008 apply to meeting
links. The calendar export uses its existing v1 contract.
