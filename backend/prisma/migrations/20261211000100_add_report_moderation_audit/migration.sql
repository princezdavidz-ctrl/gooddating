CREATE TABLE "ReportModerationEvent" (
  "id" UUID NOT NULL,
  "reportId" UUID NOT NULL,
  "moderatorId" UUID NOT NULL,
  "previousStatus" "ReportStatus" NOT NULL,
  "newStatus" "ReportStatus" NOT NULL,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "ReportModerationEvent_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "ReportModerationEvent_reportId_fkey" FOREIGN KEY ("reportId") REFERENCES "MemberReport"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "ReportModerationEvent_moderatorId_fkey" FOREIGN KEY ("moderatorId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE INDEX "ReportModerationEvent_reportId_createdAt_idx" ON "ReportModerationEvent"("reportId", "createdAt");
CREATE INDEX "ReportModerationEvent_moderatorId_createdAt_idx" ON "ReportModerationEvent"("moderatorId", "createdAt");
