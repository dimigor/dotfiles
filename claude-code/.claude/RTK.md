# Command output

Prefix shell commands with `rtk` to get condensed output that saves tokens:
`rtk grep`, `rtk read <file>` (instead of cat), `rtk git`, `rtk ls`, `rtk find`,
`rtk pytest`, `rtk curl`. Write the `rtk` prefix yourself: no hook adds it.

Condensed output keeps every signal and drops costly noise. Treat it as the
complete result, and batch related commands into one call to avoid extra
turns. Truncated results state their recovery path in their own output.
Re-run a command as `rtk bypass <cmd>` only when its result is unusable:
empty when output was clearly expected, contradicting its exit code, or
garbled.
