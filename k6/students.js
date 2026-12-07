// "N students online" test: drives a fixed RATE of page views instead of a fixed number of users.
//
// Real students read a page for a while before opening the next. N students online, each opening a
// page every PAGE_EVERY seconds, make N / PAGE_EVERY page views a second. k6 produces that rate with
// only as many virtual users as are mid-page at any moment, so 30,000 students online fits on one PC
// (30,000 sleeping virtual users would not: about 1 MB each).
//
// If the server slows down, k6 needs more virtual users to keep the rate. It stops at MAX_VUS and
// counts the page views it could not start as dropped_iterations: a sign the server is overloaded.
//
// Same pages, weights and endpoints as load.js. Makes the live site slow or unusable for real
// students once it is past the server's limit; it stops itself once more than half of all page
// loads have failed (NO_ABORT=1 runs every step regardless).
//
//   docker compose run --rm --service-ports -e API_URL=https://api.pass98.com/api/v1 \
//     -e TOKENS_FILE=/data/tokens-prod.json -e RUN_NAME=students k6 run /scripts/students.js
//
// Settings (environment):
//   STUDENTS     students online per step, default "3000,7500,15000,30000"
//   PAGE_EVERY   seconds between one student's page views, default 30
//   RAMP, HOLD   time to reach each step and to stay on it, default 1m and 2m
//   MAX_VUS      most virtual users k6 may use, default 5000 (about what this PC holds)
import { openPage } from "./load.js";
export { handleSummary } from "./load.js";

const STUDENTS = (__ENV.STUDENTS || "3000,7500,15000,30000").split(",").map(Number);
const PAGE_EVERY = Number(__ENV.PAGE_EVERY || 30);
const RAMP = __ENV.RAMP || "1m";
const HOLD = __ENV.HOLD || "2m";
const MAX_VUS = Number(__ENV.MAX_VUS || 5000);

const pagesPerSecond = (students) => Math.max(1, Math.round(students / PAGE_EVERY));

export const options = {
    scenarios: {
        students: {
            executor: "ramping-arrival-rate",
            startRate: 0,
            timeUnit: "1s",
            preAllocatedVUs: Math.min(1000, MAX_VUS),
            maxVUs: MAX_VUS,
            stages: STUDENTS.flatMap((n) => [
                { duration: RAMP, target: pagesPerSecond(n) },
                { duration: HOLD, target: pagesPerSecond(n) },
            ]),
        },
    },
    thresholds: {
        page_ok: [{ threshold: "rate>0.5", abortOnFail: __ENV.NO_ABORT !== "1", delayAbortEval: "30s" }],
        http_req_failed: ["rate<0.01"],
        http_req_duration: ["p(95)<800"],
    },
    discardResponseBodies: true,
    summaryTrendStats: ["avg", "min", "med", "p(90)", "p(95)", "p(99)", "max"],
};

export default function () {
    openPage({ abortOnStreak: false });
}
