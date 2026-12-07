// Stress test: pushes far past the server's known limit (about 250 students) to see HOW it fails:
// errors or hanging, whether it crashes, and how it copes. Same students and pages as load.js.
//
// This makes the live site unusable for real students while it runs. Run it only at a quiet hour,
// with the owner's go-ahead, and run smoke.js straight after to see how fast the site recovers.
//
//   docker compose run --rm --service-ports -e API_URL=https://api.pass98.com/api/v1 \
//     -e TOKENS_FILE=/data/tokens-prod.json -e STRESS=1 -e RUN_NAME=stress k6 run /scripts/stress.js
//
// STAGES overrides the steps, e.g. STAGES=300,1000,2000 for a run this PC can surely produce.
export { default, handleSummary } from "./load.js";

const STAGES = (__ENV.STAGES || "300,1000,2000,3000,5000").split(",").map(Number);

export const options = {
    scenarios: {
        students: {
            executor: "ramping-vus",
            startVUs: 0,
            stages: [
                ...STAGES.flatMap((n) => [
                    { duration: "1m", target: n },
                    { duration: "1m", target: n },
                ]),
                { duration: "30s", target: 0 },
            ],
            gracefulRampDown: "10s",
        },
    },
    // No speed limit here: slowness is expected. The test stops only once more than half of all page
    // loads so far have failed, because by then the site is down and more load teaches nothing.
    // NO_ABORT=1 runs every step regardless, to see how far this machine can push at all.
    thresholds: {
        page_ok: [{ threshold: "rate>0.5", abortOnFail: __ENV.NO_ABORT !== "1", delayAbortEval: "30s" }],
        http_req_failed: ["rate<0.5"],
        http_req_duration: ["p(95)<800"],
    },
    // Response bodies are not kept: at tens of thousands of users they are most of k6's memory.
    discardResponseBodies: true,
    summaryTrendStats: ["avg", "min", "med", "p(90)", "p(95)", "p(99)", "max"],
};
