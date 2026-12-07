// Shared setup for the seed scripts: settings, the safety check and the database connection.
import fs from "node:fs";
import pg from "pg";

export const EMAIL_PREFIX = "loadtestuser_";
export const NAME_PREFIX = "loadTestUser_";

export const USER_COUNT = Number(process.env.USER_COUNT || 1000);
export const EMAIL_DOMAIN = (process.env.EMAIL_DOMAIN || "example.com").toLowerCase();

// All seeded emails match this LIKE pattern, and nothing else should: the underscore is escaped.
export const EMAIL_LIKE = `${EMAIL_PREFIX.replace("_", "\\_")}%@${EMAIL_DOMAIN}`;

export const emailFor = (i) => `${EMAIL_PREFIX}${i}@${EMAIL_DOMAIN}`;

function fail(message) {
    console.error(`\n${message}\n`);
    process.exit(1);
}

// The scripts write to whatever DATABASE_URL names, so they make you type the host twice.
function checkedUrl() {
    const url = process.env.DATABASE_URL;
    if (!url) fail("DATABASE_URL is not set. Copy .env.example to .env and fill it in.");
    let parsed;
    try {
        parsed = new URL(url);
    } catch {
        fail("DATABASE_URL is not a valid URL.");
    }
    const confirm = (process.env.CONFIRM_DB_HOST || "").trim();
    if (confirm !== parsed.hostname) {
        fail(
            `Refusing to run: CONFIRM_DB_HOST must equal the DATABASE_URL host (${parsed.hostname}).\n` +
                "Point DATABASE_URL at the STAGING copy, never production, then set CONFIRM_DB_HOST to its host.",
        );
    }
    return parsed;
}

// Same handling as the backend's db.config.ts: pg treats sslmode=require as verify-full, and
// Amazon RDS certificates are signed by Amazon's own CA, so RDS needs its CA bundle.
export async function connect() {
    const parsed = checkedUrl();
    const config = { connectionString: parsed.toString() };
    if (/\.rds\.amazonaws\.com$/i.test(parsed.hostname)) {
        const caPath = process.env.DB_SSL_CA || "/certs/rds-ap-south-1-bundle.pem";
        if (!fs.existsSync(caPath)) fail(`RDS CA bundle not found at ${caPath}.`);
        for (const key of ["sslmode", "sslrootcert", "sslcert", "sslkey", "ssl", "uselibpqcompat"]) {
            parsed.searchParams.delete(key);
        }
        config.connectionString = parsed.toString();
        config.ssl = { ca: fs.readFileSync(caPath, "utf8") };
    }
    const client = new pg.Client(config);
    await client.connect();
    const { rows } = await client.query("select current_database() as db");
    console.log(`Connected to ${parsed.hostname} / ${rows[0].db}`);
    return client;
}
