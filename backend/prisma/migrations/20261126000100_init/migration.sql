CREATE TYPE "AccountStatus" AS ENUM ('PENDING', 'ACTIVE', 'SUSPENDED', 'DELETION_REQUESTED', 'DELETED');
CREATE TYPE "Gender" AS ENUM ('WOMAN', 'MAN', 'NON_BINARY', 'PREFER_NOT_TO_SAY');
CREATE TYPE "RelationshipIntent" AS ENUM ('MARRIAGE', 'LONG_TERM');
CREATE TYPE "Visibility" AS ENUM ('VISIBLE', 'PAUSED', 'HIDDEN');
CREATE TYPE "SwipeType" AS ENUM ('LIKE', 'PASS');

CREATE TABLE "User" (
  "id" UUID NOT NULL,
  "email" TEXT,
  "phoneNumber" TEXT,
  "passwordHash" TEXT,
  "dateOfBirth" TIMESTAMP(3) NOT NULL,
  "emailVerifiedAt" TIMESTAMP(3),
  "phoneVerifiedAt" TIMESTAMP(3),
  "status" "AccountStatus" NOT NULL DEFAULT 'PENDING',
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  "deletionRequestedAt" TIMESTAMP(3),
  "deletedAt" TIMESTAMP(3),
  CONSTRAINT "User_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "Profile" (
  "id" UUID NOT NULL,
  "userId" UUID NOT NULL,
  "fullName" TEXT NOT NULL,
  "gender" "Gender" NOT NULL,
  "city" TEXT NOT NULL,
  "countryCode" TEXT NOT NULL DEFAULT 'KE',
  "bio" VARCHAR(500),
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  CONSTRAINT "Profile_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "FaithProfile" (
  "id" UUID NOT NULL,
  "userId" UUID NOT NULL,
  "denomination" TEXT NOT NULL,
  "churchAttendance" TEXT,
  "faithValues" TEXT[] NOT NULL DEFAULT ARRAY[]::TEXT[],
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  CONSTRAINT "FaithProfile_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "PartnerPreference" (
  "id" UUID NOT NULL,
  "userId" UUID NOT NULL,
  "minimumAge" INTEGER NOT NULL DEFAULT 18,
  "maximumAge" INTEGER NOT NULL DEFAULT 80,
  "locationScope" TEXT NOT NULL DEFAULT 'COUNTRY',
  "allowLongDistance" BOOLEAN NOT NULL DEFAULT false,
  "denominations" TEXT[] NOT NULL DEFAULT ARRAY[]::TEXT[],
  "faithValues" TEXT[] NOT NULL DEFAULT ARRAY[]::TEXT[],
  "relationshipIntent" "RelationshipIntent" NOT NULL DEFAULT 'MARRIAGE',
  "marriageTimeline" TEXT,
  "churchImportance" TEXT,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  CONSTRAINT "PartnerPreference_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "UserSettings" (
  "id" UUID NOT NULL,
  "userId" UUID NOT NULL,
  "visibility" "Visibility" NOT NULL DEFAULT 'VISIBLE',
  "showOnlineStatus" BOOLEAN NOT NULL DEFAULT false,
  "readReceipts" BOOLEAN NOT NULL DEFAULT true,
  "likesNotifications" BOOLEAN NOT NULL DEFAULT true,
  "matchesNotifications" BOOLEAN NOT NULL DEFAULT true,
  "messagesNotifications" BOOLEAN NOT NULL DEFAULT true,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  CONSTRAINT "UserSettings_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "OtpChallenge" (
  "id" UUID NOT NULL,
  "userId" UUID NOT NULL,
  "destination" TEXT NOT NULL,
  "codeHash" TEXT NOT NULL,
  "expiresAt" TIMESTAMP(3) NOT NULL,
  "consumedAt" TIMESTAMP(3),
  "attempts" INTEGER NOT NULL DEFAULT 0,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "OtpChallenge_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "RefreshSession" (
  "id" UUID NOT NULL,
  "userId" UUID NOT NULL,
  "tokenHash" TEXT NOT NULL,
  "expiresAt" TIMESTAMP(3) NOT NULL,
  "revokedAt" TIMESTAMP(3),
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "userAgent" TEXT,
  "ipAddress" TEXT,
  CONSTRAINT "RefreshSession_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "UserBlock" (
  "id" UUID NOT NULL,
  "blockerId" UUID NOT NULL,
  "blockedId" UUID NOT NULL,
  "reason" TEXT,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "UserBlock_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "Swipe" (
  "id" UUID NOT NULL,
  "actorId" UUID NOT NULL,
  "targetId" UUID NOT NULL,
  "type" "SwipeType" NOT NULL,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  CONSTRAINT "Swipe_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "Match" (
  "id" UUID NOT NULL,
  "memberAId" UUID NOT NULL,
  "memberBId" UUID NOT NULL,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "Match_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX "User_email_key" ON "User"("email");
CREATE UNIQUE INDEX "User_phoneNumber_key" ON "User"("phoneNumber");
CREATE INDEX "User_status_createdAt_idx" ON "User"("status", "createdAt");
CREATE UNIQUE INDEX "Profile_userId_key" ON "Profile"("userId");
CREATE UNIQUE INDEX "FaithProfile_userId_key" ON "FaithProfile"("userId");
CREATE UNIQUE INDEX "PartnerPreference_userId_key" ON "PartnerPreference"("userId");
CREATE INDEX "PartnerPreference_minimumAge_maximumAge_idx" ON "PartnerPreference"("minimumAge", "maximumAge");
CREATE UNIQUE INDEX "UserSettings_userId_key" ON "UserSettings"("userId");
CREATE INDEX "OtpChallenge_userId_expiresAt_idx" ON "OtpChallenge"("userId", "expiresAt");
CREATE INDEX "OtpChallenge_destination_createdAt_idx" ON "OtpChallenge"("destination", "createdAt");
CREATE UNIQUE INDEX "RefreshSession_tokenHash_key" ON "RefreshSession"("tokenHash");
CREATE INDEX "RefreshSession_userId_revokedAt_idx" ON "RefreshSession"("userId", "revokedAt");
CREATE INDEX "RefreshSession_expiresAt_idx" ON "RefreshSession"("expiresAt");
CREATE UNIQUE INDEX "UserBlock_blockerId_blockedId_key" ON "UserBlock"("blockerId", "blockedId");
CREATE INDEX "UserBlock_blockedId_idx" ON "UserBlock"("blockedId");
CREATE UNIQUE INDEX "Swipe_actorId_targetId_key" ON "Swipe"("actorId", "targetId");
CREATE INDEX "Swipe_targetId_type_idx" ON "Swipe"("targetId", "type");
CREATE INDEX "Swipe_actorId_type_updatedAt_idx" ON "Swipe"("actorId", "type", "updatedAt");
CREATE UNIQUE INDEX "Match_memberAId_memberBId_key" ON "Match"("memberAId", "memberBId");
CREATE INDEX "Match_memberAId_createdAt_idx" ON "Match"("memberAId", "createdAt");
CREATE INDEX "Match_memberBId_createdAt_idx" ON "Match"("memberBId", "createdAt");

ALTER TABLE "Profile" ADD CONSTRAINT "Profile_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "FaithProfile" ADD CONSTRAINT "FaithProfile_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "PartnerPreference" ADD CONSTRAINT "PartnerPreference_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "UserSettings" ADD CONSTRAINT "UserSettings_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "OtpChallenge" ADD CONSTRAINT "OtpChallenge_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "RefreshSession" ADD CONSTRAINT "RefreshSession_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "UserBlock" ADD CONSTRAINT "UserBlock_blockerId_fkey" FOREIGN KEY ("blockerId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "UserBlock" ADD CONSTRAINT "UserBlock_blockedId_fkey" FOREIGN KEY ("blockedId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "Swipe" ADD CONSTRAINT "Swipe_actorId_fkey" FOREIGN KEY ("actorId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "Swipe" ADD CONSTRAINT "Swipe_targetId_fkey" FOREIGN KEY ("targetId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "Match" ADD CONSTRAINT "Match_memberAId_fkey" FOREIGN KEY ("memberAId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "Match" ADD CONSTRAINT "Match_memberBId_fkey" FOREIGN KEY ("memberBId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
