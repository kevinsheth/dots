# Benchmark validity

- Agree on existing save/scene/route, fixed warm-up/duration and stop condition.
  Preserve all save companions; back up before autosave-risk experiments.
- Record effective configuration, game/mod/Proton versions, resolution/caps,
  refresh rate, power source, temperature, background downloads and cache state.
  Change one variable at a time unless a paired test was explicitly approved.
- Classify scene at start/end/checkpoints. Menu, loading, unknown scene, process
  restart, missing telemetry or focus loss invalidates gameplay comparison.
- Record monotonic app frame-time samples; distinguish sampled/aggregated data
  from every-frame logging. Video FPS and refresh rate are not application FPS.
- At least three valid repeats per condition, alternating order. Separate
  stationary, traversal, dialogue and combat; do not extrapolate between them.
- FPS is frame count divided by summed frame times. Report frame-time p95/p99
  and threshold spikes only when coverage supports it. Define 1% low precisely;
  do not derive certified lows from sparse query samples.
- Read clocks/temperatures/pressure at low frequency; missing sensors are
  unknown, not zero. Count new kernel faults between journal cursors; preserve
  boot ID/gaps and permission errors. No dmesg clearing or policy changes.
- Measure capture/query overhead. Screen readback, encoding, logging and remote
  backpressure can confound frame times. Keep private raw logs and failure reason.
- Diagnostic leaks and background work invalidate a run. An observed OOM after
  an orphaned helper consumed memory is not evidence of a game/mod regression.
