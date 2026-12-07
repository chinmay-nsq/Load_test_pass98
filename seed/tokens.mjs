// Writes TOKENS_FILE (default /data/tokens.json): one access token per load-test user, signed with JWT_SECRET.
// Same payload and lifetime as the backend's own login token (src/utils/jwt.ts): 7 days,
// { user_id, email, candidate_id, name }. Re-run it to refresh them.
import fs from "node:fs";
import jwt from "jsonwebtoken";
import { connect, EMAIL_LIKE } from "./db.mjs";

const secret = process.env.JWT_SECRET;
if (!secret) {
    console.error("JWT_SECRET is not set: use staging's JWT_SECRET so its API accepts the tokens.");
    process.exit(1);
}

const db = await connect();
try {
    const { rows } = await db.query(
        `SELECT u.id, u.email, u.name, c.id AS candidate_id
         FROM "User" u JOIN candidates c ON c."userId" = u.id
         WHERE u.email LIKE $1
         ORDER BY u."createdAt", u.email`,
        [EMAIL_LIKE],
    );
    if (rows.length === 0) throw new Error("No load-test users found. Run seed.mjs first.");

    const tokens = rows.map((u) =>
        jwt.sign({ user_id: u.id, email: u.email, candidate_id: u.candidate_id, name: u.name }, secret, {
            expiresIn: "7d",
        }),
    );
    const out = process.env.TOKENS_FILE || "/data/tokens.json";
    fs.writeFileSync(out, JSON.stringify(tokens));
    console.log(`Wrote ${tokens.length} tokens to ${out.replace(/^\/data\//, "data/")} (valid 7 days).`);
} catch (error) {
    console.error(`Tokens failed: ${error.message}`);
    process.exitCode = 1;
} finally {
    await db.end();
}
