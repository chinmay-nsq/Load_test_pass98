// Pass98 load test: simulated students opening the app's main pages, rising in steps.
//
// Each virtual user (VU) is one test student with its own token. One iteration = one full page load:
// the app shell's requests plus that page's own, sent in parallel the way a browser does, then a
// 5-10 s pause before the next page. Only read requests: nothing that calls an AI or SerpAPI, sends
// email, or has a per-user limit. The one write is a referral code made on each user's first
// /referrals/me (cleanup.mjs removes those). /platform/status is left out: it allows 60 a minute per
// IP, so from one machine it would only measure that limit.
//
// Settings (environment):
//   API_URL      e.g. https://api.pass98.com/api/v1
//   TOKENS_FILE  /data/tokens-prod.json or /data/tokens.json
//   STAGES       user counts to step through, default "50,100,200,400"
//   RAMP, HOLD   time to reach each step and to stay on it, default 1m and 2m
//   RUN_NAME     names the summary file in data/, default "load"
import http from "k6/http";
import { check, sleep } from "k6";
import exec from "k6/execution";
import { SharedArray } from "k6/data";
import { Trend, Rate, Counter } from "k6/metrics";
import { textSummary } from "https://jslib.k6.io/k6-summary/0.1.0/index.js";

const API = __ENV.API_URL;
const tokens = new SharedArray("tokens", () => JSON.parse(open(__ENV.TOKENS_FILE || "/data/tokens.json")));
const STAGES = (__ENV.STAGES || "50,100,200,400").split(",").map(Number);
const RAMP = __ENV.RAMP || "1m";
const HOLD = __ENV.HOLD || "2m";

// Time for a whole page (all its requests together), and how many page loads fully succeeded.
const pageLoad = new Trend("page_load_time", true);
const pageOk = new Rate("page_ok");
const pages = new Counter("pages_loaded");

export const options = {
    scenarios: {
        students: {
            executor: "ramping-vus",
            startVUs: 0,
            stages: [
                ...STAGES.flatMap((n) => [
                    { duration: RAMP, target: n },
                    { duration: HOLD, target: n },
                ]),
                { duration: "30s", target: 0 },
            ],
            gracefulRampDown: "10s",
        },
    },
    // The pass/fail targets. abortOnFail stops the whole test once one is broken (after a
    // 1-minute grace period), so a struggling live server is not pushed further.
    thresholds: {
        http_req_failed: [{ threshold: "rate<0.01", abortOnFail: true, delayAbortEval: "1m" }],
        http_req_duration: [{ threshold: "p(95)<800", abortOnFail: true, delayAbortEval: "1m" }],
        page_ok: ["rate>0.99"],
    },
    // Per-endpoint numbers in the summary.
    summaryTrendStats: ["avg", "min", "med", "p(90)", "p(95)", "p(99)", "max"],
};

// The requests every page makes for the app shell (sidebar, plan badge, referral link).
const SHELL = [
    ["GET /profile", "/profile"],
    ["GET /subscriptions/me", "/subscriptions/me"],
    ["GET /referrals/me", "/referrals/me"],
    ["GET /plans/pricing", "/plans/pricing"],
];
// The interview data that Dashboard, Mock, Resumes and Jobs load.
const INTERVIEW_DATA = [
    ["GET /resumes", "/resumes"],
    ["GET /interview-profiles/with-stats", "/interview-profiles/with-stats"],
    ["GET /candidates/me/sample-profiles", "/candidates/me/sample-profiles"],
    ["GET /interview-results (latest 5)", "/interview-results?page=1&limit=5"],
];

// Pages, with how often a student opens each (weights add up to 100).
const PAGES = [
    {
        name: "Dashboard",
        weight: 35,
        requests: [
            ...SHELL,
            ...INTERVIEW_DATA,
            ["GET /candidates/me/practice-summary", "/candidates/me/practice-summary"],
            ["GET /candidates/me/top-skills", "/candidates/me/top-skills"],
            ["GET /candidates/me/home-tour", "/candidates/me/home-tour"],
        ],
    },
    { name: "Mock interviews", weight: 15, requests: [...SHELL, ...INTERVIEW_DATA] },
    {
        name: "Results",
        weight: 15,
        requests: [
            ...SHELL,
            ["GET /interview-results (list)", "/interview-results?page=1&limit=10&sortBy=date&sortOrder=desc"],
        ],
    },
    {
        name: "Challenges",
        weight: 10,
        requests: [
            ...SHELL,
            ["GET /challenges/overview", "/challenges/overview?tz=Asia%2FKolkata"],
            ["GET /challenges/companies", "/challenges/companies"],
            ["GET /challenges/sectors", "/challenges/sectors"],
        ],
    },
    { name: "Resumes", weight: 10, requests: [...SHELL, ...INTERVIEW_DATA] },
    { name: "Jobs", weight: 5, requests: [...SHELL, ...INTERVIEW_DATA] },
    { name: "Referrals", weight: 5, requests: [...SHELL, ["GET /referrals/details", "/referrals/details"]] },
    { name: "Account", weight: 5, requests: [...SHELL] },
];

function pickPage() {
    let roll = Math.random() * 100;
    for (const page of PAGES) {
        roll -= page.weight;
        if (roll < 0) return page;
    }
    return PAGES[0];
}

// Stops the test early if this user keeps seeing failures: three bad page loads in a row.
let badInARow = 0;

// One student opening one page, then reading it for 5-10 s.
export default function () {
    openPage();
    sleep(5 + Math.random() * 5);
}

// One page load with no pause, so students.js can drive it at a fixed rate of page views.
// abortOnStreak: stop the test when this user has 3 failed page loads in a row (off for STRESS=1).
export function openPage({ abortOnStreak = __ENV.STRESS !== "1" } = {}) {
    const token = tokens[(__VU - 1) % tokens.length];
    const page = pickPage();
    const params = (name) => ({
        headers: { Authorization: `Bearer ${token}` },
        tags: { name, page: page.name },
        timeout: "20s",
    });

    const started = Date.now();
    const responses = http.batch(page.requests.map(([name, path]) => ["GET", `${API}${path}`, null, params(name)]));
    const elapsed = Date.now() - started;

    const ok = responses.every((r) => r.status === 200);
    check(null, { [`${page.name} loaded`]: () => ok });
    pageLoad.add(elapsed, { page: page.name });
    pageOk.add(ok, { page: page.name });
    pages.add(1, { page: page.name });

    if (ok) {
        badInARow = 0;
    } else {
        const bad = responses.find((r) => r.status !== 200);
        console.error(`VU ${__VU} ${page.name}: HTTP ${bad.status} on ${bad.request.url.replace(API, "")} ${String(bad.body).slice(0, 120)}`);
        // Off in a stress test (STRESS=1), where failures are the point and stress.js sets its own stop.
        if (++badInARow >= 3 && abortOnStreak) {
            exec.test.abort(`Stopping: a user had 3 failed page loads in a row (last: HTTP ${bad.status})`);
        }
    }
}

// Prints the usual summary and keeps the full numbers in data/ for the report.
export function handleSummary(data) {
    const stamp = new Date().toISOString().replace(/[:.]/g, "-").slice(0, 19);
    const name = __ENV.RUN_NAME || "load";
    return {
        stdout: textSummary(data, { indent: "  ", enableColors: true }),
        [`/data/summary-${name}-${stamp}.json`]: JSON.stringify(data, null, 2),
    };
}
