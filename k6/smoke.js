// Smoke test: 10 users for 1 minute, each reading its own subscription.
// Proves the seeded users and tokens work before any real load. The full test comes later.
import http from "k6/http";
import { check, sleep } from "k6";
import { SharedArray } from "k6/data";

const API = __ENV.API_URL;
const tokens = new SharedArray("tokens", () => JSON.parse(open(__ENV.TOKENS_FILE || "/data/tokens.json")));

export const options = {
    vus: 10,
    duration: "1m",
    thresholds: {
        http_req_failed: ["rate<0.01"],
        http_req_duration: ["p(95)<800"],
    },
};

let failureLogged = false;

export default function () {
    // Each virtual user keeps one token (one fake user) for the whole run.
    const token = tokens[(__VU - 1) % tokens.length];
    const res = http.get(`${API}/subscriptions/me`, {
        headers: { Authorization: `Bearer ${token}` },
        tags: { name: "GET /subscriptions/me" },
    });
    const ok = check(res, { "status 200": (r) => r.status === 200 });
    // Say why, once per virtual user, so a failing run explains itself (401 = JWT_SECRET mismatch).
    if (!ok && !failureLogged) {
        failureLogged = true;
        console.error(`VU ${__VU}: HTTP ${res.status} ${String(res.body).slice(0, 200)}`);
    }
    sleep(1);
}
