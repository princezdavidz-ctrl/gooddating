CREATE TYPE "ReportReason" AS ENUM (
  'HARASSMENT',
  'SCAM',
  'FAKE_PROFILE',
  'INAPPROPRIATE_CONTENT',
  'OTHER'
);

CREATE TYPE "ReportStatus" AS ENUM (
  'OPEN',
  'UNDER_REVIEW',
  'RESOLVED',
  'DISMISSED'
);

CREATE TABLE "MemberReport" (
  "id" UUID NOT NULL,
  "reporterId" UUID NOT NULL,
  "reportedUserId" UUID NOT NULL,
  "reason" "ReportReason" NOT NULL,
  "details" VARCHAR(1000),
  "status" "ReportStatus" NOT NULL DEFAULT 'OPEN',
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  CONSTRAINT "MemberReport_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "MemberReport_reporterId_fkey" FOREIGN KEY ("reporterId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "MemberReport_reportedUserId_fkey" FOREIGN KEY ("reportedUserId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE INDEX "MemberReport_reporterId_createdAt_idx" ON "MemberReport"("reporterId", "createdAt");
CREATE INDEX "MemberReport_reportedUserId_status_createdAt_idx" ON "MemberReport"("reportedUserId", "status", "createdAt");
