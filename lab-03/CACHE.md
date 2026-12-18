# Cache Benchmark

- **Install dep via composite action (pip cache)**:
    - cold: 5 s
    - warm: 6 s
- Build and push image to GHCR (Docker layer cache):
    - cold: 21 s
    - warm: 8 s

- **Whole run:** cold 1m 1s, warm 41s

**Time saved:** 20s (~33%) **The Docker layer cache saved 13 s; the pip cache saved nothing.**
There are few packages and PyPI is fast from a runner, so restoring `~/.cache/pip` costs about as
much as downloading. The rest of the 20 s is job start-up and queueing, not either cache.

- **Cold run URL:** https://github.com/oksanayefimova/catshop-labs/actions/runs/46919512189
- **Warm run URL:** https://github.com/oksanayefimova/catshop-labs/actions/runs/46920091432