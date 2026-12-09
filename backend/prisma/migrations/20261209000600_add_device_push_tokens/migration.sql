CREATE TYPE "PushPlatform" AS ENUM ('ANDROID');

CREATE TABLE "DevicePushToken" (
  "id" UUID NOT NULL,
  "userId" UUID NOT NULL,
  "token" VARCHAR(4096) NOT NULL,
  "platform" "PushPlatform" NOT NULL DEFAULT 'ANDROID',
  "enabled" BOOLEAN NOT NULL DEFAULT true,
  "lastSeenAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  CONSTRAINT "DevicePushToken_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "DevicePushToken_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "DevicePushToken_token_key" ON "DevicePushToken"("token");
CREATE INDEX "DevicePushToken_userId_enabled_idx" ON "DevicePushToken"("userId", "enabled");
