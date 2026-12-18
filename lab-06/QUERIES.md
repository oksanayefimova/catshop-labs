# Lab 6 — queries

Run on the course platform (`https://grizik.tech/obs/vmui/`), evaluated at `12:20`.
Traffic: a loop hitting `integration` three times per round (`/cats`, `/visits`, `/health`) and
`prod` once (`/cats`), with `/boom` (500) in about 1 of 10 rounds on integration and 1 of 40 on prod.

## 1. Error rate by environment

```promql
sum by (env) (rate(app_errors_total{student="oksanayefimova"}[5m]))
  /
sum by (env) (rate(app_requests_total{student="oksanayefimova"}[5m]))
```

| env | answer |
|---|---|
| integration | `0.03348	` |
| prod | `0.01636` |

404s are not errors: they are counted as `route="unmatched"` in `app_requests_total` and do not
move `app_errors_total`.

## 2. p95 latency from the histogram

```promql
histogram_quantile(0.95,
  sum by (le, env) (rate(app_request_seconds_bucket{student="oksanayefimova"}[5m])))
```

| env | answer |
|---|---|
| integration | `0.02331` s |
| prod | `0.00096` s |

`prod` sits at `0.00096` because my smallest bucket is `le="0.001"`: almost every request lands
in it and `histogram_quantile` interpolates to 95% of 1 ms. All it really says is "under 1 ms".
`integration` is slower because `/visits` writes to Postgres, and those requests land in the
buckets above 1 ms.

## 3. My question: how much traffic does each environment get?

```promql
sum by (env) (rate(app_requests_total{student="oksanayefimova"}[5m]))
```

| env | req/s |
|---|---|
| integration | `2.113` |
| prod | `0.69` |

`integration` gets about three times more, because the loop sends it three requests per round.
`sum by (env)` adds the two copies together. Without it you get two answers, one per copy,
and neither is the environment's rate.
