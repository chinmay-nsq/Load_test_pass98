-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateEnum
CREATE TYPE "SessionType" AS ENUM ('STANDARD', 'WEAKNESS_FOLLOWUP', 'FINAL');

-- CreateEnum
CREATE TYPE "RoundCoverage" AS ENUM ('COMPLETE', 'PARTIAL', 'UNGRADED');

-- CreateEnum
CREATE TYPE "AssignmentVisibility" AS ENUM ('INSTITUTE_ONLY', 'STUDENT_VISIBLE');

-- CreateEnum
CREATE TYPE "AssignmentAudience" AS ENUM ('ROSTER', 'DEPARTMENT', 'STUDENTS');

-- CreateEnum
CREATE TYPE "AssignmentStatus" AS ENUM ('DRAFT', 'PUBLISHED', 'CLOSED');

-- CreateEnum
CREATE TYPE "InstituteMembershipStatus" AS ENUM ('ACTIVE', 'ENDED');

-- CreateEnum
CREATE TYPE "RubricConfidence" AS ENUM ('SEED', 'EVIDENCED', 'STALE');

-- CreateEnum
CREATE TYPE "Difficulty" AS ENUM ('EASY', 'MEDIUM', 'HARD');

-- CreateEnum
CREATE TYPE "ProblemStatus" AS ENUM ('DRAFT', 'PUBLISHED', 'ARCHIVED');

-- CreateEnum
CREATE TYPE "ProblemContentSource" AS ENUM ('SEED', 'LEETCODE', 'LEETCODE_UNAVAILABLE');

-- CreateEnum
CREATE TYPE "CouponDiscountType" AS ENUM ('PERCENT', 'FIXED');

-- CreateEnum
CREATE TYPE "EmailStatus" AS ENUM ('PENDING', 'SENT', 'FAILED');

-- CreateEnum
CREATE TYPE "HelpTopic" AS ENUM ('BROKEN', 'INTERVIEW_PRACTICE', 'SCORE', 'PAYMENT_PLAN', 'ACCOUNT_LOGIN', 'IDEA', 'OTHER');

-- CreateEnum
CREATE TYPE "HelpStatus" AS ENUM ('NEW', 'IN_PROGRESS', 'RESOLVED');

-- CreateEnum
CREATE TYPE "HelpContactMethod" AS ENUM ('WHATSAPP', 'CALL');

-- CreateEnum
CREATE TYPE "HelpBestTime" AS ENUM ('MORNING', 'AFTERNOON', 'EVENING');

-- CreateEnum
CREATE TYPE "InstituteCreatedBy" AS ENUM ('SELF', 'SUPER_ADMIN');

-- CreateEnum
CREATE TYPE "InterviewStatus" AS ENUM ('PENDING', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED');

-- CreateEnum
CREATE TYPE "InterviewFeedbackOutcome" AS ENUM ('STARTED', 'SENT', 'SKIPPED');

-- CreateEnum
CREATE TYPE "InterviewFeedbackProblem" AS ENUM ('AUDIO', 'CONNECTION', 'MIC');

-- CreateEnum
CREATE TYPE "NetworkVerdict" AS ENUM ('GOOD', 'WARN', 'BLOCK');

-- CreateEnum
CREATE TYPE "RemarkAuthorRole" AS ENUM ('INSTITUTE', 'DEPARTMENT');

-- CreateEnum
CREATE TYPE "JobPostingStatus" AS ENUM ('ACTIVE', 'EXPIRED', 'DEAD');

-- CreateEnum
CREATE TYPE "JobEmploymentType" AS ENUM ('FULL_TIME', 'PART_TIME', 'CONTRACT', 'INTERN', 'TEMPORARY');

-- CreateEnum
CREATE TYPE "JobWorkMode" AS ENUM ('REMOTE', 'HYBRID', 'ONSITE');

-- CreateEnum
CREATE TYPE "JobLevelBand" AS ENUM ('INTERNSHIP', 'ENTRY', 'MID', 'SENIOR', 'LEAD');

-- CreateEnum
CREATE TYPE "RoleMatchSource" AS ENUM ('MODEL', 'MANUAL');

-- CreateEnum
CREATE TYPE "ProblemRecency" AS ENUM ('THIRTY_DAYS', 'THREE_MONTHS', 'SIX_MONTHS', 'MORE_THAN_SIX_MONTHS', 'UNKNOWN');

-- CreateEnum
CREATE TYPE "ProctorFlagKind" AS ENUM ('FULLSCREEN_EXIT', 'TAB_SWITCH', 'FACE_NOT_VISIBLE', 'RESTRICTED_OBJECT', 'MULTIPLE_PEOPLE', 'GAZE_AWAY', 'HANDS_NOT_VISIBLE', 'BODY_NOT_VISIBLE');

-- CreateEnum
CREATE TYPE "ReferralStatus" AS ENUM ('PENDING', 'QUALIFIED', 'REWARDED', 'BLOCKED');

-- CreateEnum
CREATE TYPE "RosterImportOutcome" AS ENUM ('CREATED', 'LINKED', 'SKIPPED', 'FAILED');

-- CreateEnum
CREATE TYPE "RosterImportSkipReason" AS ENUM ('INVALID_EMAIL', 'MISSING_NAME', 'NAME_TOO_LONG', 'DUPLICATE_IN_FILE', 'SEAT_LIMIT_REACHED', 'EMAIL_AT_ANOTHER_INSTITUTE', 'ALREADY_ON_ROSTER', 'EMAIL_TAKEN');

-- CreateEnum
CREATE TYPE "SubmissionVerdict" AS ENUM ('ACCEPTED', 'WRONG_ANSWER', 'TIME_LIMIT_EXCEEDED', 'COMPILE_ERROR', 'RUNTIME_ERROR', 'INTERNAL_ERROR');

-- CreateEnum
CREATE TYPE "PlanType" AS ENUM ('TRIAL', 'PRO', 'MAX', 'ENTERPRISE_TRIAL', 'ENTERPRISE', 'ENTERPRISE_STANDARD', 'TOPUP_INTERVIEW');

-- CreateEnum
CREATE TYPE "SubscriptionStatus" AS ENUM ('TRIALING', 'ACTIVE', 'EXPIRED');

-- CreateEnum
CREATE TYPE "BillingCycle" AS ENUM ('MONTHLY', 'ANNUAL');

-- CreateEnum
CREATE TYPE "Currency" AS ENUM ('INR', 'USD');

-- CreateEnum
CREATE TYPE "ChangeType" AS ENUM ('TRIAL_START', 'PURCHASE', 'UPGRADE', 'EXPIRY', 'ADMIN_GRANT');

-- CreateEnum
CREATE TYPE "PaymentStatus" AS ENUM ('PENDING', 'PROCESSING', 'SUCCESS', 'FAILED', 'NEEDS_REVIEW');

-- CreateEnum
CREATE TYPE "OwnerType" AS ENUM ('USER', 'INSTITUTE');

-- CreateEnum
CREATE TYPE "LoginType" AS ENUM ('GOOGLE', 'EMAIL');

-- CreateEnum
CREATE TYPE "Role" AS ENUM ('STUDENT', 'INSTITUTE', 'INSTITUTE_STAFF', 'REVIEWER', 'SUPER_ADMIN');

-- CreateEnum
CREATE TYPE "Status" AS ENUM ('ACTIVE', 'INACTIVE', 'SUSPENDED');

-- CreateTable
CREATE TABLE "ai_round_report" (
    "id" TEXT NOT NULL,
    "interview_id" TEXT NOT NULL,
    "candidate_id" TEXT,
    "questions" JSONB,
    "conversation" JSONB,
    "candidate_responses" JSONB,
    "report" JSONB,
    "status" "InterviewStatus" NOT NULL DEFAULT 'PENDING',
    "round_name" TEXT NOT NULL DEFAULT 'AI Interview Round',
    "score" DOUBLE PRECISION,
    "duration_minutes" INTEGER NOT NULL,
    "language" TEXT NOT NULL DEFAULT 'en',
    "interviewer" TEXT NOT NULL DEFAULT 'anna',
    "startedAt" TIMESTAMP(3),
    "time_rem" INTEGER,
    "session_type" "SessionType" NOT NULL DEFAULT 'STANDARD',
    "parent_session_id" TEXT,
    "target_skills" JSONB,
    "interview_plan" JSONB,
    "skill_coverage" JSONB,
    "coverage_status" "RoundCoverage" NOT NULL DEFAULT 'COMPLETE',
    "coverage_stats" JSONB,
    "proctor_coverage" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "ai_round_report_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "assignments" (
    "id" TEXT NOT NULL,
    "institute_id" TEXT NOT NULL,
    "job_id" TEXT NOT NULL,
    "department_id" TEXT,
    "duration_minutes" INTEGER NOT NULL,
    "language" TEXT NOT NULL DEFAULT 'en',
    "interviewer" TEXT NOT NULL DEFAULT 'anna',
    "due_at" TIMESTAMP(3),
    "visibility" "AssignmentVisibility" NOT NULL DEFAULT 'STUDENT_VISIBLE',
    "status" "AssignmentStatus" NOT NULL DEFAULT 'DRAFT',
    "audience" "AssignmentAudience",
    "created_by_user_id" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "assignments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "assignment_candidates" (
    "id" TEXT NOT NULL,
    "assignment_id" TEXT NOT NULL,
    "student_id" TEXT NOT NULL,
    "interview_id" TEXT,
    "report_released_at" TIMESTAMP(3),
    "completed_at" TIMESTAMP(3),
    "score" DOUBLE PRECISION,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "assignment_candidates_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "candidates" (
    "id" TEXT NOT NULL,
    "roll_number" TEXT,
    "pfp" TEXT,
    "createdBy" TEXT NOT NULL DEFAULT 'SELF',
    "userId" TEXT NOT NULL,
    "institute_id" TEXT,
    "department_id" TEXT,
    "institute_status" "InstituteMembershipStatus",
    "institute_ended_at" TIMESTAMP(3),
    "institute_email" TEXT,
    "phone" TEXT,
    "home_tour_seen_at" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "candidates_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "candidate_profiles" (
    "id" TEXT NOT NULL,
    "candidateId" TEXT NOT NULL,
    "file_name" TEXT NOT NULL,
    "resume_url" TEXT NOT NULL,
    "contact_number" TEXT,
    "currentlocation" TEXT,
    "location_region" TEXT,
    "profile_score" DOUBLE PRECISION,
    "ats_score" JSONB,
    "social_media_urls" JSONB,
    "skills" JSONB,
    "experience" JSONB,
    "projects" JSONB,
    "education" JSONB,
    "extraction_status" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "candidate_profiles_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "candidate_rubric" (
    "id" TEXT NOT NULL,
    "candidateId" TEXT NOT NULL,
    "target_role" TEXT,
    "target_level" TEXT,
    "years_experience" DOUBLE PRECISION,
    "confidence" "RubricConfidence" NOT NULL DEFAULT 'SEED',
    "identity" JSONB,
    "target" JSONB,
    "skills" JSONB,
    "stack" JSONB,
    "interests" JSONB,
    "behaviour" JSONB,
    "summary" TEXT,
    "built_at" TIMESTAMP(3) NOT NULL,
    "builder_version" INTEGER NOT NULL DEFAULT 1,
    "source_digest" TEXT,
    "summary_built_at" TIMESTAMP(3),
    "stale_since" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "candidate_rubric_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "career_tool_results" (
    "id" TEXT NOT NULL,
    "candidate_id" TEXT NOT NULL,
    "job_id" TEXT NOT NULL,
    "resume_id" TEXT NOT NULL,
    "tool" TEXT NOT NULL,
    "content" JSONB NOT NULL,
    "jd_derived" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "career_tool_results_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "user_problem_progress" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "problemId" TEXT NOT NULL,
    "firstSolvedAt" TIMESTAMP(3) NOT NULL,
    "lastSolvedAt" TIMESTAMP(3) NOT NULL,
    "attemptsToSolve" INTEGER NOT NULL,
    "bestRuntimeMs" INTEGER,
    "languages" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "user_problem_progress_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "user_challenge_days" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "day" DATE NOT NULL,
    "solves" INTEGER NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "user_challenge_days_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "coding_problems" (
    "id" TEXT NOT NULL,
    "number" INTEGER NOT NULL,
    "slug" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "difficulty" "Difficulty" NOT NULL,
    "status" "ProblemStatus" NOT NULL DEFAULT 'DRAFT',
    "description" TEXT NOT NULL,
    "constraints" TEXT,
    "examples" JSONB NOT NULL,
    "hints" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "functionSignature" JSONB NOT NULL,
    "starterCode" JSONB NOT NULL,
    "solutionCode" JSONB,
    "leetcodeUrl" TEXT,
    "contentFetchedAt" TIMESTAMP(3),
    "contentSource" "ProblemContentSource",
    "timeLimitMs" INTEGER NOT NULL DEFAULT 2000,
    "memoryLimitKb" INTEGER NOT NULL DEFAULT 262144,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "coding_problems_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "companies" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "slug" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "companies_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "coupons" (
    "id" TEXT NOT NULL,
    "code" TEXT NOT NULL,
    "description" TEXT,
    "discount_type" "CouponDiscountType" NOT NULL,
    "percent_off" INTEGER,
    "amount_off" INTEGER,
    "currency" "Currency",
    "applicable_plans" "PlanType"[],
    "applicable_cycles" "BillingCycle"[],
    "starts_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expires_at" TIMESTAMP(3) NOT NULL,
    "max_redemptions" INTEGER NOT NULL,
    "per_user_limit" INTEGER NOT NULL DEFAULT 1,
    "allowed_emails" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_by_user_id" TEXT NOT NULL,
    "created_by_email" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "coupons_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "coupon_audit_logs" (
    "id" TEXT NOT NULL,
    "coupon_id" TEXT NOT NULL,
    "admin_user_id" TEXT NOT NULL,
    "admin_email" TEXT NOT NULL,
    "action" TEXT NOT NULL,
    "before" JSONB,
    "after" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "coupon_audit_logs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "direct_interview_accounts" (
    "id" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "note" TEXT,
    "added_by_user_id" TEXT NOT NULL,
    "added_by_email" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "direct_interview_accounts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "email_outbox" (
    "id" TEXT NOT NULL,
    "kind" TEXT NOT NULL,
    "dedupe_key" TEXT NOT NULL,
    "user_id" TEXT,
    "to_email" TEXT NOT NULL,
    "subject" TEXT NOT NULL,
    "html" TEXT,
    "status" "EmailStatus" NOT NULL DEFAULT 'PENDING',
    "attempts" INTEGER NOT NULL DEFAULT 0,
    "last_error" TEXT,
    "send_after" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "sent_at" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "email_outbox_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "help_requests" (
    "id" TEXT NOT NULL,
    "number" SERIAL NOT NULL,
    "user_id" TEXT NOT NULL,
    "user_role" "Role" NOT NULL,
    "topic" "HelpTopic" NOT NULL,
    "message" TEXT NOT NULL,
    "attachment_key" TEXT,
    "attachment_name" TEXT,
    "attachment_size" INTEGER,
    "attachment_type" TEXT,
    "contact_requested" BOOLEAN NOT NULL DEFAULT false,
    "contact_method" "HelpContactMethod",
    "contact_phone" TEXT,
    "contact_best_time" "HelpBestTime",
    "client_details" JSONB,
    "page_url" TEXT,
    "user_agent" TEXT,
    "status" "HelpStatus" NOT NULL DEFAULT 'NEW',
    "admin_note" TEXT,
    "handled_by_email" TEXT,
    "resolved_at" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "help_requests_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "impersonation_sessions" (
    "id" TEXT NOT NULL,
    "admin_user_id" TEXT NOT NULL,
    "admin_email" TEXT NOT NULL,
    "target_user_id" TEXT NOT NULL,
    "target_email" TEXT NOT NULL,
    "ip_address" TEXT,
    "user_agent" TEXT,
    "started_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expires_at" TIMESTAMP(3) NOT NULL,
    "ended_at" TIMESTAMP(3),

    CONSTRAINT "impersonation_sessions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "impersonation_request_logs" (
    "id" TEXT NOT NULL,
    "session_id" TEXT NOT NULL,
    "method" TEXT NOT NULL,
    "path" TEXT NOT NULL,
    "status_code" INTEGER NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "impersonation_request_logs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "institutes" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "address" TEXT,
    "contact_number" TEXT,
    "created_by" "InstituteCreatedBy" NOT NULL DEFAULT 'SELF',
    "invite_code" TEXT,
    "userId" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "institutes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "departments" (
    "id" TEXT NOT NULL,
    "institute_id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "departments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "institute_staff" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "institute_id" TEXT NOT NULL,
    "department_id" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "institute_staff_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "interview_certificates" (
    "id" TEXT NOT NULL,
    "reference" TEXT NOT NULL,
    "owner_candidate_id" TEXT NOT NULL,
    "ai_report_id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "job_role" TEXT NOT NULL,
    "score" INTEGER NOT NULL,
    "duration_minutes" INTEGER NOT NULL,
    "interview_date" TIMESTAMP(3) NOT NULL,
    "skills" TEXT[],
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "interview_certificates_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "interview_client_events" (
    "id" TEXT NOT NULL,
    "client_event_id" TEXT NOT NULL,
    "user_id" TEXT NOT NULL,
    "candidate_id" TEXT NOT NULL,
    "interview_id" TEXT,
    "report_id" TEXT,
    "assignment_id" TEXT,
    "institute_id" TEXT,
    "kind" TEXT NOT NULL,
    "severity" TEXT NOT NULL,
    "phase" TEXT,
    "question_index" INTEGER,
    "message" TEXT NOT NULL,
    "detail" JSONB,
    "occurred_at" TIMESTAMP(3) NOT NULL,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "user_agent" TEXT,

    CONSTRAINT "interview_client_events_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "interview_consents" (
    "id" TEXT NOT NULL,
    "interview_id" TEXT NOT NULL,
    "user_id" TEXT NOT NULL,
    "version" TEXT NOT NULL,
    "recording" BOOLEAN NOT NULL,
    "proctored" BOOLEAN NOT NULL,
    "shared_with_institute" BOOLEAN NOT NULL,
    "ip" TEXT,
    "user_agent" TEXT,
    "accepted_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "interview_consents_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "candidate_interview_details" (
    "id" TEXT NOT NULL,
    "candidate_id" TEXT,
    "owner_candidate_id" TEXT NOT NULL,
    "job_id" TEXT NOT NULL,
    "scheduled_by_id" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "candidate_interview_details_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "interview_feedback" (
    "id" TEXT NOT NULL,
    "interview_id" TEXT NOT NULL,
    "candidate_id" TEXT NOT NULL,
    "outcome" "InterviewFeedbackOutcome" NOT NULL DEFAULT 'STARTED',
    "face" INTEGER,
    "difficulty" INTEGER,
    "humanness" INTEGER,
    "turn_taking" INTEGER,
    "relevance" INTEGER,
    "pace" INTEGER,
    "problems" "InterviewFeedbackProblem"[],
    "no_problems" BOOLEAN NOT NULL DEFAULT false,
    "comment" TEXT,
    "comment_dictated" BOOLEAN NOT NULL DEFAULT false,
    "contact_ok" BOOLEAN NOT NULL DEFAULT false,
    "seconds_on_page" INTEGER,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "interview_feedback_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "interview_network_stats" (
    "id" TEXT NOT NULL,
    "interview_id" TEXT NOT NULL,
    "probe_rtt_ms" INTEGER,
    "probe_jitter_ms" INTEGER,
    "probe_loss_pct" DOUBLE PRECISION,
    "probe_verdict" "NetworkVerdict",
    "network_type" TEXT,
    "call_seconds" INTEGER NOT NULL DEFAULT 0,
    "poor_seconds" INTEGER NOT NULL DEFAULT 0,
    "lost_seconds" INTEGER NOT NULL DEFAULT 0,
    "reconnects" INTEGER NOT NULL DEFAULT 0,
    "rtt_sum_ms" BIGINT NOT NULL DEFAULT 0,
    "rtt_samples" INTEGER NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "interview_network_stats_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "interview_remarks" (
    "id" TEXT NOT NULL,
    "assignment_candidate_id" TEXT NOT NULL,
    "author_user_id" TEXT NOT NULL,
    "author_role" "RemarkAuthorRole" NOT NULL,
    "body" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "interview_remarks_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "interview_results" (
    "id" TEXT NOT NULL,
    "interview_id" TEXT NOT NULL,
    "candidate_id" TEXT,
    "status" "InterviewStatus" NOT NULL DEFAULT 'PENDING',
    "total_rounds" INTEGER NOT NULL DEFAULT 1,
    "completed_rounds" INTEGER NOT NULL DEFAULT 0,
    "rounds" JSONB NOT NULL DEFAULT '{}',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "interview_results_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "invite_links" (
    "token_hash" TEXT NOT NULL,
    "purpose" TEXT NOT NULL,
    "subject_id" TEXT NOT NULL,
    "institute_id" TEXT NOT NULL,
    "department_id" TEXT,
    "expires_at" TIMESTAMP(3) NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "invite_links_pkey" PRIMARY KEY ("token_hash")
);

-- CreateTable
CREATE TABLE "jobs" (
    "id" TEXT NOT NULL,
    "job_role" TEXT NOT NULL,
    "job_desc" TEXT,
    "min_exp" INTEGER NOT NULL,
    "max_exp" INTEGER NOT NULL,
    "req_skills" JSONB,
    "job_origin" TEXT NOT NULL DEFAULT 'CUSTOM',
    "job_location" TEXT,
    "company_name" TEXT,
    "created_by" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "jobs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "job_postings" (
    "id" TEXT NOT NULL,
    "url" TEXT NOT NULL,
    "urlHash" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "company" TEXT NOT NULL,
    "location" TEXT NOT NULL,
    "city" TEXT,
    "source" TEXT,
    "employmentType" "JobEmploymentType",
    "workMode" "JobWorkMode",
    "level" "JobLevelBand",
    "postedAt" TIMESTAMP(3),
    "roleName" TEXT NOT NULL,
    "roleKey" TEXT NOT NULL,
    "status" "JobPostingStatus" NOT NULL DEFAULT 'ACTIVE',
    "firstSeenAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "lastSeenAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "lastCheckedAt" TIMESTAMP(3),
    "failedChecks" INTEGER NOT NULL DEFAULT 0,
    "foundByRunId" TEXT,
    "searchVector" tsvector,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "job_postings_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "role_matches" (
    "id" TEXT NOT NULL,
    "queryKey" TEXT NOT NULL,
    "matchedRoleKeys" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "source" "RoleMatchSource" NOT NULL DEFAULT 'MODEL',
    "roleSetSeenUntil" TIMESTAMP(3) NOT NULL,
    "hitCount" INTEGER NOT NULL DEFAULT 0,
    "lastUsedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "role_matches_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "job_search_runs" (
    "id" TEXT NOT NULL,
    "searchKey" TEXT NOT NULL,
    "query" TEXT NOT NULL,
    "city" TEXT,
    "lastRunAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "runCount" INTEGER NOT NULL DEFAULT 1,
    "lastNewJobs" INTEGER NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "job_search_runs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "job_views" (
    "id" TEXT NOT NULL,
    "candidateId" TEXT NOT NULL,
    "urlHash" TEXT NOT NULL,
    "firstViewedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "lastViewedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "viewCount" INTEGER NOT NULL DEFAULT 1,
    "source" TEXT NOT NULL,
    "appliedAt" TIMESTAMP(3),

    CONSTRAINT "job_views_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "login_events" (
    "id" TEXT NOT NULL,
    "user_id" TEXT NOT NULL,
    "device_type" TEXT NOT NULL,
    "os" TEXT,
    "browser" TEXT,
    "is_app" BOOLEAN NOT NULL DEFAULT false,
    "user_agent" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "login_events_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "maintenance_events" (
    "id" TEXT NOT NULL,
    "is_on" BOOLEAN NOT NULL,
    "actor_name" TEXT NOT NULL,
    "actor_user_id" TEXT NOT NULL,
    "actor_email" TEXT NOT NULL,
    "note" TEXT,
    "expected_back_at" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "maintenance_events_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "mentor_conversations" (
    "id" TEXT NOT NULL,
    "candidate_id" TEXT NOT NULL,
    "summary" TEXT,
    "summarised_at" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "mentor_conversations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "mentor_conversation_turns" (
    "id" TEXT NOT NULL,
    "conversation_id" TEXT NOT NULL,
    "role" VARCHAR(20) NOT NULL,
    "content" VARCHAR(4000) NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "mentor_conversation_turns_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pe_practice_profiles" (
    "user_id" TEXT NOT NULL,
    "level" INTEGER NOT NULL,
    "starting_comfort" TEXT,
    "interests" JSONB NOT NULL DEFAULT '[]',
    "settings" JSONB NOT NULL DEFAULT '{}',
    "timezone" TEXT NOT NULL,
    "onboarding_step" TEXT NOT NULL DEFAULT 'welcome',
    "onboarding_completed_at" TIMESTAMP(3),
    "consent_version" TEXT,
    "consent_given_at" TIMESTAMP(3),
    "consent_withdrawn_at" TIMESTAMP(3),
    "focus_streak" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "pe_practice_profiles_pkey" PRIMARY KEY ("user_id")
);

-- CreateTable
CREATE TABLE "pe_prompts" (
    "id" TEXT NOT NULL,
    "key" TEXT NOT NULL,
    "version" INTEGER NOT NULL DEFAULT 1,
    "exercise_type" TEXT NOT NULL,
    "level" INTEGER,
    "context" TEXT NOT NULL,
    "owner_user_id" TEXT,
    "text" TEXT NOT NULL,
    "structure_type" TEXT,
    "tags" JSONB NOT NULL DEFAULT '{}',
    "supports" JSONB,
    "payload" JSONB,
    "status" TEXT NOT NULL DEFAULT 'draft',
    "retired_at" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "pe_prompts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pe_attempts" (
    "id" TEXT NOT NULL,
    "user_id" TEXT NOT NULL,
    "session_id" TEXT,
    "prompt_id" TEXT NOT NULL,
    "prompt_key" TEXT NOT NULL,
    "exercise_type" TEXT NOT NULL,
    "level_served" INTEGER,
    "level_mode" TEXT NOT NULL DEFAULT 'auto',
    "source" TEXT NOT NULL DEFAULT 'practice',
    "purpose" TEXT NOT NULL DEFAULT 'practice',
    "suggestion_id" TEXT,
    "parent_attempt_id" TEXT,
    "status" TEXT NOT NULL DEFAULT 'created',
    "not_graded_reason" TEXT,
    "notes_text" TEXT,
    "duration_ms" INTEGER,
    "current_evaluation_id" TEXT,
    "pass" BOOLEAN,
    "struggle" BOOLEAN,
    "evaluated_at" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "pe_attempts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pe_analyses" (
    "id" TEXT NOT NULL,
    "attempt_id" TEXT NOT NULL,
    "transcript_text" TEXT NOT NULL,
    "words" JSONB NOT NULL,
    "sentences" JSONB NOT NULL,
    "quality" JSONB,
    "metrics" JSONB NOT NULL,
    "structure" JSONB,
    "notes" JSONB,
    "what_went_well" TEXT,
    "improved_answer" JSONB,
    "stt_engine" TEXT NOT NULL,
    "analysis_model" TEXT NOT NULL,
    "rules_version" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "pe_analyses_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pe_mistakes" (
    "id" TEXT NOT NULL,
    "attempt_id" TEXT NOT NULL,
    "user_id" TEXT NOT NULL,
    "pattern_id" TEXT NOT NULL,
    "pattern_key" TEXT NOT NULL,
    "skill" TEXT NOT NULL,
    "severity" TEXT NOT NULL,
    "sentence_index" INTEGER,
    "quote" TEXT,
    "correction" TEXT,
    "changes" JSONB,
    "explanation" TEXT,
    "start_ms" INTEGER,
    "end_ms" INTEGER,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "pe_mistakes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pe_evaluations" (
    "id" TEXT NOT NULL,
    "attempt_id" TEXT NOT NULL,
    "request_id" TEXT NOT NULL,
    "kind" TEXT NOT NULL DEFAULT 'full',
    "based_on_evaluation_id" TEXT,
    "grades" JSONB NOT NULL,
    "focus" JSONB,
    "fixes" JSONB NOT NULL DEFAULT '[]',
    "word_to_watch" TEXT,
    "config_version" TEXT NOT NULL,
    "thresholds_version" TEXT NOT NULL,
    "taxonomy_version" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "pe_evaluations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pe_pattern_status" (
    "user_id" TEXT NOT NULL,
    "pattern_key" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'none',
    "present_in_window" INTEGER NOT NULL DEFAULT 0,
    "last_present_at" TIMESTAMP(3),
    "status_changed_at" TIMESTAMP(3),
    "fixed_at" TIMESTAMP(3),
    "celebrated_at" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "pe_pattern_status_pkey" PRIMARY KEY ("user_id","pattern_key")
);

-- CreateTable
CREATE TABLE "pe_level_events" (
    "id" TEXT NOT NULL,
    "user_id" TEXT NOT NULL,
    "from_level" INTEGER,
    "to_level" INTEGER NOT NULL,
    "reason" TEXT NOT NULL,
    "triggering_attempt_ids" JSONB NOT NULL DEFAULT '[]',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "pe_level_events_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pe_suggestions" (
    "id" TEXT NOT NULL,
    "user_id" TEXT NOT NULL,
    "local_date" TEXT NOT NULL,
    "exercise_type" TEXT NOT NULL,
    "prompt_id" TEXT,
    "target_pattern_key" TEXT,
    "reason_code" TEXT NOT NULL,
    "constraint" JSONB,
    "engine_version" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "pe_suggestions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pe_tts_cache" (
    "id" TEXT NOT NULL,
    "text_hash" TEXT NOT NULL,
    "text" TEXT NOT NULL,
    "voice_id" TEXT NOT NULL,
    "tts_engine" TEXT NOT NULL,
    "audio_uri" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "pe_tts_cache_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pe_events" (
    "id" TEXT NOT NULL,
    "event" TEXT NOT NULL,
    "user_id" TEXT NOT NULL,
    "session_id" TEXT,
    "level" INTEGER,
    "client" JSONB,
    "app_version" TEXT,
    "local_date" TEXT,
    "properties" JSONB NOT NULL DEFAULT '{}',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "pe_events_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "problem_companies" (
    "id" TEXT NOT NULL,
    "problemId" TEXT NOT NULL,
    "companyId" TEXT NOT NULL,
    "recency" "ProblemRecency" NOT NULL DEFAULT 'UNKNOWN',
    "frequency" DOUBLE PRECISION NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "problem_companies_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "problem_topics" (
    "id" TEXT NOT NULL,
    "problemId" TEXT NOT NULL,
    "topicId" TEXT NOT NULL,

    CONSTRAINT "problem_topics_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ai_round_proctor_flag" (
    "id" TEXT NOT NULL,
    "report_id" TEXT NOT NULL,
    "client_id" TEXT NOT NULL,
    "kind" "ProctorFlagKind" NOT NULL,
    "started_at" TIMESTAMP(3) NOT NULL,
    "ended_at" TIMESTAMP(3) NOT NULL,
    "duration_ms" INTEGER NOT NULL,
    "question_index" INTEGER NOT NULL,
    "segment_id" TEXT,
    "offset_ms" INTEGER,
    "detail" TEXT,
    "snapshot_key" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ai_round_proctor_flag_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "referral_codes" (
    "id" TEXT NOT NULL,
    "owner_id" TEXT NOT NULL,
    "code" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "referral_codes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "referrals" (
    "id" TEXT NOT NULL,
    "code" TEXT NOT NULL,
    "referrer_id" TEXT NOT NULL,
    "referee_id" TEXT NOT NULL,
    "status" "ReferralStatus" NOT NULL,
    "qualified_at" TIMESTAMP(3),
    "rewarded_at" TIMESTAMP(3),
    "seen_at" TIMESTAMP(3),
    "reward_days" INTEGER,
    "reward_units" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "referrals_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "roster_import_batches" (
    "id" TEXT NOT NULL,
    "institute_id" TEXT NOT NULL,
    "department_id" TEXT NOT NULL,
    "filename" TEXT,
    "total_rows" INTEGER NOT NULL,
    "created_count" INTEGER NOT NULL DEFAULT 0,
    "linked_count" INTEGER NOT NULL DEFAULT 0,
    "skipped_count" INTEGER NOT NULL DEFAULT 0,
    "failed_count" INTEGER NOT NULL DEFAULT 0,
    "retried_from_batch_id" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "roster_import_batches_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "roster_import_rows" (
    "id" TEXT NOT NULL,
    "batch_id" TEXT NOT NULL,
    "row_number" INTEGER NOT NULL,
    "name" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "outcome" "RosterImportOutcome" NOT NULL,
    "reason" "RosterImportSkipReason",
    "message" TEXT,
    "candidate_id" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "roster_import_rows_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "user_problem_attempt_counters" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "problemId" TEXT NOT NULL,
    "totalAttempts" INTEGER NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "user_problem_attempt_counters_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "submissions" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "problemId" TEXT NOT NULL,
    "slotIndex" INTEGER NOT NULL,
    "attemptSeq" INTEGER NOT NULL,
    "submittedAt" TIMESTAMP(3) NOT NULL,
    "language" TEXT NOT NULL,
    "sourceCode" TEXT NOT NULL,
    "verdict" "SubmissionVerdict" NOT NULL,
    "passedCount" INTEGER NOT NULL,
    "totalCount" INTEGER NOT NULL,
    "runtimeMs" INTEGER,
    "memoryKb" INTEGER,
    "errorMessage" TEXT,
    "aiReview" JSONB,
    "aiReviewGeneratedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "submissions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "plan_pricing" (
    "id" TEXT NOT NULL,
    "plan" "PlanType" NOT NULL,
    "billing_cycle" "BillingCycle" NOT NULL,
    "currency" "Currency" NOT NULL,
    "amount" INTEGER NOT NULL,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "plan_pricing_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "plan_limits" (
    "id" TEXT NOT NULL,
    "plan" "PlanType" NOT NULL,
    "feature" TEXT NOT NULL,
    "limit" INTEGER NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "plan_limits_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "plan_catalog_audit_logs" (
    "id" TEXT NOT NULL,
    "target" TEXT NOT NULL,
    "plan" "PlanType" NOT NULL,
    "billing_cycle" "BillingCycle",
    "currency" "Currency",
    "feature" TEXT,
    "admin_user_id" TEXT NOT NULL,
    "admin_email" TEXT NOT NULL,
    "action" TEXT NOT NULL,
    "before" JSONB,
    "after" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "plan_catalog_audit_logs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "subscriptions" (
    "id" TEXT NOT NULL,
    "owner_id" TEXT NOT NULL,
    "owner_type" "OwnerType" NOT NULL DEFAULT 'USER',
    "plan" "PlanType" NOT NULL,
    "status" "SubscriptionStatus" NOT NULL,
    "billing_cycle" "BillingCycle",
    "currency" "Currency",
    "gateway_cust_id" TEXT,
    "trial_start" TIMESTAMP(3),
    "trial_end" TIMESTAMP(3),
    "current_period_start" TIMESTAMP(3),
    "current_period_end" TIMESTAMP(3),
    "seat_cap_override" INTEGER,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "subscriptions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "subscription_history" (
    "id" TEXT NOT NULL,
    "subscription_id" TEXT NOT NULL,
    "owner_id" TEXT NOT NULL,
    "owner_type" "OwnerType" NOT NULL DEFAULT 'USER',
    "previous_plan" "PlanType",
    "new_plan" "PlanType" NOT NULL,
    "billing_cycle" "BillingCycle",
    "change_type" "ChangeType" NOT NULL,
    "changed_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "subscription_history_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "payments" (
    "id" TEXT NOT NULL,
    "owner_id" TEXT NOT NULL,
    "owner_type" "OwnerType" NOT NULL DEFAULT 'USER',
    "subscription_id" TEXT NOT NULL,
    "amount" INTEGER NOT NULL,
    "tax_amount" INTEGER,
    "currency" "Currency" NOT NULL,
    "plan" "PlanType" NOT NULL,
    "billing_cycle" "BillingCycle" NOT NULL,
    "status" "PaymentStatus" NOT NULL,
    "method" TEXT,
    "failure_reason" TEXT,
    "gateway_order_id" TEXT,
    "gateway_payment_id" TEXT,
    "period_start" TIMESTAMP(3),
    "period_end" TIMESTAMP(3),
    "original_amount" INTEGER,
    "discount_amount" INTEGER NOT NULL DEFAULT 0,
    "coupon_id" TEXT,
    "coupon_code" TEXT,
    "coupon_email_key" TEXT,
    "review_reason" TEXT,
    "quantity" INTEGER NOT NULL DEFAULT 1,
    "review_resolved_at" TIMESTAMP(3),
    "review_resolved_by" TEXT,
    "billing_country" TEXT,
    "billing_region" TEXT,
    "billing_region_via" TEXT,
    "billing_name" TEXT,
    "billing_address" JSONB,
    "inr_amount" INTEGER,
    "paid_at" TIMESTAMP(3),
    "viewer_country" TEXT,
    "gateway_mode" TEXT,
    "gateway_evidence" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "payments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "usage_tracking" (
    "id" TEXT NOT NULL,
    "subscription_id" TEXT NOT NULL,
    "owner_id" TEXT NOT NULL,
    "owner_type" "OwnerType" NOT NULL DEFAULT 'USER',
    "feature" TEXT NOT NULL,
    "count" INTEGER NOT NULL DEFAULT 0,
    "limit_snapshot" INTEGER NOT NULL,
    "topup_units" INTEGER NOT NULL DEFAULT 0,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "usage_tracking_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "tax_documents" (
    "id" TEXT NOT NULL,
    "doc_type" TEXT NOT NULL,
    "payment_id" TEXT NOT NULL,
    "series" TEXT NOT NULL,
    "seq" INTEGER NOT NULL,
    "number" TEXT NOT NULL,
    "issued_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "regime" TEXT NOT NULL,
    "buyer_country" TEXT NOT NULL,
    "buyer_region" TEXT,
    "currency" "Currency" NOT NULL,
    "taxable" INTEGER NOT NULL,
    "tax" INTEGER NOT NULL,
    "total" INTEGER NOT NULL,
    "inr_total" INTEGER,
    "document" JSONB NOT NULL,
    "evidence" JSONB NOT NULL,

    CONSTRAINT "tax_documents_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "tax_document_counters" (
    "series" TEXT NOT NULL,
    "last_seq" INTEGER NOT NULL,

    CONSTRAINT "tax_document_counters_pkey" PRIMARY KEY ("series")
);

-- CreateTable
CREATE TABLE "test_cases" (
    "id" TEXT NOT NULL,
    "problemId" TEXT NOT NULL,
    "input" TEXT NOT NULL,
    "expectedOutput" TEXT NOT NULL,
    "isSample" BOOLEAN NOT NULL DEFAULT false,
    "orderIndex" INTEGER NOT NULL DEFAULT 0,
    "explanation" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "test_cases_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "topics" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "slug" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "topics_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "User" (
    "id" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "password" TEXT,
    "name" TEXT,
    "login_type" "LoginType" NOT NULL,
    "role" "Role" NOT NULL DEFAULT 'STUDENT',
    "status" "Status" NOT NULL DEFAULT 'ACTIVE',
    "claimed_at" TIMESTAMP(3),
    "email_verified_at" TIMESTAMP(3),
    "refreshToken" TEXT,
    "username" TEXT,
    "phone" TEXT,
    "bio" TEXT,
    "location" TEXT,
    "avatar_key" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "User_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "ai_round_report_createdAt_idx" ON "ai_round_report"("createdAt");

-- CreateIndex
CREATE INDEX "ai_round_report_candidate_id_idx" ON "ai_round_report"("candidate_id");

-- CreateIndex
CREATE INDEX "ai_round_report_interview_id_idx" ON "ai_round_report"("interview_id");

-- CreateIndex
CREATE INDEX "ai_round_report_parent_session_id_idx" ON "ai_round_report"("parent_session_id");

-- CreateIndex
CREATE UNIQUE INDEX "assignments_job_id_key" ON "assignments"("job_id");

-- CreateIndex
CREATE INDEX "assignments_institute_id_idx" ON "assignments"("institute_id");

-- CreateIndex
CREATE INDEX "assignments_status_due_at_idx" ON "assignments"("status", "due_at");

-- CreateIndex
CREATE UNIQUE INDEX "assignment_candidates_interview_id_key" ON "assignment_candidates"("interview_id");

-- CreateIndex
CREATE INDEX "assignment_candidates_student_id_createdAt_idx" ON "assignment_candidates"("student_id", "createdAt");

-- CreateIndex
CREATE INDEX "assignment_candidates_assignment_id_completed_at_idx" ON "assignment_candidates"("assignment_id", "completed_at");

-- CreateIndex
CREATE UNIQUE INDEX "assignment_candidates_assignment_id_student_id_key" ON "assignment_candidates"("assignment_id", "student_id");

-- CreateIndex
CREATE UNIQUE INDEX "candidates_userId_key" ON "candidates"("userId");

-- CreateIndex
CREATE INDEX "candidates_institute_id_idx" ON "candidates"("institute_id");

-- CreateIndex
CREATE INDEX "candidates_department_id_idx" ON "candidates"("department_id");

-- CreateIndex
CREATE INDEX "candidate_profiles_candidateId_idx" ON "candidate_profiles"("candidateId");

-- CreateIndex
CREATE UNIQUE INDEX "candidate_rubric_candidateId_key" ON "candidate_rubric"("candidateId");

-- CreateIndex
CREATE INDEX "candidate_rubric_stale_since_idx" ON "candidate_rubric"("stale_since");

-- CreateIndex
CREATE INDEX "career_tool_results_job_id_idx" ON "career_tool_results"("job_id");

-- CreateIndex
CREATE INDEX "career_tool_results_resume_id_idx" ON "career_tool_results"("resume_id");

-- CreateIndex
CREATE UNIQUE INDEX "career_tool_results_candidate_id_job_id_resume_id_tool_key" ON "career_tool_results"("candidate_id", "job_id", "resume_id", "tool");

-- CreateIndex
CREATE INDEX "user_problem_progress_problemId_idx" ON "user_problem_progress"("problemId");

-- CreateIndex
CREATE INDEX "user_problem_progress_userId_firstSolvedAt_idx" ON "user_problem_progress"("userId", "firstSolvedAt");

-- CreateIndex
CREATE UNIQUE INDEX "user_problem_progress_userId_problemId_key" ON "user_problem_progress"("userId", "problemId");

-- CreateIndex
CREATE UNIQUE INDEX "user_challenge_days_userId_day_key" ON "user_challenge_days"("userId", "day");

-- CreateIndex
CREATE UNIQUE INDEX "coding_problems_number_key" ON "coding_problems"("number");

-- CreateIndex
CREATE UNIQUE INDEX "coding_problems_slug_key" ON "coding_problems"("slug");

-- CreateIndex
CREATE INDEX "coding_problems_difficulty_idx" ON "coding_problems"("difficulty");

-- CreateIndex
CREATE INDEX "coding_problems_status_idx" ON "coding_problems"("status");

-- CreateIndex
CREATE UNIQUE INDEX "companies_slug_key" ON "companies"("slug");

-- CreateIndex
CREATE UNIQUE INDEX "coupons_code_key" ON "coupons"("code");

-- CreateIndex
CREATE INDEX "coupon_audit_logs_coupon_id_createdAt_idx" ON "coupon_audit_logs"("coupon_id", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "direct_interview_accounts_email_key" ON "direct_interview_accounts"("email");

-- CreateIndex
CREATE UNIQUE INDEX "email_outbox_dedupe_key_key" ON "email_outbox"("dedupe_key");

-- CreateIndex
CREATE INDEX "email_outbox_status_send_after_idx" ON "email_outbox"("status", "send_after");

-- CreateIndex
CREATE UNIQUE INDEX "help_requests_number_key" ON "help_requests"("number");

-- CreateIndex
CREATE INDEX "help_requests_user_id_createdAt_idx" ON "help_requests"("user_id", "createdAt");

-- CreateIndex
CREATE INDEX "help_requests_status_createdAt_idx" ON "help_requests"("status", "createdAt");

-- CreateIndex
CREATE INDEX "impersonation_sessions_admin_user_id_started_at_idx" ON "impersonation_sessions"("admin_user_id", "started_at");

-- CreateIndex
CREATE INDEX "impersonation_sessions_target_user_id_started_at_idx" ON "impersonation_sessions"("target_user_id", "started_at");

-- CreateIndex
CREATE INDEX "impersonation_request_logs_session_id_createdAt_idx" ON "impersonation_request_logs"("session_id", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "institutes_invite_code_key" ON "institutes"("invite_code");

-- CreateIndex
CREATE UNIQUE INDEX "institutes_userId_key" ON "institutes"("userId");

-- CreateIndex
CREATE UNIQUE INDEX "departments_institute_id_name_key" ON "departments"("institute_id", "name");

-- CreateIndex
CREATE UNIQUE INDEX "institute_staff_userId_key" ON "institute_staff"("userId");

-- CreateIndex
CREATE INDEX "institute_staff_department_id_idx" ON "institute_staff"("department_id");

-- CreateIndex
CREATE INDEX "institute_staff_institute_id_idx" ON "institute_staff"("institute_id");

-- CreateIndex
CREATE UNIQUE INDEX "interview_certificates_reference_key" ON "interview_certificates"("reference");

-- CreateIndex
CREATE UNIQUE INDEX "interview_certificates_ai_report_id_key" ON "interview_certificates"("ai_report_id");

-- CreateIndex
CREATE INDEX "interview_certificates_owner_candidate_id_idx" ON "interview_certificates"("owner_candidate_id");

-- CreateIndex
CREATE UNIQUE INDEX "interview_client_events_client_event_id_key" ON "interview_client_events"("client_event_id");

-- CreateIndex
CREATE INDEX "interview_client_events_interview_id_occurred_at_idx" ON "interview_client_events"("interview_id", "occurred_at");

-- CreateIndex
CREATE INDEX "interview_client_events_user_id_created_at_idx" ON "interview_client_events"("user_id", "created_at");

-- CreateIndex
CREATE INDEX "interview_client_events_kind_created_at_idx" ON "interview_client_events"("kind", "created_at");

-- CreateIndex
CREATE INDEX "interview_client_events_institute_id_created_at_idx" ON "interview_client_events"("institute_id", "created_at");

-- CreateIndex
CREATE INDEX "interview_consents_interview_id_accepted_at_idx" ON "interview_consents"("interview_id", "accepted_at");

-- CreateIndex
CREATE INDEX "candidate_interview_details_owner_candidate_id_idx" ON "candidate_interview_details"("owner_candidate_id");

-- CreateIndex
CREATE INDEX "candidate_interview_details_candidate_id_idx" ON "candidate_interview_details"("candidate_id");

-- CreateIndex
CREATE INDEX "candidate_interview_details_job_id_idx" ON "candidate_interview_details"("job_id");

-- CreateIndex
CREATE UNIQUE INDEX "interview_feedback_interview_id_key" ON "interview_feedback"("interview_id");

-- CreateIndex
CREATE INDEX "interview_feedback_createdAt_idx" ON "interview_feedback"("createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "interview_network_stats_interview_id_key" ON "interview_network_stats"("interview_id");

-- CreateIndex
CREATE INDEX "interview_network_stats_updatedAt_idx" ON "interview_network_stats"("updatedAt");

-- CreateIndex
CREATE INDEX "interview_remarks_assignment_candidate_id_createdAt_idx" ON "interview_remarks"("assignment_candidate_id", "createdAt");

-- CreateIndex
CREATE INDEX "interview_remarks_author_user_id_idx" ON "interview_remarks"("author_user_id");

-- CreateIndex
CREATE UNIQUE INDEX "interview_results_interview_id_key" ON "interview_results"("interview_id");

-- CreateIndex
CREATE INDEX "interview_results_candidate_id_idx" ON "interview_results"("candidate_id");

-- CreateIndex
CREATE INDEX "invite_links_expires_at_idx" ON "invite_links"("expires_at");

-- CreateIndex
CREATE INDEX "jobs_created_by_job_origin_idx" ON "jobs"("created_by", "job_origin");

-- CreateIndex
CREATE UNIQUE INDEX "job_postings_urlHash_key" ON "job_postings"("urlHash");

-- CreateIndex
CREATE INDEX "job_postings_status_roleKey_idx" ON "job_postings"("status", "roleKey");

-- CreateIndex
CREATE INDEX "job_postings_status_city_idx" ON "job_postings"("status", "city");

-- CreateIndex
CREATE INDEX "job_postings_status_postedAt_idx" ON "job_postings"("status", "postedAt");

-- CreateIndex
CREATE INDEX "job_postings_lastCheckedAt_idx" ON "job_postings"("lastCheckedAt");

-- CreateIndex
CREATE INDEX "job_postings_searchVector_idx" ON "job_postings" USING GIN ("searchVector");

-- CreateIndex
CREATE UNIQUE INDEX "role_matches_queryKey_key" ON "role_matches"("queryKey");

-- CreateIndex
CREATE UNIQUE INDEX "job_search_runs_searchKey_key" ON "job_search_runs"("searchKey");

-- CreateIndex
CREATE INDEX "job_search_runs_lastRunAt_idx" ON "job_search_runs"("lastRunAt");

-- CreateIndex
CREATE INDEX "job_views_lastViewedAt_idx" ON "job_views"("lastViewedAt");

-- CreateIndex
CREATE UNIQUE INDEX "job_views_candidateId_urlHash_key" ON "job_views"("candidateId", "urlHash");

-- CreateIndex
CREATE INDEX "login_events_user_id_createdAt_idx" ON "login_events"("user_id", "createdAt");

-- CreateIndex
CREATE INDEX "maintenance_events_createdAt_idx" ON "maintenance_events"("createdAt" DESC);

-- CreateIndex
CREATE INDEX "mentor_conversations_candidate_id_idx" ON "mentor_conversations"("candidate_id");

-- CreateIndex
CREATE INDEX "mentor_conversation_turns_conversation_id_createdAt_idx" ON "mentor_conversation_turns"("conversation_id", "createdAt");

-- CreateIndex
CREATE INDEX "pe_prompts_exercise_type_level_context_status_idx" ON "pe_prompts"("exercise_type", "level", "context", "status");

-- CreateIndex
CREATE INDEX "pe_prompts_owner_user_id_idx" ON "pe_prompts"("owner_user_id");

-- CreateIndex
CREATE UNIQUE INDEX "pe_prompts_key_version_key" ON "pe_prompts"("key", "version");

-- CreateIndex
CREATE INDEX "pe_attempts_user_id_createdAt_idx" ON "pe_attempts"("user_id", "createdAt");

-- CreateIndex
CREATE INDEX "pe_attempts_user_id_prompt_key_idx" ON "pe_attempts"("user_id", "prompt_key");

-- CreateIndex
CREATE INDEX "pe_attempts_user_id_status_idx" ON "pe_attempts"("user_id", "status");

-- CreateIndex
CREATE INDEX "pe_attempts_parent_attempt_id_idx" ON "pe_attempts"("parent_attempt_id");

-- CreateIndex
CREATE INDEX "pe_attempts_suggestion_id_idx" ON "pe_attempts"("suggestion_id");

-- CreateIndex
CREATE INDEX "pe_attempts_session_id_idx" ON "pe_attempts"("session_id");

-- CreateIndex
CREATE INDEX "pe_attempts_createdAt_idx" ON "pe_attempts"("createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "pe_analyses_attempt_id_key" ON "pe_analyses"("attempt_id");

-- CreateIndex
CREATE INDEX "pe_mistakes_user_id_pattern_key_idx" ON "pe_mistakes"("user_id", "pattern_key");

-- CreateIndex
CREATE INDEX "pe_mistakes_attempt_id_idx" ON "pe_mistakes"("attempt_id");

-- CreateIndex
CREATE UNIQUE INDEX "pe_evaluations_request_id_key" ON "pe_evaluations"("request_id");

-- CreateIndex
CREATE INDEX "pe_evaluations_attempt_id_idx" ON "pe_evaluations"("attempt_id");

-- CreateIndex
CREATE INDEX "pe_pattern_status_user_id_status_idx" ON "pe_pattern_status"("user_id", "status");

-- CreateIndex
CREATE INDEX "pe_level_events_user_id_createdAt_idx" ON "pe_level_events"("user_id", "createdAt");

-- CreateIndex
CREATE INDEX "pe_suggestions_user_id_local_date_idx" ON "pe_suggestions"("user_id", "local_date");

-- CreateIndex
CREATE UNIQUE INDEX "pe_tts_cache_text_hash_voice_id_tts_engine_key" ON "pe_tts_cache"("text_hash", "voice_id", "tts_engine");

-- CreateIndex
CREATE INDEX "pe_events_user_id_createdAt_idx" ON "pe_events"("user_id", "createdAt");

-- CreateIndex
CREATE INDEX "pe_events_event_createdAt_idx" ON "pe_events"("event", "createdAt");

-- CreateIndex
CREATE INDEX "problem_companies_companyId_idx" ON "problem_companies"("companyId");

-- CreateIndex
CREATE UNIQUE INDEX "problem_companies_problemId_companyId_key" ON "problem_companies"("problemId", "companyId");

-- CreateIndex
CREATE INDEX "problem_topics_topicId_idx" ON "problem_topics"("topicId");

-- CreateIndex
CREATE UNIQUE INDEX "problem_topics_problemId_topicId_key" ON "problem_topics"("problemId", "topicId");

-- CreateIndex
CREATE INDEX "ai_round_proctor_flag_report_id_started_at_idx" ON "ai_round_proctor_flag"("report_id", "started_at");

-- CreateIndex
CREATE UNIQUE INDEX "ai_round_proctor_flag_report_id_client_id_key" ON "ai_round_proctor_flag"("report_id", "client_id");

-- CreateIndex
CREATE UNIQUE INDEX "referral_codes_owner_id_key" ON "referral_codes"("owner_id");

-- CreateIndex
CREATE UNIQUE INDEX "referral_codes_code_key" ON "referral_codes"("code");

-- CreateIndex
CREATE UNIQUE INDEX "referrals_referee_id_key" ON "referrals"("referee_id");

-- CreateIndex
CREATE INDEX "referrals_referrer_id_createdAt_idx" ON "referrals"("referrer_id", "createdAt");

-- CreateIndex
CREATE INDEX "roster_import_batches_department_id_createdAt_idx" ON "roster_import_batches"("department_id", "createdAt");

-- CreateIndex
CREATE INDEX "roster_import_rows_batch_id_row_number_idx" ON "roster_import_rows"("batch_id", "row_number");

-- CreateIndex
CREATE INDEX "user_problem_attempt_counters_problemId_idx" ON "user_problem_attempt_counters"("problemId");

-- CreateIndex
CREATE UNIQUE INDEX "user_problem_attempt_counters_userId_problemId_key" ON "user_problem_attempt_counters"("userId", "problemId");

-- CreateIndex
CREATE INDEX "submissions_problemId_idx" ON "submissions"("problemId");

-- CreateIndex
CREATE INDEX "submissions_submittedAt_idx" ON "submissions"("submittedAt");

-- CreateIndex
CREATE UNIQUE INDEX "submissions_userId_problemId_slotIndex_key" ON "submissions"("userId", "problemId", "slotIndex");

-- CreateIndex
CREATE UNIQUE INDEX "plan_pricing_plan_billing_cycle_currency_key" ON "plan_pricing"("plan", "billing_cycle", "currency");

-- CreateIndex
CREATE UNIQUE INDEX "plan_limits_plan_feature_key" ON "plan_limits"("plan", "feature");

-- CreateIndex
CREATE INDEX "plan_catalog_audit_logs_plan_createdAt_idx" ON "plan_catalog_audit_logs"("plan", "createdAt");

-- CreateIndex
CREATE INDEX "plan_catalog_audit_logs_createdAt_idx" ON "plan_catalog_audit_logs"("createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "subscriptions_owner_id_key" ON "subscriptions"("owner_id");

-- CreateIndex
CREATE INDEX "subscriptions_plan_trial_end_idx" ON "subscriptions"("plan", "trial_end");

-- CreateIndex
CREATE INDEX "subscription_history_subscription_id_idx" ON "subscription_history"("subscription_id");

-- CreateIndex
CREATE INDEX "payments_gateway_order_id_idx" ON "payments"("gateway_order_id");

-- CreateIndex
CREATE INDEX "payments_owner_id_idx" ON "payments"("owner_id");

-- CreateIndex
CREATE INDEX "payments_subscription_id_idx" ON "payments"("subscription_id");

-- CreateIndex
CREATE INDEX "payments_coupon_id_status_idx" ON "payments"("coupon_id", "status");

-- CreateIndex
CREATE INDEX "payments_status_idx" ON "payments"("status");

-- CreateIndex
CREATE UNIQUE INDEX "usage_tracking_subscription_id_feature_key" ON "usage_tracking"("subscription_id", "feature");

-- CreateIndex
CREATE UNIQUE INDEX "tax_documents_number_key" ON "tax_documents"("number");

-- CreateIndex
CREATE UNIQUE INDEX "tax_documents_payment_id_doc_type_key" ON "tax_documents"("payment_id", "doc_type");

-- CreateIndex
CREATE UNIQUE INDEX "tax_documents_series_seq_key" ON "tax_documents"("series", "seq");

-- CreateIndex
CREATE INDEX "test_cases_problemId_orderIndex_idx" ON "test_cases"("problemId", "orderIndex");

-- CreateIndex
CREATE UNIQUE INDEX "topics_name_key" ON "topics"("name");

-- CreateIndex
CREATE UNIQUE INDEX "topics_slug_key" ON "topics"("slug");

-- CreateIndex
CREATE UNIQUE INDEX "User_email_key" ON "User"("email");

-- CreateIndex
CREATE UNIQUE INDEX "User_username_key" ON "User"("username");

-- AddForeignKey
ALTER TABLE "ai_round_report" ADD CONSTRAINT "ai_round_report_interview_id_fkey" FOREIGN KEY ("interview_id") REFERENCES "candidate_interview_details"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ai_round_report" ADD CONSTRAINT "ai_round_report_candidate_id_fkey" FOREIGN KEY ("candidate_id") REFERENCES "candidate_profiles"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ai_round_report" ADD CONSTRAINT "ai_round_report_parent_session_id_fkey" FOREIGN KEY ("parent_session_id") REFERENCES "ai_round_report"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "assignments" ADD CONSTRAINT "assignments_created_by_user_id_fkey" FOREIGN KEY ("created_by_user_id") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "assignments" ADD CONSTRAINT "assignments_institute_id_fkey" FOREIGN KEY ("institute_id") REFERENCES "institutes"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "assignments" ADD CONSTRAINT "assignments_job_id_fkey" FOREIGN KEY ("job_id") REFERENCES "jobs"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "assignments" ADD CONSTRAINT "assignments_department_id_fkey" FOREIGN KEY ("department_id") REFERENCES "departments"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "assignment_candidates" ADD CONSTRAINT "assignment_candidates_assignment_id_fkey" FOREIGN KEY ("assignment_id") REFERENCES "assignments"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "assignment_candidates" ADD CONSTRAINT "assignment_candidates_student_id_fkey" FOREIGN KEY ("student_id") REFERENCES "candidates"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "assignment_candidates" ADD CONSTRAINT "assignment_candidates_interview_id_fkey" FOREIGN KEY ("interview_id") REFERENCES "candidate_interview_details"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "candidates" ADD CONSTRAINT "candidates_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "candidates" ADD CONSTRAINT "candidates_institute_id_fkey" FOREIGN KEY ("institute_id") REFERENCES "institutes"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "candidates" ADD CONSTRAINT "candidates_department_id_fkey" FOREIGN KEY ("department_id") REFERENCES "departments"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "candidate_profiles" ADD CONSTRAINT "candidate_profiles_candidateId_fkey" FOREIGN KEY ("candidateId") REFERENCES "candidates"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "candidate_rubric" ADD CONSTRAINT "candidate_rubric_candidateId_fkey" FOREIGN KEY ("candidateId") REFERENCES "candidates"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "career_tool_results" ADD CONSTRAINT "career_tool_results_candidate_id_fkey" FOREIGN KEY ("candidate_id") REFERENCES "candidates"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "career_tool_results" ADD CONSTRAINT "career_tool_results_job_id_fkey" FOREIGN KEY ("job_id") REFERENCES "jobs"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "career_tool_results" ADD CONSTRAINT "career_tool_results_resume_id_fkey" FOREIGN KEY ("resume_id") REFERENCES "candidate_profiles"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "user_problem_progress" ADD CONSTRAINT "user_problem_progress_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "user_problem_progress" ADD CONSTRAINT "user_problem_progress_problemId_fkey" FOREIGN KEY ("problemId") REFERENCES "coding_problems"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "user_challenge_days" ADD CONSTRAINT "user_challenge_days_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "help_requests" ADD CONSTRAINT "help_requests_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "impersonation_request_logs" ADD CONSTRAINT "impersonation_request_logs_session_id_fkey" FOREIGN KEY ("session_id") REFERENCES "impersonation_sessions"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "institutes" ADD CONSTRAINT "institutes_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "departments" ADD CONSTRAINT "departments_institute_id_fkey" FOREIGN KEY ("institute_id") REFERENCES "institutes"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "institute_staff" ADD CONSTRAINT "institute_staff_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "institute_staff" ADD CONSTRAINT "institute_staff_institute_id_fkey" FOREIGN KEY ("institute_id") REFERENCES "institutes"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "institute_staff" ADD CONSTRAINT "institute_staff_department_id_fkey" FOREIGN KEY ("department_id") REFERENCES "departments"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "interview_certificates" ADD CONSTRAINT "interview_certificates_owner_candidate_id_fkey" FOREIGN KEY ("owner_candidate_id") REFERENCES "candidates"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "interview_consents" ADD CONSTRAINT "interview_consents_interview_id_fkey" FOREIGN KEY ("interview_id") REFERENCES "candidate_interview_details"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "candidate_interview_details" ADD CONSTRAINT "candidate_interview_details_candidate_id_fkey" FOREIGN KEY ("candidate_id") REFERENCES "candidate_profiles"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "candidate_interview_details" ADD CONSTRAINT "candidate_interview_details_owner_candidate_id_fkey" FOREIGN KEY ("owner_candidate_id") REFERENCES "candidates"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "candidate_interview_details" ADD CONSTRAINT "candidate_interview_details_job_id_fkey" FOREIGN KEY ("job_id") REFERENCES "jobs"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "interview_feedback" ADD CONSTRAINT "interview_feedback_interview_id_fkey" FOREIGN KEY ("interview_id") REFERENCES "candidate_interview_details"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "interview_network_stats" ADD CONSTRAINT "interview_network_stats_interview_id_fkey" FOREIGN KEY ("interview_id") REFERENCES "candidate_interview_details"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "interview_remarks" ADD CONSTRAINT "interview_remarks_assignment_candidate_id_fkey" FOREIGN KEY ("assignment_candidate_id") REFERENCES "assignment_candidates"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "interview_remarks" ADD CONSTRAINT "interview_remarks_author_user_id_fkey" FOREIGN KEY ("author_user_id") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "interview_results" ADD CONSTRAINT "interview_results_interview_id_fkey" FOREIGN KEY ("interview_id") REFERENCES "candidate_interview_details"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "interview_results" ADD CONSTRAINT "interview_results_candidate_id_fkey" FOREIGN KEY ("candidate_id") REFERENCES "candidate_profiles"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "job_postings" ADD CONSTRAINT "job_postings_foundByRunId_fkey" FOREIGN KEY ("foundByRunId") REFERENCES "job_search_runs"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "job_views" ADD CONSTRAINT "job_views_candidateId_fkey" FOREIGN KEY ("candidateId") REFERENCES "candidates"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "login_events" ADD CONSTRAINT "login_events_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "mentor_conversations" ADD CONSTRAINT "mentor_conversations_candidate_id_fkey" FOREIGN KEY ("candidate_id") REFERENCES "candidates"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "mentor_conversation_turns" ADD CONSTRAINT "mentor_conversation_turns_conversation_id_fkey" FOREIGN KEY ("conversation_id") REFERENCES "mentor_conversations"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pe_practice_profiles" ADD CONSTRAINT "pe_practice_profiles_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pe_prompts" ADD CONSTRAINT "pe_prompts_owner_user_id_fkey" FOREIGN KEY ("owner_user_id") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pe_attempts" ADD CONSTRAINT "pe_attempts_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pe_attempts" ADD CONSTRAINT "pe_attempts_prompt_id_fkey" FOREIGN KEY ("prompt_id") REFERENCES "pe_prompts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pe_attempts" ADD CONSTRAINT "pe_attempts_suggestion_id_fkey" FOREIGN KEY ("suggestion_id") REFERENCES "pe_suggestions"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pe_attempts" ADD CONSTRAINT "pe_attempts_parent_attempt_id_fkey" FOREIGN KEY ("parent_attempt_id") REFERENCES "pe_attempts"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pe_analyses" ADD CONSTRAINT "pe_analyses_attempt_id_fkey" FOREIGN KEY ("attempt_id") REFERENCES "pe_attempts"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pe_mistakes" ADD CONSTRAINT "pe_mistakes_attempt_id_fkey" FOREIGN KEY ("attempt_id") REFERENCES "pe_attempts"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pe_mistakes" ADD CONSTRAINT "pe_mistakes_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pe_evaluations" ADD CONSTRAINT "pe_evaluations_attempt_id_fkey" FOREIGN KEY ("attempt_id") REFERENCES "pe_attempts"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pe_pattern_status" ADD CONSTRAINT "pe_pattern_status_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pe_level_events" ADD CONSTRAINT "pe_level_events_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pe_suggestions" ADD CONSTRAINT "pe_suggestions_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pe_suggestions" ADD CONSTRAINT "pe_suggestions_prompt_id_fkey" FOREIGN KEY ("prompt_id") REFERENCES "pe_prompts"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pe_events" ADD CONSTRAINT "pe_events_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "problem_companies" ADD CONSTRAINT "problem_companies_problemId_fkey" FOREIGN KEY ("problemId") REFERENCES "coding_problems"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "problem_companies" ADD CONSTRAINT "problem_companies_companyId_fkey" FOREIGN KEY ("companyId") REFERENCES "companies"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "problem_topics" ADD CONSTRAINT "problem_topics_problemId_fkey" FOREIGN KEY ("problemId") REFERENCES "coding_problems"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "problem_topics" ADD CONSTRAINT "problem_topics_topicId_fkey" FOREIGN KEY ("topicId") REFERENCES "topics"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ai_round_proctor_flag" ADD CONSTRAINT "ai_round_proctor_flag_report_id_fkey" FOREIGN KEY ("report_id") REFERENCES "ai_round_report"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "roster_import_batches" ADD CONSTRAINT "roster_import_batches_retried_from_batch_id_fkey" FOREIGN KEY ("retried_from_batch_id") REFERENCES "roster_import_batches"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "roster_import_batches" ADD CONSTRAINT "roster_import_batches_institute_id_fkey" FOREIGN KEY ("institute_id") REFERENCES "institutes"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "roster_import_batches" ADD CONSTRAINT "roster_import_batches_department_id_fkey" FOREIGN KEY ("department_id") REFERENCES "departments"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "roster_import_rows" ADD CONSTRAINT "roster_import_rows_batch_id_fkey" FOREIGN KEY ("batch_id") REFERENCES "roster_import_batches"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "roster_import_rows" ADD CONSTRAINT "roster_import_rows_candidate_id_fkey" FOREIGN KEY ("candidate_id") REFERENCES "candidates"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "user_problem_attempt_counters" ADD CONSTRAINT "user_problem_attempt_counters_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "user_problem_attempt_counters" ADD CONSTRAINT "user_problem_attempt_counters_problemId_fkey" FOREIGN KEY ("problemId") REFERENCES "coding_problems"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "submissions" ADD CONSTRAINT "submissions_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "submissions" ADD CONSTRAINT "submissions_problemId_fkey" FOREIGN KEY ("problemId") REFERENCES "coding_problems"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "subscription_history" ADD CONSTRAINT "subscription_history_subscription_id_fkey" FOREIGN KEY ("subscription_id") REFERENCES "subscriptions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "payments" ADD CONSTRAINT "payments_subscription_id_fkey" FOREIGN KEY ("subscription_id") REFERENCES "subscriptions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "usage_tracking" ADD CONSTRAINT "usage_tracking_subscription_id_fkey" FOREIGN KEY ("subscription_id") REFERENCES "subscriptions"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "tax_documents" ADD CONSTRAINT "tax_documents_payment_id_fkey" FOREIGN KEY ("payment_id") REFERENCES "payments"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "test_cases" ADD CONSTRAINT "test_cases_problemId_fkey" FOREIGN KEY ("problemId") REFERENCES "coding_problems"("id") ON DELETE CASCADE ON UPDATE CASCADE;

