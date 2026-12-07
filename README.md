# Load_test_pass98

Load-testing toolkit and results for the Pass98 backend (`api.pass98.com`). Everything runs in Docker: nothing is installed on the PC except Docker Desktop. This file holds the whole context: how the toolkit works, every test run so far with its results, what was learned, and what is still open.

**Latest status (7 Dec 2026):** the live server (one AWS t3.micro, one pm2 process) handles about **200 to 250 students at once**. Past about 500 it stops answering. On a t3.medium-sized server with 1 worker, the limit rose to about **400** (slow at 700, collapsed at 1,000). A second live stress test after Redis was added (20:38 to 20:50) showed the same limit. After the upgrade to a t3.xlarge (test 7, 21:03 to 21:15), 1,000 students mostly worked (94% of pages) but 2,000 did not: the backend is still one process using one of the 4 vCPUs.

## Contents

| Path | What it is |
|---|---|
| `docker-compose.yml` | All services: `db` (local Postgres), `api` + `redis` (local backend, profile `local-api`), `seed` (account and token scripts), `k6` (the load tool) |
| `.env.example` | Settings; copy to `.env`. LOCAL block active, STAGING block commented out |
| `db/01-schema.sql` | Pass98 schema, generated from `backend/prisma/schema`; the local Postgres runs it on first start |
| `db/02-plans.sql` | Plan catalog (`plan_pricing`, `plan_limits`), from `backend/prisma/seedPlans.ts`. Signup trials copy their limits from it |
| `seed/seed.mjs` | Creates N test students (`loadTestUser_N`, `loadtestuser_N@example.com`) with the rows a real signup makes |
| `seed/tokens.mjs` | Signs one 7-day login token (JWT) per test student into `data/` |
| `seed/cleanup.mjs` | Deletes every test student and the rows made for them, in one transaction |
| `seed/db.mjs` | Shared settings, the `CONFIRM_DB_HOST` safety check, and the RDS SSL setup |
| `k6/smoke.js` | 10 users for 1 minute on one endpoint: checks accounts and tokens work |
| `k6/load.js` | The real test: students browsing the main pages, rising in steps, stops itself when the server struggles |
| `k6/stress.js` | Pushes past the limit to see how the server fails; same students and pages as `load.js` |
| `api/` | Dockerfile and pm2 config to run the backend locally, sized like a t3.medium |
| `start-backend-local.ps1` | Starts the backend on the PC (npm) against the local Postgres, with the matching JWT secret |
| `data/` | Output, git-ignored: tokens, k6 HTML reports, summary JSON per run |

## Tools

- **k6** (Grafana's open-source load tool), image `grafana/k6`. Live dashboard at http://localhost:5665 while a run started with `--service-ports` is going; the HTML report is saved to `data/`.
- **Node 22 + pg + jsonwebtoken** in the `seed` image for accounts and tokens.
- **pm2** inside the `api` image, to run the backend with 1 or more workers.

## How the test student behaves (`load.js`)

Each virtual user is one test student with their own token. One iteration is one full page load: the app shell's requests plus that page's own, sent in parallel like a browser, then a 5 to 10 s pause.

| Page | Share | Requests |
|---|---|---|
| Dashboard | 35% | shell + interview data + practice-summary, top-skills, home-tour |
| Mock interviews | 15% | shell + interview data |
| Results | 15% | shell + interview-results list |
| Challenges | 10% | shell + challenges overview, companies, sectors |
| Resumes | 10% | shell + interview data |
| Jobs | 5% | shell + interview data |
| Referrals | 5% | shell + referrals/details |
| Account | 5% | shell |

- **Shell** (every page): `GET /profile`, `/subscriptions/me`, `/referrals/me`, `/plans/pricing`.
- **Interview data:** `GET /resumes`, `/interview-profiles/with-stats`, `/candidates/me/sample-profiles`, `/interview-results?page=1&limit=5`.
- **Left out on purpose:**
  - `/platform/status`: 60 per minute per IP, so from one machine it only measures that limit.
  - The jobs search: per-user limit, and SerpAPI costs money per search.
  - Anything that calls OpenAI, sends email, or writes data.
- **The one write:** the first `GET /referrals/me` per user creates a `referral_codes` row. `cleanup.mjs` deletes those.

Pass/fail targets: errors under 1%, and 95% of requests within 800 ms. `load.js` aborts when either breaks (after 1 minute of grace), or when one student sees 3 failed page loads in a row.

## Running it

### Local (backend on this PC)

```powershell
docker compose up -d db                                   # local Postgres, schema built on first start
docker compose run --rm -e USER_COUNT=30000 seed seed.mjs # test students (re-running only adds missing ones)
docker compose run --rm seed tokens.mjs                   # data/tokens.json

# Backend option A: Docker, sized like a t3.medium (2 CPU, 4 GB), pm2 with WORKERS processes
$env:WORKERS=2; docker compose --profile local-api up -d --build api
docker compose run --rm -e API_URL=http://api:8000/api/v1 k6 run /scripts/load.js

# Backend option B: npm on the PC (needs backend's Redis: docker compose -f docker-compose.dev.yml up -d)
powershell -ExecutionPolicy Bypass -File .\start-backend-local.ps1
docker compose run --rm --service-ports k6 run /scripts/smoke.js
```

### Production

The database URL and JWT secret come from `backend/.env` and are passed to the container for one command only: never write them into `loadtest/.env`. The scripts refuse to run unless `CONFIRM_DB_HOST` repeats the database host.

```bash
# from Git Bash, in backend/: export DATABASE_URL, JWT_SECRET, CONFIRM_DB_HOST from backend/.env, then in loadtest/:
docker compose run --rm -e DATABASE_URL -e CONFIRM_DB_HOST -e TRIAL_DAYS=60 seed seed.mjs
docker compose run --rm -e DATABASE_URL -e CONFIRM_DB_HOST -e JWT_SECRET -e TOKENS_FILE=/data/tokens-prod.json seed tokens.mjs
```

```powershell
docker compose run --rm --service-ports -e API_URL=https://api.pass98.com/api/v1 -e TOKENS_FILE=/data/tokens-prod.json -e RUN_NAME=prod k6 run /scripts/load.js
```

Run production tests at a quiet hour: a load test slows the site for real students, and a stress test takes it down while it runs.

### Settings

| Variable | Used by | Meaning |
|---|---|---|
| `DATABASE_URL`, `CONFIRM_DB_HOST` | seed scripts | Target database, and its host typed again as a safety check |
| `USER_COUNT`, `EMAIL_DOMAIN` | seed scripts | How many students; email domain (default `example.com`, which can't receive mail) |
| `TRIAL_DAYS` | `seed.mjs` | Trial length; use 60 on a live database so no trial reminder email falls due before cleanup |
| `JWT_SECRET`, `TOKENS_FILE` | `tokens.mjs`, k6 | Secret to sign with (must match the target API's); which token file to write or read |
| `API_URL` | k6 | e.g. `https://api.pass98.com/api/v1` or `http://api:8000/api/v1` |
| `STAGES`, `RAMP`, `HOLD` | `load.js` | User steps (default `50,100,200,400`), time to reach and hold each (`1m`, `2m`) |
| `STAGES`, `STRESS=1`, `NO_ABORT=1` | `stress.js` | Steps (1 min ramp + 1 min hold each); STRESS turns off the 3-failures stop; NO_ABORT runs every step regardless |
| `RUN_NAME`, `K6_WEB_DASHBOARD_EXPORT` | k6 | Names the summary JSON and the HTML report in `data/` |
| `WORKERS` | `api` | pm2 worker count for the local backend |
| `K6_MEM` | k6 | Memory cap for the k6 container (default 4500m) |

## Results

All runs on 7 December 2026. "Typical" is the median; figures are the typical 10-second window of each step.

### 1. Setup check, local (18:55 IST)

10 users, 1 minute, one endpoint, backend on the PC: 600 of 600 requests succeeded, median 7.8 ms, 95% within 17.3 ms. Proved the accounts, tokens and tool work.

### 2. Live server load test (19:23 to 19:32 IST)

`load.js`, 1,000 production test accounts, from the PC over the internet. Stopped itself at 296 users when the 95% time passed 800 ms.

| Students at once | Requests/s | Typical | 95% within | Errors |
|---|---|---|---|---|
| 50 | 52 | 26 ms | 64 ms | 0 |
| 100 | 104 | 35 ms | 129 ms | 0 |
| 200 | 211 | 45 ms | 173 ms, plus 3 pauses of about 3 s | 0 |
| 230 to 296 | 242 | 204 ms | 3.3 to 4.7 s, test stopped | 0 |

70,039 requests, 8,577 page loads, none failed. The slowness was all server time: connection, TLS and download times on the PC side stayed near zero, and the PC used at most about 0.6 MB/s.

### 3. Live server stress test (19:44 to 19:51 IST)

`stress.js` towards 5,000; stopped at 3,000 when more than half of all page loads had failed.

| Students at once | Requests answered/s | Typical | 95% within | Pages loaded |
|---|---|---|---|---|
| 300 | ~300 | 0.2 to 1.4 s | 1.3 to 4.7 s | 100% |
| 500 to 750 | ~330 | ~3 s | 8 to 10 s | 97 to 100% |
| 1,000 | ~350 to 400 | 6 to 10 s | 10 to 18 s | ~90% |
| 1,300 to 1,600 | ~370 to 400 | 11 to 13 s | 16 to 20 s | 29 to 92% |
| 2,000 to 3,000 | ~450 to 580 | 17 to 20 s | 20 s (timeout) | 1 to 5% |

It never returned an error code: requests queued until the 20-second timeout. No crash; it answered normally within about 40 s of the test ending (smoke check: 574 of 574, median 20 ms). Real students had a very slow or unusable site from about 19:46:30 to 19:51.

### 4. Local, t3.medium-sized backend, 1 worker (20:12 to 20:22 IST)

Backend in Docker limited to 2 CPU and 4 GB, pm2 with 1 worker, local Postgres with 30,000 accounts, `stress.js` with `STAGES=200,400,700,1000,1500`.

| Students at once | Requests/s | Typical | 95% within | Pages loaded |
|---|---|---|---|---|
| 200 | 223 | 7 ms | 21 ms | 100% |
| 400 | 436 | 12 ms | 68 ms | 100% |
| 700 | 712 | 0.6 s | 1.6 s (worst 3.5 s) | 100% |
| 1,000 | 276 | timeouts | 20 s | 39% |
| 1,500 | 327 | timeouts | 20 s | 0% |

Fine to about 400, slow at 700, collapsed at 1,000; throughput fell once the backlog built. Optimistic compared with AWS: the PC's cores are faster than a t3's, the database is on the same machine, and there are no burst credits.

### 5. Local, 2 workers (20:26 to 20:38 IST, stopped)

Same setup with `WORKERS=2`, `STAGES=200,400,700,1000,1500,3000,5000`, `NO_ABORT=1`. Stopped during the 5,000 step to free the PC for test 6, so k6 saved no report. By then the PC itself had run out of local connection ports to the Docker backend ("cannot assign requested address"), so the top step measured the PC, not the backend. To be repeated.

### 6. Live server stress test after adding Redis (20:38 to 20:50 IST)

`stress.js` from this PC, default steps `300,1000,2000,3000,5000` (1 minute ramp, 1 minute hold each), `NO_ABORT=1` so every step ran. Report: `data/report-prod-redis-5k.html` (not in git).

| Students at once | Requests sent/s | Answered OK/s | Typical | 95% within | Failed requests | Pages loaded |
|---|---|---|---|---|---|---|
| 300 | 306 | ~306 | 0.1 s | 0.7 s (worst 3.3 s) | 0% | 100% |
| 1,000 | 405 | ~335 | 6.4 s | 15 s (worst 20 s) | 17% | 62% |
| 2,000 | 444 | ~260 | 16.8 s | 20 s (timeout) | 41% | 7% |
| 3,000 | 703 | ~300 | 20 s | 20 s | 57% | 2% |
| 5,000 | 1,076 | ~280 | 20 s | 20 s | 74% | 2% |

333,365 requests in total, 43% failed. Of the failures, 142,971 were 20-second timeouts, 223 dropped connections and 7 refusals; **no 5xx responses**. `/ping` answered in 0.26 s before the test, 1.4 s right after it, and 0.4 s a minute later. Real students had a very slow or unusable site from about 20:41 to 20:50.

Compared with test 3 (before Redis): better at 300 students (typical 0.1 s instead of 0.5 s), no better from 1,000 up. The server still answers at most about 300 to 450 requests a second, whatever the load, and queues the rest until they time out.

A first attempt at 30,000 simulated users could not start: k6 creates every virtual user before the test begins, and 30,000 filled its 4.4 GB before any traffic was sent. About 5,000 is the most this PC (8 GB for Docker) can hold.

### 7. Live server upgraded to t3.xlarge (21:03 to 21:15 IST)

Server: t3.xlarge (4 vCPU, 16 GB, 1 GB swap), Redis on the box, backend still **one pm2 process in fork mode** started via `npm start`. Same `stress.js` run as test 6; server CPU sampled over SSH every 5 s.

| Students at once | Requests sent/s | Answered OK/s | Typical | 95% within | Failed requests | Pages loaded |
|---|---|---|---|---|---|---|
| 300 | 328 | ~328 | 37 ms | 111 ms (worst 180 ms) | 0% | 100% |
| 1,000 | 496 | ~490 | 4.4 s | 9.2 s (worst 10.2 s) | 1% | 94% |
| 2,000 | 538 | ~415 | 12.6 s | 20 s (timeout) | 23% | 13% |
| 3,000 | 706 | ~400 | 17.1 s | 20 s | 43% | 5% |
| 5,000 | 1,085 | ~390 | 20 s | 20 s | 64% | 1% |

369,996 requests, 31% failed, all 20-second timeouts (115,652), no 5xx. `/ping` answered in 0.57 s right after.

Server CPU through the overloaded steps: about **30% user, 58 to 61% idle**, 3 to 6% steal, up to about 5,400 open connections. One Node process can use one of the 4 vCPUs (25% of the box), so the backend process was saturated while three cores idled. Against test 6: much faster at 300 (37 ms vs 105 ms typical), 1,000 students now mostly fine (94% vs 62% of pages), peak answered rate up from about 335 to about 490 requests a second (+45%). The limit is still one process.

## What was learned

- **The live server's limit is the server, not the test machine.** On the PC side, connection, TLS and download times stayed near zero, and bandwidth peaked at about 0.6 MB/s. Only the wait for the server's answer grew, and it grew with load.
- **It fails by going silent.** Past its limit the backend queues requests until clients time out. There are no 5xx errors, so error-rate alerts alone would not show it.
- **Real students vs test students.** Test students open a page every 5 to 10 s. At about 26 page loads a second (the live server's healthy maximum), real students opening a page every 30 s would be about 800 online at once, and every 60 s about 1,500. These are estimates.
- **More vCPUs do nothing for one Node process.** On the t3.xlarge the backend saturated at about 490 answered requests a second with 3 of 4 cores idle. Next step: pm2 cluster mode, one process per vCPU, after committing the worker-0 background-jobs change.
- **Redis did not raise the limit.** The ceiling (about 300 to 450 answered requests a second) was the same before and after; Redis helps only if what it caches was the slow part. Finding the real bottleneck needs server-side numbers during a run: EC2 CPU and burst credits, event-loop delay, database time per request.
- **A t3.medium has the same 2 vCPUs as a t3.micro.** More pm2 workers help up to the core count (2). The gain comes from using the second core, 4 GB of memory and a higher CPU baseline.

## Running more than one worker or server

Done (in the backend repo, not yet committed): `src/config/processRole.ts` with `runsBackgroundJobs()`. `index.ts` now starts the report reconciler, rubric drain, emails and invoice catch-up only in pm2 worker 0, or in the single process. GeoIP and the job feed warm-up still run in every worker. Verified locally: with 2 workers the email job started once.

Still needed before several servers behind a load balancer (for example 3 t3.medium with 2 workers each):

1. **One shared Redis.** `REDIS_URL` is `localhost` today. Redis holds login OTPs, direct-interview session state, the response cache and Practice English counters, so each server must use the same Redis (ElastiCache or one shared box).
2. **Background jobs on one server only.** Worker 0 of each server would still run them, so add a switch such as `BACKGROUND_JOBS=false` for the other servers.
3. **Rate limits in Redis.** express-rate-limit uses an in-memory store, so each worker multiplies every limit (the 30-per-15-minute AI cost limit included).
4. **Database connections.** Each worker opens a pool of 10; check the RDS connection limit and size.
5. **Deploys** must update every server; the GitHub workflow updates one over SSH.

Swap files are a safety net against running out of memory, not extra capacity.

## Test data in production: delete after testing

On 7 December 2026, 1,000 test students were added to the **live database**: `loadTestUser_1` to `loadTestUser_1000`, emails `loadtestuser_N@example.com`, each with a candidate row, a 60-day TRIAL subscription (ends 5 Feb 2027), history and usage rows. The test runs also created one `referral_codes` row each. Production went from 4,070 to 5,070 users, so the admin student count is inflated until they are removed.

Delete them with `cleanup.mjs` against the production database (same `-e DATABASE_URL -e CONFIRM_DB_HOST` pattern as above), well before 3 February 2027, when trial reminder emails would start.

## Open items

- 2-worker local results (test 5): repeat it, with fewer top steps.
- Server-side monitoring during a run (EC2 CPU and burst credits, the backend's Prometheus metrics), to show what limits capacity.
- For targets beyond about 5,000 simulated users: Grafana Cloud k6 or several EC2 load generators in ap-south-1, against a staging copy sized for it.
- Client report: [Pass98 Load Test Report](https://claude.ai/artifact/Ejb4rAvoWed5PjGuoZYAm5) (runs 1 and 2).
