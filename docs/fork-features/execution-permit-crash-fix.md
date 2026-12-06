# Execution permit crash fix

The terminal scheduler can receive a new execution-permit heartbeat after its health check samples the clock. An unsigned wrapping subtraction then misclassifies a freshly active executor as silent for centuries and aborts a development build.

This backport of [the upstream fix](https://github.com/gnachman/iTerm2/commit/1d372130e5cd494d658d71999e17f1a65e5881b0) treats that interval as zero and preserves the health check for genuine stalls. It is automatic and requires no configuration. A deterministic regression test moves the check clock behind the heartbeat and verifies that the check neither wakes the executor nor raises an unexpected-state error.
