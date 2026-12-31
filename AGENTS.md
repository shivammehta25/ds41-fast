# Two-Spark deployment branch

Keep main identical to knapcio/ds41-fast main. The sparky branch holds the tested changes. Develop changes on feature branches off sparky. Keep the MIT notice. Never publish real cluster addresses, credentials, model files, logs or private configuration. Use [dummy.conf](dummy.conf) for examples and an ignored cluster.conf for the installation.

## Runtime policy

- Copy dummy.conf to cluster.conf only for a new installation. Set SSH host, peer IPs and RoCE devices. The literal localhost head runs locally for TP2. The worker still uses SSH. Keep DS41_TP2_HTTP_IP empty for loopback. Only on an isolated, trusted fabric may it match the first RFC1918 peer. The API has no built-in authentication.
- For automatic TP2 expert sizing, DS41_TP2_EXTRA_HEADROOM_MIB in DS41_ENV adds 0 to 65536 MiB to each rank's startup target before the common plan is computed. Omission or zero preserves upstream sizing. The example uses 6144. This trades expert residency for transient memory. It cannot guarantee that this much RAM will remain free. Do not lower the admission or watchdog floors.
- The Rust frontend defaults to the supported 131072 output cap within remaining context. Respect explicit caps. Preserve client reasoning controls.
- Keep recovery manual. Do not add a restart loop. On failure save both rank logs, record free memory and the last errors, check cluster state and investigate before restarting. Use scripts/cluster_stop.sh --config cluster.conf to stop the pair.

## Update and verify

1. Start clean. Fetch upstream, fast-forward main only, and push main to origin. Create a branch from sparky for the upstream merge. Review the diff, remove superseded patches and inspect changes to the budget solver, launcher validation, output limits and model pack format. Never reset a divergent branch or force push.
2. Run bash tests/test_tp2_launch_config.sh, python3 -B -m unittest scripts.test_cluster_4x, make build/test_tp2_stage_a_runtime_host and build/test_tp2_stage_a_runtime_host. Run make test-front with the mock library, then build the Rust release offline in front and run make lib-cuda with the matching CUDA toolchain. Keep generated artifacts out of Git.
3. Dry-run scripts/cluster_start.sh --config cluster.conf --dry-run. Verify the bind, slot count, KV, context and both ranks' environment. Check that no requests are active before stopping. Verify SHA256 parity of both deployed binaries and libraries across ranks. Preserve rollback copies until a successful smoke test.
4. Run scripts/cluster_start.sh --config cluster.conf. Check both logs for the reserve, expert count, health and memory. Test chat, streaming, vision, tools, concurrency and explicit generation limits. Refresh discovery and check dashboard telemetry and pricing. Compare performance with a matching baseline. Record the results outside the public tree.
5. Merge verified changes into sparky and push only the reviewed branches. Keep operational notes and configuration values specific to a deployment in the private runbook. Remove superseded reproducible builds after verification.
