// Creates USER_COUNT fake students: loadTestUser_N / loadtestuser_N@EMAIL_DOMAIN.
//
// Each one gets the same rows a real email signup creates (backend auth.service.ts
// registerUserService): a User (verified email, STUDENT, ACTIVE), a candidates row, and a 7-day
// TRIAL subscription with its TRIAL_START history row and one usage row per TRIAL plan limit.
// It writes straight to the database, so no OTP or welcome email is involved.
//
// Safe to run again: users that already exist are skipped, so it only adds the missing ones.
import { connect, USER_COUNT, NAME_PREFIX, EMAIL_PREFIX, EMAIL_DOMAIN, EMAIL_LIKE } from "./db.mjs";

const BATCH = 100;
// A real signup gets 7 days (backend constants/staticData.ts TRIAL_DURATION_DAYS). On a live database
// set TRIAL_DAYS=60: trial reminder emails go out 2 days before a trial ends, so a long trial
// keeps them from ever being due before cleanup.mjs deletes these users.
const TRIAL_DAYS = Number(process.env.TRIAL_DAYS || 7);

const INSERT_BATCH = `
WITH new_users AS (
    INSERT INTO "User" (id, email, name, login_type, role, status, email_verified_at, "createdAt", "updatedAt")
    SELECT gen_random_uuid()::text, $2 || i || '@' || $3, $4 || i,
           'EMAIL'::"LoginType", 'STUDENT'::"Role", 'ACTIVE'::"Status", now(), now(), now()
    FROM unnest($1::int[]) AS i
    ON CONFLICT (email) DO NOTHING
    RETURNING id
), new_candidates AS (
    INSERT INTO candidates (id, "userId", "createdBy", "createdAt", "updatedAt")
    SELECT gen_random_uuid()::text, id, 'SELF', now(), now() FROM new_users
    RETURNING id
), new_subs AS (
    INSERT INTO subscriptions (id, owner_id, owner_type, plan, status, trial_start, trial_end, "createdAt", "updatedAt")
    SELECT gen_random_uuid()::text, id, 'USER'::"OwnerType", 'TRIAL'::"PlanType", 'TRIALING'::"SubscriptionStatus",
           now(), now() + make_interval(days => $5), now(), now()
    FROM new_users
    RETURNING id, owner_id
), new_history AS (
    INSERT INTO subscription_history (id, subscription_id, owner_id, owner_type, new_plan, change_type)
    SELECT gen_random_uuid()::text, id, owner_id, 'USER'::"OwnerType", 'TRIAL'::"PlanType", 'TRIAL_START'::"ChangeType"
    FROM new_subs
), new_usage AS (
    INSERT INTO usage_tracking (id, subscription_id, owner_id, owner_type, feature, count, limit_snapshot, "updatedAt")
    SELECT gen_random_uuid()::text, s.id, s.owner_id, 'USER'::"OwnerType", l.feature, 0, l."limit", now()
    FROM new_subs s CROSS JOIN plan_limits l
    WHERE l.plan = 'TRIAL'::"PlanType"
)
SELECT (SELECT count(*) FROM new_users)::int AS created`;

const db = await connect();
try {
    const limits = await db.query(`SELECT count(*)::int AS n FROM plan_limits WHERE plan = 'TRIAL'`);
    if (limits.rows[0].n === 0) {
        throw new Error("plan_limits has no TRIAL rows: this database isn't set up like production.");
    }

    console.log(`Creating ${USER_COUNT} users: ${NAME_PREFIX}1 / ${EMAIL_PREFIX}1@${EMAIL_DOMAIN} ..., ${TRIAL_DAYS}-day trial`);
    let created = 0;
    for (let start = 1; start <= USER_COUNT; start += BATCH) {
        const ids = [];
        for (let i = start; i < start + BATCH && i <= USER_COUNT; i++) ids.push(i);
        await db.query("BEGIN");
        const { rows } = await db.query(INSERT_BATCH, [ids, EMAIL_PREFIX, EMAIL_DOMAIN, NAME_PREFIX, TRIAL_DAYS]);
        await db.query("COMMIT");
        created += rows[0].created;
        process.stdout.write(`\r  ${ids[ids.length - 1]} / ${USER_COUNT}`);
    }

    const total = await db.query(`SELECT count(*)::int AS n FROM "User" WHERE email LIKE $1`, [EMAIL_LIKE]);
    console.log(`\nCreated ${created} new users. Load-test users in the database now: ${total.rows[0].n}.`);
} catch (error) {
    await db.query("ROLLBACK").catch(() => {});
    console.error(`\nSeed failed: ${error.message}`);
    process.exitCode = 1;
} finally {
    await db.end();
}
