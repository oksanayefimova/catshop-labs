The results come locally, since there is no my name and port on https://grizik.tech/obs/api/v1/targets

My side is deployed and checked:

```
https://grizik.tech/oksanayefimova/integration/metrics/0   403   (refused: came through Caddy)
https://grizik.tech/oksanayefimova/integration/health      200
```

So the answers below come from the local platform in lab-06/obs/,
scraping my application on my laptop. Local traffic was a loop hitting `/cats`, `/health`,
`/nope` (404) and, about once in twenty rounds, `/boom` (500).
Evaluated at 2026-12-17 22:25 Kyiv. Locally there is one environment (env="local"), so
`sum by (env)` returns one series. On the course platform the same queries return `integration`
and `prod`.

## 1. Error rate by environment

```
sum by (env) (rate(app_errors_total[5m]))
  /
sum by (env) (rate(app_requests_total[5m]))
```

| env | answer |
|---|---|
| local | 0.0156 (1.6% of requests are 5xx) |

The 404s from `/nope` are not in it -- they are counted as `route="unmatched"`, `status="404"`
in `app_requests_total`, and the error counter only moves on 5xx. The raw rate of errors alone
(`sum by (env) (rate(app_errors_total[5m]))`) was `0.173/s`.

## 2. p95 latency from the histogram

```promql
histogram_quantile(0.95,
  sum by (le, env) (rate(app_request_seconds_bucket[5m])))
```

| env | answer |
|---|---|
| local | 0.00095s (0.95 ms) |

This number is mostly my bucket boundaries, not a measurement. My smallest bucket is `le="0.001"`
and almost every local request lands in it, so `histogram_quantile` interpolates inside
0–1 ms and returns 95% of 1 ms. All I really know is "p95 < 1 ms". To see more, the histogram would
need buckets under 1 ms (0.0001, 0.00025, 0.0005).

## 3. My own question: which route is the traffic, and is any route slow?

```promql
sum by (route, status) (rate(app_requests_total[5m]))
```

| route | status | req/s |
|---|---|---|
| `/cats` | 200 | 3.64 |
| `/health` | 200 | 3.64 |
| `unmatched` | 404 | 3.64 |
| `/boom` | 500 | 0.173 |

The three routes have the same rate because the loop calls each one once per round. The
`unmatched` series is one series, not one per path I made up, which is why labels are routes
and not paths.

The question I want to ask on the course platform, where the two environments should answer
differently:

```promql
sum by (env) (rate(app_requests_total[5m]))
```

`prod` and `integration` get different traffic. I will add the answer when my target appears.
