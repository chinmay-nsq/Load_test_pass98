// Deletes every load-test user and the rows seed.mjs made for them, in one transaction.
// If the test itself created more data for them (interviews, resumes ...), a foreign key will stop
// it and nothing is deleted; on a throwaway staging copy, dropping the whole database is simpler.
import { connect, EMAIL_LIKE } from "./db.mjs";

const db = await connect();
try {
    await db.query("BEGIN");
    const { rows } = await db.query(`SELECT id FROM "User" WHERE email LIKE $1`, [EMAIL_LIKE]);
    const ids = rows.map((r) => r.id);
    if (ids.length === 0) {
        console.log("No load-test users found.");
    } else {
        // GET /referrals/me creates a code on a user's first visit (no FK, so nothing else removes it).
        await db.query(`DELETE FROM referral_codes WHERE owner_id = ANY($1)`, [ids]);
        await db.query(`DELETE FROM usage_tracking WHERE owner_id = ANY($1)`, [ids]);
        await db.query(`DELETE FROM subscription_history WHERE owner_id = ANY($1)`, [ids]);
        await db.query(`DELETE FROM subscriptions WHERE owner_id = ANY($1)`, [ids]);
        await db.query(`DELETE FROM candidates WHERE "userId" = ANY($1)`, [ids]);
        await db.query(`DELETE FROM "User" WHERE id = ANY($1)`, [ids]);
    }
    await db.query("COMMIT");
    if (ids.length) console.log(`Deleted ${ids.length} load-test users.`);
} catch (error) {
    await db.query("ROLLBACK").catch(() => {});
    console.error(`Cleanup failed, nothing was deleted: ${error.message}`);
    process.exitCode = 1;
} finally {
    await db.end();
}
